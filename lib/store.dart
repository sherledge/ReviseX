import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/database.dart';
import 'logic/days.dart';
import 'logic/draft.dart';
import 'logic/picking.dart';
import 'logic/progress.dart';
import 'logic/revision.dart';

/// Replaced in main() once everything is loaded.
final storeProvider = ChangeNotifierProvider<Store>((ref) => throw UnimplementedError());

const builtInSubjects = ['Operating Systems', 'Data Structures', 'Database Systems', 'Computer Organization', 'Automata Theory'];

enum QuizMode {
  daily('Daily five'),
  smart('Smart quiz'),
  revision('Revision'),
  mistakes('Mistakes'),
  bookmarks('Bookmarks'),
  custom('Custom quiz'),
  notes('QuickRevise');

  final String label;
  const QuizMode(this.label);
}

enum Pool { all, unseen, wrong, bookmarked }

/// What happened to one question in a quiz.
class Pick {
  /// Index into the question's stored options; null when time ran out.
  final int? chosen;
  final bool correct;
  const Pick(this.chosen, this.correct);
}

/// A quiz being taken. It is saved after every answer, so closing the app
/// loses nothing.
class QuizRun {
  final QuizMode mode;
  final String title;
  final List<int> ids;
  final List<List<int>> orders;

  /// Seconds per question; 0 means no limit.
  final int seconds;

  /// Exam mode: right and wrong are only shown at the end.
  final bool exam;
  final List<Pick> picks;
  int xp;
  QuizRun({required this.mode, required this.title, required this.ids, required this.orders, required this.seconds, required this.exam, List<Pick>? picks, this.xp = 0}) : picks = picks ?? [];

  int get right => picks.where((p) => p.correct).length;
  bool get finished => picks.length >= ids.length;

  Map<String, dynamic> toJson() => {
        'mode': mode.name,
        'title': title,
        'ids': ids,
        'orders': orders,
        'seconds': seconds,
        'exam': exam,
        'xp': xp,
        'picks': [for (final p in picks) [p.chosen, p.correct]],
      };

  static QuizRun fromJson(Map<String, dynamic> j) => QuizRun(
        mode: QuizMode.values.byName(j['mode'] as String),
        title: j['title'] as String,
        ids: (j['ids'] as List).cast<int>(),
        orders: [for (final o in j['orders'] as List) (o as List).cast<int>()],
        seconds: j['seconds'] as int,
        exam: j['exam'] as bool,
        xp: j['xp'] as int,
        picks: [for (final p in j['picks'] as List) Pick(p[0] as int?, p[1] as bool)],
      );
}

/// Everything the results screen shows.
class QuizResult {
  final QuizRun run;
  final int xp;
  final bool dayJustDone;
  final int streak;
  final int? newLevel;
  final List<Badge> newBadges;
  const QuizResult({required this.run, required this.xp, required this.dayJustDone, required this.streak, required this.newLevel, required this.newBadges});
}

/// The app's data. Kept in memory for the screens and written to the database
/// with every change.
class Store extends ChangeNotifier {
  final AppDatabase db;
  final DateTime Function() clock;
  final Random random;
  Store(this.db, {DateTime Function()? clock, Random? random})
      : clock = clock ?? DateTime.now,
        random = random ?? Random();

  final Map<int, Question> questions = {};
  final Map<int, ReviewCard> cards = {};
  final Map<int, Answer> lastAnswer = {};
  final Map<String, List<bool>> _recent = {}; // newest last
  final Map<String, int> _answeredIn = {};
  final Map<String, DayLog> days = {};
  final Map<String, String> _settings = {};
  int answeredTotal = 0, correctTotal = 0;
  QuizRun? run;

  // What the running quiz changed, for its results screen.
  bool _dayDoneInRun = false;

  DateTime get today {
    final n = clock();
    return DateTime(n.year, n.month, n.day);
  }

