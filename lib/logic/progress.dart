import 'days.dart';

const maxFreezes = 2;

/// Days that keep the streak alive: finished ones and frozen ones.
class StreakDays {
  final Set<String> done;
  final Set<String> frozen;
  const StreakDays(this.done, this.frozen);

  bool covers(DateTime d) => done.contains(dayKey(d)) || frozen.contains(dayKey(d));
}

/// Finished days in a row, ending today or yesterday. Today only adds to the
/// streak; not having finished it yet does not break it. Frozen days keep the
/// streak going without adding to it.
int currentStreak(StreakDays days, DateTime today) {
  var d = days.covers(today) ? today : addDays(today, -1);
  var count = 0;
  while (days.covers(d)) {
    if (days.done.contains(dayKey(d))) count++;
    d = addDays(d, -1);
  }
  return count;
}

int longestStreak(StreakDays days) {
  final all = {...days.done, ...days.frozen}.toList()..sort();
  var best = 0, run = 0;
  DateTime? last;
  for (final key in all) {
    final d = dayFromKey(key);
    if (last == null || daysBetween(last, d) != 1) run = 0;
    if (days.done.contains(key)) run++;
    if (run > best) best = run;
    last = d;
  }
  return best;
}

/// The missed days to cover with freezes when the app is opened. Freezes are
/// only spent if they save the whole streak.
List<String> daysToFreeze(StreakDays days, DateTime today, int freezes) {
  final missed = <String>[];
  var d = addDays(today, -1);
  while (!days.covers(d)) {
    missed.add(dayKey(d));
    if (missed.length > freezes) return const [];
    d = addDays(d, -1);
  }
  return missed;
}

// ---- XP and levels ----

const xpRight = 10;
const xpRevisionRight = 15;
const xpTried = 2;
const xpDailyQuiz = 25;

/// Total XP needed to reach [level]: 0, 100, 300, 600, 1000...
int xpForLevel(int level) => 50 * level * (level - 1);

int levelForXp(int xp) {
  var level = 1;
  while (xp >= xpForLevel(level + 1)) {
    level++;
  }
  return level;
}

String levelName(int level) {
  const names = ['Fresh page', 'Note taker', 'Page turner', 'Margin writer', 'Quick recaller', 'Sharp mind', 'Topic master', 'Exam ready', 'Top of class', 'Walking textbook'];
  return names[(level - 1).clamp(0, names.length - 1)];
}

// ---- Badges ----

class Badge {
  final String id, name, how;
  final int have, need;
  const Badge(this.id, this.name, this.how, this.have, this.need);
  bool get earned => have >= need;
}

List<Badge> badges({
  required int answered,
  required int bestStreak,
  required int learned,
  required int perfectQuizzes,
  required int ownQuestions,
  required int subjectsTried,
  required int subjectsTotal,
}) =>
    [
      Badge('first', 'First answer', 'Answer 1 question', answered, 1),
      Badge('hundred', 'Hundred up', 'Answer 100 questions', answered, 100),
      Badge('thousand', 'Four digits', 'Answer 1,000 questions', answered, 1000),
      Badge('week', 'Full week', 'Reach a 7-day streak', bestStreak, 7),
      Badge('month', 'Full month', 'Reach a 30-day streak', bestStreak, 30),
      Badge('perfect', 'Clean sheet', 'Get every answer right in a quiz of 5 or more', perfectQuizzes, 1),
      Badge('learned10', 'It stuck', 'Learn 10 questions through revision', learned, 10),
      Badge('learned50', 'Long memory', 'Learn 50 questions through revision', learned, 50),
      Badge('allround', 'All-rounder', 'Answer 10 questions in every built-in subject', subjectsTried, subjectsTotal),
      Badge('author', 'Own words', 'Add 10 questions of your own', ownQuestions, 10),
    ];
