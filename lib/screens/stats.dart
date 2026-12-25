import 'dart:math';

import 'package:flutter/material.dart' hide Badge;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../logic/days.dart';
import '../logic/progress.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/common.dart';

class StatsTab extends ConsumerWidget {
  const StatsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(storeProvider);
    final c = context.rx;
    final level = s.level;
    final from = xpForLevel(level), to = xpForLevel(level + 1);
    final tried = [
      for (final n in s.subjects)
        if (s.form(n).answered > 0) n
    ]..sort((a, b) => s.form(a).accuracy!.compareTo(s.form(b).accuracy!));
    return PageBody(children: [
      const SizedBox(height: 10),
      Text('Progress', style: context.type.headlineMedium),
      const SizedBox(height: 18),
      Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Expanded(child: Text('Level $level, ${levelName(level).toLowerCase()}', style: context.type.titleLarge)),
        Text('${s.xp} XP', style: mono.copyWith(fontSize: 18, color: c.ink)),
      ]),
      const SizedBox(height: 8),
      Bar((s.xp - from) / (to - from)),
      const SizedBox(height: 6),
      Text('${to - s.xp} XP to level ${level + 1}', style: context.type.bodySmall),
      const SizedBox(height: 24),
      _Numbers({
        'Best streak': plural(s.bestStreak, 'day'),
        'Answered': '${s.answeredTotal}',
        'Right': s.answeredTotal == 0 ? '-' : '${(s.correctTotal / s.answeredTotal * 100).round()}%',
      }),
      const SectionTitle('This week'),
      WeekChart(s),
      const SectionTitle('Last 15 weeks'),
      YearGrid(s),
      const SectionTitle('Subjects, weakest first'),
      if (tried.isEmpty) Text('Answer a few questions and your weak spots show up here.', style: context.type.bodyMedium!.copyWith(color: c.soft)),
      for (final name in tried)
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Column(children: [
            Row(children: [
              Expanded(child: Text(name, style: context.type.bodyMedium!.copyWith(fontWeight: FontWeight.w500))),
              Text('${(s.form(name).accuracy! * 100).round()}%', style: mono.copyWith(fontSize: 17, color: c.ink)),
            ]),
            const SizedBox(height: 6),
            Bar(s.form(name).accuracy!, height: 8),
          ]),
        ),
      if (tried.isNotEmpty) Text('Based on your last 40 answers in each subject.', style: context.type.bodySmall),
      const SectionTitle('Smart revision'),
      _Numbers({'Due now': '${s.dueQuestions.length}', 'In progress': '${s.learning}', 'Learned': '${s.learned}'}),
      const SizedBox(height: 10),
      Text('A missed question comes back after 1, 3, 7 and 16 days. Get it right each time and it counts as learned.', style: context.type.bodySmall),
      const SectionTitle('Badges'),
      for (final b in s.allBadges) _BadgeRow(b),
    ]);
  }
}

class _Numbers extends StatelessWidget {
  final Map<String, String> items;
  const _Numbers(this.items);
  @override
  Widget build(BuildContext context) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (final MapEntry(key: label, value: v) in items.entries)
          Expanded(
            child: MergeSemantics(
              child: Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    FittedBox(fit: BoxFit.scaleDown, child: Text(v, style: context.type.headlineMedium!.copyWith(fontSize: 25))),
                    Text(label, style: context.type.bodySmall),
                  ])),
            ),
          ),
      ]);
}