  Future<void> load({String? bankJson}) async {
    for (final s in await db.select(db.settings).get()) {
      _settings[s.key] = s.value;
    }
    await _updateBank(bankJson ?? await rootBundle.loadString('assets/questions/bank.json'));
    for (final q in await db.select(db.questions).get()) {
      questions[q.id] = q;
    }
    for (final c in await db.select(db.reviewCards).get()) {
      cards[c.questionId] = c;
    }
    for (final a in await (db.select(db.answers)..orderBy([(t) => OrderingTerm.asc(t.id)])).get()) {
      _remember(a);
    }
    for (final d in await db.select(db.dayLogs).get()) {
      days[d.day] = d;
    }
    final saved = _settings['run'];
    if (saved != null) {
      try {
        final r = QuizRun.fromJson(jsonDecode(saved) as Map<String, dynamic>);
        if (r.ids.every(questions.containsKey)) run = r;
      } catch (_) {
        // A saved quiz from another version that no longer fits is dropped.
      }
    }
    await refreshDay();
  }

  Future<void> _updateBank(String json) async {
    final bank = jsonDecode(json) as Map<String, dynamic>;
    final version = '${bank['version']}';
    if (_settings['bankVersion'] == version) return;
    final list = (bank['questions'] as List).cast<Map<String, dynamic>>();
    await db.transaction(() async {
      await (db.update(db.questions)..where((q) => q.bankId.isNotNull())).write(const QuestionsCompanion(retired: Value(true)));
      await db.batch((b) {
        for (final q in list) {
          final row = QuestionsCompanion.insert(
            bankId: Value(q['id'] as int),
            subject: q['s'] as String,
            prompt: q['q'] as String,
            options: (q['o'] as List).cast<String>(),
            answer: q['a'] as int,
            why: Value(q['w'] as String),
            source: Source.bank,
            retired: const Value(false),
          );
          // Keeps bookmarks and hidden marks.
          b.insert(db.questions, row, onConflict: DoUpdate((_) => row, target: [db.questions.bankId]));
        }
      });
      await _set('bankVersion', version);
    });
  }

  void _remember(Answer a) {
    answeredTotal++;
    if (a.correct) correctTotal++;
    lastAnswer[a.questionId] = a;
    _answeredIn[a.subject] = (_answeredIn[a.subject] ?? 0) + 1;
    final recent = _recent.putIfAbsent(a.subject, () => []);
    recent.add(a.correct);
    if (recent.length > 40) recent.removeAt(0);
  }

  /// Uses streak freezes for days missed since the app was last open.
  Future<void> refreshDay() async {
    final missed = daysToFreeze(streakDays, today, freezes);
    for (final key in missed) {
      await _putDay(_day(key).copyWith(frozen: true));
    }
    if (missed.isNotEmpty) await _set('freezes', '${freezes - missed.length}');
    notifyListeners();
  }

  // ---- Settings ----

