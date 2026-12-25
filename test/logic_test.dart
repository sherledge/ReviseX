import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:ReviseX/logic/csv.dart';
import 'package:ReviseX/logic/days.dart';
import 'package:ReviseX/logic/draft.dart';
import 'package:ReviseX/logic/notes.dart';
import 'package:ReviseX/logic/picking.dart';
import 'package:ReviseX/logic/progress.dart';
import 'package:ReviseX/logic/revision.dart';
import 'package:flutter_test/flutter_test.dart';

final monday = DateTime(2027, 1, 4);
String k(int offset) => dayKey(addDays(monday, offset));

void main() {
  test('every built-in question is complete', () {
    final bank = jsonDecode(File('assets/questions/bank.json').readAsStringSync());
    final list = (bank['questions'] as List).cast<Map<String, dynamic>>();
    expect(list.length, 402);
    expect(list.map((q) => q['id']).toSet().length, 402);
    for (final q in list) {
      final o = (q['o'] as List).cast<String>();
      expect(o.length, 4, reason: '${q['id']}');
      expect(o.map((x) => x.toLowerCase()).toSet().length, 4, reason: '${q['id']}');
      expect(q['a'], inInclusiveRange(0, 3));
      expect((q['w'] as String).length, greaterThan(15), reason: '${q['id']}');
    }
  });

  group('smart revision', () {
    test('comes back after 1, 3, 7 and 16 days, then is learned', () {
      var day = monday;
      var s = reviseAfter(null, correct: false, today: day)!;
      for (final gap in [1, 3, 7, 16]) {
        expect(s.due, dayKey(addDays(day, gap)));
        day = addDays(day, gap);
        s = reviseAfter(s, correct: true, today: day)!;
      }
      expect(s.learned, isTrue);
      expect(reviseAfter(s, correct: false, today: day)!.due, dayKey(addDays(day, 1)));
    });
    test('answering early does not count, late does, right first time needs nothing', () {
      final s = reviseAfter(null, correct: false, today: monday)!;
      expect(reviseAfter(s, correct: true, today: monday)!.step, 0);
      expect(reviseAfter(s, correct: true, today: addDays(monday, 30))!.due, k(33));
      expect(reviseAfter(null, correct: true, today: monday), isNull);
    });
  });

  group('streaks', () {
    test('today does not break it, a missed day does', () {
      expect(currentStreak(StreakDays({k(-1), k(-2)}, {}), monday), 2);
      expect(currentStreak(StreakDays({k(0), k(-1), k(-2)}, {}), monday), 3);
      expect(currentStreak(StreakDays({k(-2), k(-3)}, {}), monday), 0);
    });
    test('freezes bridge days without adding to the count', () {
      final d = StreakDays({k(0), k(-2)}, {k(-1)});
      expect(currentStreak(d, monday), 2);
      expect(longestStreak(d), 2);
    });
    test('freezes are only used when they save the streak', () {
      final d = StreakDays({k(-3)}, {});
      expect(daysToFreeze(d, monday, 2), [k(-1), k(-2)]);
      expect(daysToFreeze(d, monday, 1), isEmpty);
      expect(daysToFreeze(const StreakDays({}, {}), monday, 2), isEmpty);
      expect(daysToFreeze(StreakDays({k(-1)}, {}), monday, 2), isEmpty);
    });
    test('days survive month ends and clock changes', () {
      expect(dayKey(addDays(DateTime(2026, 12, 31), 1)), '2027-01-01');
      expect(dayKey(addDays(DateTime(2028, 2, 28), 1)), '2028-02-29');
      expect(daysBetween(DateTime(2027, 3, 27), DateTime(2027, 3, 29)), 2);
    });
  });

  test('levels', () {
    expect([0, 99, 100, 299, 300].map(levelForXp), [1, 1, 2, 2, 3]);
  });

  group('picking', () {
    test('sharing out always gives the exact number and never too many', () {
      final r = Random(1);
      for (var i = 0; i < 5000; i++) {
        final names = List.generate(1 + r.nextInt(8), (n) => 's$n');
        final have = {for (final n in names) n: r.nextInt(12)};
        final count = r.nextInt(60);
        final plan = shareOut({for (final n in names) n: r.nextDouble()}, have, count);
        expect(plan.values.fold(0, (a, b) => a + b), min(count, have.values.fold<int>(0, (a, b) => a + b)));
        for (final e in plan.entries) {
          expect(e.value, inInclusiveRange(0, have[e.key]!));
        }
      }
    });
    test('weaker subjects get more', () {
      final plan = shareOut({'weak': const SubjectForm(2, 20).weakness, 'strong': const SubjectForm(19, 20).weakness}, {'weak': 80, 'strong': 80}, 20);
      expect(plan['weak']!, greaterThan(plan['strong']! * 2));
      expect(plan['strong']!, greaterThan(0));
    });
    test('"All of the above" keeps its place', () {
      for (var i = 0; i < 100; i++) {
        final o = optionOrder(['a', 'b', 'c', 'All of the above'], Random(i));
        expect(o[3], 3);
        expect(o.toSet(), {0, 1, 2, 3});
      }
    });
  });

  group('CSV', () {
    test('goes out and comes back the same', () {
      const d = [
        Draft(subject: 'Bio, one', prompt: 'He said "hi"\nand left?', options: ['x, y', 'z'], answer: 1, why: 'Because; yes'),
        Draft(subject: 'S', prompt: 'Letters', options: ['B', 'A', 'D', 'C'], answer: 0),
      ];
      final r = questionsFromCsv(questionsToCsv(d));
      expect(r.problems, isEmpty);
      expect(r.drafts.map((x) => [x.subject, x.prompt, x.options, x.options[x.answer], x.why]).toList(), d.map((x) => [x.subject, x.prompt, x.options, x.options[x.answer], x.why]).toList());
    });
    test('reads semicolons and tells what is wrong', () {
      final r = questionsFromCsv('S;Q1;a;b;;;a\nS;Q2;a;b;;;C\nS;Q3\nS;Q4;a;A;;;a');
      expect(r.drafts.single.prompt, 'Q1');
      expect(r.problems.length, 3);
    });
  });

  group('QuickRevise', () {
    const notes = '''
Osmosis: the movement of water through a partially permeable membrane
Diffusion - the spreading of particles from high to low concentration
Mitochondria are the organelles that release energy from glucose.
Active transport is the movement of particles against a concentration gradient.
The cell wall is made of cellulose and gives plant cells their shape.
DNA was described by James Watson and Francis Crick in 1953.
Ribosomes build proteins from amino acids inside every living cell.
Q: What carries oxygen in blood?
A: Haemoglobin
''';
    test('makes sound questions from notes', () {
      for (var seed = 0; seed < 50; seed++) {
        final qs = questionsFromNotes(notes, random: Random(seed));
        expect(qs.length, greaterThanOrEqualTo(6));
        for (final q in qs) {
          expect(q.options.map((o) => o.toLowerCase()).toSet().length, q.options.length);
          expect(q.options.length, inInclusiveRange(3, 4));
          expect(q.answer, inInclusiveRange(0, q.options.length - 1));
          final a = q.options[q.answer].toLowerCase();
          expect(RegExp('\\b${RegExp.escape(a)}\\b').hasMatch(q.prompt.toLowerCase()), isFalse, reason: '${q.prompt} gives away $a');
        }
      }
      for (final q in questionsFromNotes(notes, random: Random(3))) {
        // Shown so the wording can be read.
        // ignore: avoid_print
        print('${q.prompt.replaceAll('\n\n', ' ')} -> ${q.options} = ${q.options[q.answer]}');
      }
    });
    test('copes with nothing, nonsense and very long notes', () {
      for (final t in ['', '   \n\n', '....', 'one two', '# ', 'Q:\nA:', 'a: b: c: d', '((((']) {
        expect(questionsFromNotes(t), isEmpty, reason: t);
      }
      final w = Stopwatch()..start();
      expect(questionsFromNotes(notes * 90).length, lessThanOrEqualTo(30));
      expect(w.elapsed, lessThan(const Duration(seconds: 10)));
    });
  });
}