/// Questions answered on each of the last seven days.
class WeekChart extends StatelessWidget {
  final Store s;
  const WeekChart(this.s, {super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.rx;
    final list = [for (var i = 6; i >= 0; i--) addDays(s.today, -i)];
    final counts = [for (final d in list) s.day(d).answered];
    final top = max(s.goal, counts.reduce(max));
    const height = 120.0;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(
        height: height + 6 + MediaQuery.textScalerOf(context).scale(18),
        child: Stack(children: [
          // The daily goal, as a line to reach.
          Positioned(left: 0, right: 0, bottom: height * s.goal / top, child: Container(height: 1.5, color: c.line)),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Semantics(
                  label: '${weekdayNames[list[i].weekday - 1]}: ${plural(counts[i], 'question')}',
                  excludeSemantics: true,
                  child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                    if (counts[i] > 0) Text('${counts[i]}', style: mono.copyWith(fontSize: 14, color: c.ink, height: 1.2)),
                    const SizedBox(height: 3),
                    Container(
                      width: 24,
                      height: counts[i] == 0 ? 3 : max(4, height * counts[i] / top),
                      decoration: BoxDecoration(color: counts[i] == 0 ? c.line : c.violet, borderRadius: const BorderRadius.vertical(top: Radius.circular(4))),
                    ),
                  ]),
                ),
              ),
          ]),
        ]),
      ),
      const SizedBox(height: 6),
      Row(children: [
        for (final d in list)
          Expanded(child: Text(weekdayLetters[d.weekday - 1], textAlign: TextAlign.center, style: context.type.bodySmall!.copyWith(color: d == s.today ? c.ink : c.soft))),
      ]),
      const SizedBox(height: 8),
      Text('Questions a day. The line is your goal of ${s.goal}.', style: context.type.bodySmall),
    ]);
  }
}

/// One square per day; the stronger the colour, the more was answered.
class YearGrid extends StatelessWidget {
  final Store s;
  const YearGrid(this.s, {super.key});
  static const weeks = 15;

  @override
  Widget build(BuildContext context) {
    final c = context.rx;
    final monday = addDays(s.today, 1 - s.today.weekday);
    Color shade(int n) => n == 0
        ? c.raised
        : Color.lerp(
            c.raised,
            c.marker,
            n >= s.goal
                ? 1
                : n >= s.goal / 2
                    ? 0.65
                    : 0.38)!;
    var active = 0;
    final columns = [
      for (var w = weeks - 1; w >= 0; w--)
        [
          for (var d = 0; d < 7; d++)
            () {
              final date = addDays(monday, d - 7 * w);
              if (date.isAfter(s.today)) return null;
              final n = s.day(date).answered;
              if (n > 0) active++;
              return n;
            }(),
        ],
    ];
    Widget square(Color color) =>
        AspectRatio(aspectRatio: 1, child: Container(margin: const EdgeInsets.all(1.5), decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Semantics(
        label: 'You studied on ${plural(active, 'day')} in the last $weeks weeks',
        child: Row(children: [
          for (final col in columns) Expanded(child: Column(children: [for (final n in col) square(n == null ? Colors.transparent : shade(n))])),
        ]),
      ),
      const SizedBox(height: 8),
      Row(children: [
        Expanded(child: Text(plural(active, 'study day'), style: context.type.bodySmall)),
        Text('None ', style: context.type.bodySmall),
        for (final n in [0, 1, (s.goal / 2).ceil(), s.goal]) SizedBox(width: 17, child: square(shade(n))),
        Text(' Goal', style: context.type.bodySmall),
      ]),
    ]);
  }
}

class _BadgeRow extends StatelessWidget {
  final Badge badge;
  const _BadgeRow(this.badge);
  @override
  Widget build(BuildContext context) {
    final c = context.rx;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(color: badge.earned ? c.marker : c.raised, borderRadius: BorderRadius.circular(12)),
          child: Icon(badge.earned ? Icons.military_tech : Icons.lock_outline, color: badge.earned ? c.onMarker : c.soft, semanticLabel: badge.earned ? 'Earned' : 'Locked'),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(badge.name, style: context.type.titleMedium!.copyWith(fontSize: 16)),
            Text(badge.how, style: context.type.bodySmall),
          ]),
        ),
        if (!badge.earned) Text('${badge.have}/${badge.need}', style: mono.copyWith(fontSize: 15, color: c.soft)),
      ]),
    );
  }
}