  Future<void> _set(String key, String value) async {
    _settings[key] = value;
    await db.into(db.settings).insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));
  }

  Future<void> set(String key, Object value) async {
    final done = _set(key, '$value');
    notifyListeners();
    await done;
  }

  int _int(String key, int fallback) => int.tryParse(_settings[key] ?? '') ?? fallback;

  bool get onboarded => _settings['onboarded'] == 'true';
  int get goal => _int('goal', 10);
  int get seconds => _int('seconds', 60);
  int get freezes => _int('freezes', 0);
  int get perfectQuizzes => _int('perfect', 0);
  bool get vibrate => _settings['vibrate'] != 'false';

  /// system, light or dark.
  String get theme => _settings['theme'] ?? 'system';

  Set<String> get pausedSubjects {
    final s = _settings['paused'];
    return s == null ? {} : (jsonDecode(s) as List).cast<String>().toSet();
  }

  Future<void> setPaused(String subject, bool paused) {
    final now = pausedSubjects;
    paused ? now.add(subject) : now.remove(subject);
    return set('paused', jsonEncode(now.toList()));
  }

  // ---- Questions ----

  Iterable<Question> get usable => questions.values.where((q) => !q.retired && !q.hidden);

  /// Built-in subjects first, then the user's own in alphabetical order.
  List<String> get subjects {
    final own = {for (final q in questions.values) if (!q.retired) q.subject}.difference(builtInSubjects.toSet()).toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return [...builtInSubjects, ...own];
  }

  List<String> get activeSubjects {
    final paused = pausedSubjects;
    return subjects.where((s) => !paused.contains(s)).toList();
  }

  List<Question> inSubject(String s, {bool withHidden = false}) =>
      questions.values.where((q) => q.subject == s && !q.retired && (withHidden || !q.hidden)).toList();

  SubjectForm form(String subject) {
    final r = _recent[subject] ?? const [];
    return SubjectForm(r.where((c) => c).length, r.length);
  }

  int answeredIn(String subject) => _answeredIn[subject] ?? 0;

  bool isDue(int id) {
    final due = cards[id]?.due;
    return due != null && due.compareTo(dayKey(today)) <= 0;
  }

  bool _open(Question q) => !pausedSubjects.contains(q.subject);

  List<Question> get dueQuestions {
    final paused = pausedSubjects;
    return usable.where((q) => isDue(q.id) && !paused.contains(q.subject)).toList()
      ..sort((a, b) => cards[a.id]!.due!.compareTo(cards[b.id]!.due!));
  }

  /// Questions whose latest answer was wrong.
  List<Question> get mistakes => usable.where((q) => lastAnswer[q.id]?.correct == false && _open(q)).toList();
  List<Question> get bookmarked => usable.where((q) => q.bookmarked).toList();

  int get learning => cards.values.where((c) => c.due != null && questions.containsKey(c.questionId)).length;
  int get learned => cards.values.where((c) => c.due == null && questions.containsKey(c.questionId)).length;

  /// The next day with something to revise, after today.
  String? get nextDue {
    final paused = pausedSubjects;
    final later = [
      for (final q in usable)
        if (cards[q.id]?.due case final String due when !isDue(q.id) && !paused.contains(q.subject)) due
    ]..sort();
    return later.isEmpty ? null : later.first;
  }

  Future<void> _write(Question q) async {
    questions[q.id] = q;
    notifyListeners();
    await db.update(db.questions).replace(q);
  }

  Future<void> setBookmark(int id, bool on) => _write(questions[id]!.copyWith(bookmarked: on));
  Future<void> setHidden(int id, bool on) => _write(questions[id]!.copyWith(hidden: on));

  Future<void> addQuestions(List<Draft> drafts, Source source) async {
    final added = await db.transaction(() async => [
          for (final d in drafts)
            await db.into(db.questions).insertReturning(QuestionsCompanion.insert(
                  subject: d.subject,
                  prompt: d.prompt,
                  options: d.options,
                  answer: d.answer,
                  why: Value(d.why),
                  source: source,
                )),
        ]);
    for (final q in added) {
      questions[q.id] = q;
    }
    notifyListeners();
  }

  Future<void> editQuestion(int id, Draft d) =>
      _write(questions[id]!.copyWith(subject: d.subject, prompt: d.prompt, options: d.options, answer: d.answer, why: d.why));

  Future<void> deleteQuestions(Set<int> ids) async {
    ids = ids.where((id) => questions[id]?.source != Source.bank).toSet();
    ids.forEach(questions.remove);
    ids.forEach(cards.remove);
    if (run != null && run!.ids.any(ids.contains)) await _dropRun();
    notifyListeners();
    await db.transaction(() async {
      await (db.delete(db.questions)..where((q) => q.id.isIn(ids))).go();
      await (db.delete(db.reviewCards)..where((c) => c.questionId.isIn(ids))).go();
    });
  }

  // ---- Building quizzes ----

  /// How a smart quiz of [count] questions is shared out.
  Map<String, int> smartPlan(int count) {
    final active = activeSubjects;
    return shareOut(
      {for (final s in active) s: form(s).weakness},
      {for (final s in active) s: inSubject(s).length},
      count,
    );
  }

  /// Most useful first: due for revision, never seen, last answered wrong,
  /// then whatever was answered longest ago.
  List<Question> _bestFirst(List<Question> qs) {
    int group(Question q) {
      if (isDue(q.id)) return 0;
      final last = lastAnswer[q.id];
      if (last == null) return 1;
      return last.correct ? 3 : 2;
    }

    final mixed = [...qs]..shuffle(random);
    final place = {for (var i = 0; i < mixed.length; i++) mixed[i].id: i};
    return mixed
      ..sort((a, b) {
        final g = group(a).compareTo(group(b));
        if (g != 0) return g;
        if (group(a) == 3) {
          final t = lastAnswer[a.id]!.id.compareTo(lastAnswer[b.id]!.id);
          if (t != 0) return t;
        }
        return place[a.id]!.compareTo(place[b.id]!);
      });
  }

  List<Question> pickSmart(int count) {
    final result = [
      for (final MapEntry(key: s, value: n) in smartPlan(count).entries) ..._bestFirst(inSubject(s)).take(n),
    ];
    return result..shuffle(random);
  }

  List<Question> pickCustom(Set<String> from, Pool pool, int count) {
    bool fits(Question q) => switch (pool) {
          Pool.all => true,
          Pool.unseen => !lastAnswer.containsKey(q.id),
          Pool.wrong => lastAnswer[q.id]?.correct == false,
          Pool.bookmarked => q.bookmarked,
        };
    final lists = {for (final s in from) s: inSubject(s).where(fits).toList()..shuffle(random)};
    final plan = shareOut({for (final s in from) s: 1.0}, {for (final e in lists.entries) e.key: e.value.length}, count);
    return [for (final e in plan.entries) ...lists[e.key]!.take(e.value)]..shuffle(random);
  }

  Future<void> start(QuizMode mode, List<Question> list, {String? title, int? seconds, bool exam = false}) async {
    run = QuizRun(
      mode: mode,
      title: title ?? mode.label,
      ids: [for (final q in list) q.id],
      orders: [for (final q in list) optionOrder(q.options, random)],
      seconds: seconds ?? this.seconds,
      exam: exam,
    );
    _dayDoneInRun = false;
    _levelBefore = level;
    _badgesBefore = {for (final b in allBadges) if (b.earned) b.id};
    notifyListeners();
    await _saveRun();
  }

  int? _levelBefore;
  Set<String>? _badgesBefore;

  Future<void> _saveRun() => _set('run', jsonEncode(run!.toJson()));
  Future<void> _dropRun() async {
    run = null;
    _settings.remove('run');
    await (db.delete(db.settings)..where((s) => s.key.equals('run'))).go();
  }

  // ---- Answering ----

  DayLog _day(String key) => days[key] ?? DayLog(day: key, answered: 0, correct: 0, xp: 0, done: false, dailyQuiz: false, frozen: false);

  Future<void> _putDay(DayLog d) async {
    days[d.day] = d;
    await db.into(db.dayLogs).insertOnConflictUpdate(d);
  }

  /// Saves the answer to the next question of the running quiz.
  Future<void> answer(int? chosen, int millis) async {
    final r = run!;
    final q = questions[r.ids[r.picks.length]]!;
    final correct = chosen == q.answer;
    final wasDue = isDue(q.id);
    final gained = chosen == null ? 0 : !correct ? xpTried : wasDue ? xpRevisionRight : xpRight;
    r.picks.add(Pick(chosen, correct));
    r.xp += gained;
    _levelBefore ??= level;
    _badgesBefore ??= {for (final b in allBadges) if (b.earned) b.id};

    await db.transaction(() async {
      final saved = await db.into(db.answers).insertReturning(
          AnswersCompanion.insert(questionId: q.id, subject: q.subject, chosen: Value(chosen), correct: correct, millis: millis, at: clock()));
      _remember(saved);

      final card = cards[q.id];
      final next = reviseAfter(card == null ? null : RevisionState(card.step, card.due), correct: correct, today: today);
      if (next != null) {
        final c = ReviewCard(questionId: q.id, step: next.step, due: next.due);
        cards[q.id] = c;
        await db.into(db.reviewCards).insertOnConflictUpdate(c);
      }

      final d = _day(dayKey(today));
      await _putDay(d.copyWith(answered: d.answered + 1, correct: d.correct + (correct ? 1 : 0), xp: d.xp + gained));
      if (d.answered + 1 >= goal) await _finishDay();
      await _saveRun();
    });
    notifyListeners();
  }

  Future<void> _finishDay() async {
    final d = _day(dayKey(today));
    if (d.done) return;
    await _putDay(d.copyWith(done: true));
    _dayDoneInRun = true;
    if (streak % 7 == 0 && freezes < maxFreezes) await _set('freezes', '${freezes + 1}');
  }

  /// Ends the running quiz, also when it was stopped early.
  Future<QuizResult> finish() async {
    final r = run!;
    var bonus = 0;
    await db.transaction(() async {
      final d = _day(dayKey(today));
      if (r.mode == QuizMode.daily && r.finished && !d.dailyQuiz) {
        bonus = xpDailyQuiz;
        await _putDay(d.copyWith(dailyQuiz: true, xp: d.xp + bonus));
        await _finishDay();
      }
      if (r.finished && r.ids.length >= 5 && r.right == r.ids.length) await _set('perfect', '${perfectQuizzes + 1}');
      await _dropRun();
    });
    final before = _badgesBefore ?? const <String>{};
    final result = QuizResult(
      run: r,
      xp: r.xp + bonus,
      dayJustDone: _dayDoneInRun,
      streak: streak,
      newLevel: _levelBefore != null && level > _levelBefore! ? level : null,
      newBadges: _badgesBefore == null ? const [] : [for (final b in allBadges) if (b.earned && !before.contains(b.id)) b],
    );
    _levelBefore = null;
    _badgesBefore = null;
    _dayDoneInRun = false;
    notifyListeners();
    return result;
  }

  // ---- Progress ----

  DayLog get todayLog => _day(dayKey(today));
  DayLog day(DateTime d) => _day(dayKey(d));
  StreakDays get streakDays => StreakDays(
        {for (final d in days.values) if (d.done) d.day},
        {for (final d in days.values) if (d.frozen) d.day},
      );
  int get streak => currentStreak(streakDays, today);
  int get bestStreak => longestStreak(streakDays);
  int get xp => days.values.fold(0, (sum, d) => sum + d.xp);
  int get level => levelForXp(xp);

  List<Badge> get allBadges => badges(
        answered: answeredTotal,
        bestStreak: bestStreak,
        learned: learned,
        perfectQuizzes: perfectQuizzes,
        ownQuestions: questions.values.where((q) => q.source != Source.bank).length,
        subjectsTried: builtInSubjects.where((s) => answeredIn(s) >= 10).length,
        subjectsTotal: builtInSubjects.length,
      );

  /// Forgets answers, streaks and XP. Questions, bookmarks and settings stay.
  Future<void> resetProgress() async {
    await db.transaction(() async {
      await db.delete(db.answers).go();
      await db.delete(db.reviewCards).go();
      await db.delete(db.dayLogs).go();
      await _dropRun();
      await _set('freezes', '0');
      await _set('perfect', '0');
    });
    cards.clear();
    lastAnswer.clear();
    _recent.clear();
    _answeredIn.clear();
    days.clear();
    answeredTotal = correctTotal = 0;
    notifyListeners();
  }
}
