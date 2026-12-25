import 'dart:convert';
import 'dart:ffi';
import 'dart:math';

import 'package:ReviseX/data/database.dart';
import 'package:ReviseX/logic/days.dart';
import 'package:ReviseX/logic/draft.dart';
import 'package:ReviseX/store.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/open.dart';
import 'package:sqlite3/sqlite3.dart' as raw;

void useWindowsSqlite() => open.overrideFor(OperatingSystem.windows, () => DynamicLibrary.open('winsqlite3.dll'));

String bank(int version, List<int> ids, {String prompt = 'Question'}) => jsonEncode({
      'version': version,
      'questions': [
        for (final i in ids) {'id': i, 's': builtInSubjects[i % 5], 'q': '$prompt $i', 'o': ['a', 'b', 'c', 'd'], 'a': 1, 'w': 'why $i'},
      ],
    });

void main() {
  useWindowsSqlite();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late raw.Database file;
  late DateTime now;
  final ids = List.generate(100, (i) => i);

  // Opens the same data again, like closing and opening the app.
  Future<Store> reopen({String? json}) async {
    final s = Store(AppDatabase(NativeDatabase.opened(file, closeUnderlyingOnClose: false)), clock: () => now, random: Random(7));
    await s.load(bankJson: json ?? bank(1, ids));
    return s;
  }

  Future<QuizResult> play(Store s, QuizMode mode, List<Question> qs, {bool right = true}) async {
    await s.start(mode, qs);
    for (var i = 0; i < qs.length; i++) {
      await s.answer(right ? 1 : 0, 900);
    }
    return s.finish();
  }

  setUp(() {
    file = raw.sqlite3.openInMemory();
    now = DateTime(2027, 1, 4, 9);
  });
  tearDown(() => file.dispose());

  test('progress is still there after closing the app', () async {
    var s = await reopen();
    final r = await play(s, QuizMode.daily, s.pickSmart(5));
    expect(r.dayJustDone, isTrue);
    expect(r.xp, 5 * 10 + 25);
    expect(r.newBadges.map((b) => b.id), containsAll(['first', 'perfect']));
    final xp = s.xp;
    s = await reopen();
    expect(s.xp, xp);
    expect(s.streak, 1);
    expect(s.answeredTotal, 5);
    expect(s.todayLog.dailyQuiz, isTrue);
  });

  test('a half-finished quiz can be continued, also after its last answer', () async {
    var s = await reopen();
    await s.start(QuizMode.daily, s.pickSmart(5));
    await s.answer(1, 100);
    await s.answer(0, 100);
    final order = s.run!.orders;
    s = await reopen();
    expect(s.run!.picks.length, 2);
    expect(s.run!.orders, order);
    for (var i = 0; i < 3; i++) {
      await s.answer(1, 100);
    }
    s = await reopen();
    expect(s.run!.finished, isTrue);
    final r = await s.finish();
    expect(r.run.right, 4);
    expect(s.todayLog.dailyQuiz, isTrue);
    expect((await reopen()).run, isNull);
  });

  test('a mistake comes back the next day and is learned in four steps', () async {
    var s = await reopen();
    final q = s.pickSmart(5).first;
    await play(s, QuizMode.custom, [q], right: false);
    expect(s.dueQuestions, isEmpty);
    expect(s.mistakes.single.id, q.id);
    for (final gap in [1, 3, 7, 16]) {
      now = addDays(now, gap - 1);
      expect(s.isDue(q.id), isFalse);
      now = addDays(now, 1);
      s = await reopen();
      expect(s.dueQuestions.single.id, q.id);
      expect((await play(s, QuizMode.revision, [q])).xp, 15);
    }
    expect(s.learned, 1);
    expect(s.learning, 0);
  });

  test('a week earns a freeze, which covers a missed day once', () async {
    var s = await reopen();
    for (var i = 0; i < 7; i++) {
      await play(s, QuizMode.daily, s.pickSmart(5));
      now = addDays(now, 1);
    }
    expect(s.streak, 7);
    expect(s.freezes, 1);
    now = addDays(now, 1); // one day missed
    s = await reopen();
    expect(s.freezes, 0);
    expect(s.streak, 7);
    await play(s, QuizMode.daily, s.pickSmart(5));
    expect(s.streak, 8);
    now = addDays(now, 3);
    s = await reopen();
    expect(s.streak, 0);
    expect(s.bestStreak, 8);
  });

  test('the daily goal alone also counts, and time running out gives nothing', () async {
    final s = await reopen();
    await s.set('goal', 5);
    await s.start(QuizMode.custom, s.pickSmart(5));
    for (var i = 0; i < 5; i++) {
      await s.answer(null, 60000);
    }
    final r = await s.finish();
    expect(r.xp, 0);
    expect(r.dayJustDone, isTrue);
    expect(s.learning, 5);
  });

  test('smart quizzes lean to weak subjects and start with due questions', () async {
    final s = await reopen();
    final weak = builtInSubjects[0], strong = builtInSubjects[1];
    await play(s, QuizMode.custom, s.inSubject(weak).take(12).toList(), right: false);
    await play(s, QuizMode.custom, s.inSubject(strong).take(12).toList());
    final plan = s.smartPlan(20);
    expect(plan[weak]!, greaterThan(plan[strong]!));
    now = addDays(now, 1);
    final picked = s.pickSmart(20).where((q) => q.subject == weak);
    expect(picked.length, plan[weak]);
    expect(picked.every((q) => s.isDue(q.id)), isTrue);
    await s.setPaused(weak, true);
    expect(s.pickSmart(20).any((q) => q.subject == weak), isFalse);
    expect(s.dueQuestions, isEmpty);
  });

  test('a new question bank keeps bookmarks, answers and own questions', () async {
    var s = await reopen();
    await s.setBookmark(s.questions.values.firstWhere((q) => q.bankId == 3).id, true);
    await s.addQuestions(const [Draft(subject: 'Mine', prompt: 'P', options: ['x', 'y'], answer: 0)], Source.mine);
    await play(s, QuizMode.custom, [s.questions.values.firstWhere((q) => q.bankId == 3)], right: false);
    s = await reopen(json: bank(2, [for (var i = 1; i < 50; i++) i], prompt: 'New'));
    final q = s.questions.values.firstWhere((q) => q.bankId == 3);
    expect(q.prompt, 'New 3');
    expect(q.bookmarked, isTrue);
    expect(s.learning, 1);
    expect(s.usable.length, 50);
    expect(s.subjects.last, 'Mine');
  });

  test('deleting never touches built-in questions, and reset keeps questions', () async {
    var s = await reopen();
    await s.addQuestions(const [Draft(subject: 'Mine', prompt: 'P', options: ['x', 'y'], answer: 0)], Source.mine);
    final own = s.inSubject('Mine').single;
    await s.start(QuizMode.custom, [own]);
    await s.deleteQuestions({own.id, s.inSubject(builtInSubjects[0]).first.id});
    expect(s.run, isNull);
    expect(s.usable.length, 100);
    await play(s, QuizMode.daily, s.pickSmart(5));
    await s.resetProgress();
    s = await reopen();
    expect([s.xp, s.streak, s.answeredTotal, s.freezes, s.usable.length], [0, 0, 0, 0, 100]);
    expect(s.allBadges.where((b) => b.earned), isEmpty);
  });
}
