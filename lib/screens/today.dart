import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../logic/days.dart';
import '../logic/progress.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'launch.dart';
import 'notes.dart';
import 'settings.dart';

class TodayTab extends ConsumerWidget {
  const TodayTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(storeProvider);
    final c = context.rx;
    final log = s.todayLog;
    final now = s.today;
    final due = s.dueQuestions.length;
    final run = s.run;
    final resumable = run != null && (run.picks.isNotEmpty || run.finished);
    return PageBody(children: [
      Row(children: [
        Expanded(child: Text('${weekdayNames[now.weekday - 1]}, ${now.day} ${monthNames[now.month - 1]}', style: context.type.bodySmall!.copyWith(fontSize: 15))),
        IconButton(onPressed: () => open(context, const SettingsScreen()), icon: const Icon(Icons.settings_outlined), tooltip: 'Settings'),
      ]),
      const SizedBox(height: 6),
      _StreakLine(s.streak, log.done),
      const SizedBox(height: 18),
      _Week(s),
      const SizedBox(height: 22),
      Row(children: [
        Expanded(child: Text(log.answered >= s.goal ? 'Daily goal reached' : 'Daily goal', style: context.type.titleMedium)),
        Text('${log.answered}/${s.goal}', style: mono.copyWith(fontSize: 19, color: c.ink), semanticsLabel: '${log.answered} of ${s.goal} questions'),
      ]),
      const SizedBox(height: 8),
      Bar(log.answered / s.goal, color: log.answered >= s.goal ? c.good : c.violet),
      const SizedBox(height: 24),
      if (resumable)
        ActionRow(
          icon: Icons.play_circle_outline,
          title: run.finished ? 'See your result' : 'Go on with ${run.title}',
          detail: run.finished ? '${run.title} is finished' : 'Question ${run.picks.length + 1} of ${run.ids.length}',
          strong: true,
          onTap: () => resumeQuiz(context),
        ),
      if (!(resumable && run.mode == QuizMode.daily)) _DailyBlock(done: log.dailyQuiz, onStart: () => launchDaily(context, ref)),
      const SizedBox(height: 14),
      ActionRow(
        icon: Icons.history_edu,
        title: 'Smart revision',
        detail: due > 0
            ? 'Questions you missed before, ready to try again'
            : s.nextDue == null
                ? 'Questions you get wrong will come back here'
                : 'Nothing due today. Next: ${_when(dayFromKey(s.nextDue!), now)}',
        count: due > 0 ? '$due' : null,
        strong: due > 0,
        onTap: due > 0 ? () => launchRevision(context, ref) : null,
      ),
      ActionRow(icon: Icons.bolt_outlined, title: 'QuickRevise', detail: 'Turn your own notes into a quiz', onTap: () => open(context, const NotesScreen())),
    ]);
  }
}

String _when(DateTime d, DateTime now) {
  final n = daysBetween(now, d);
  return n == 1 ? 'tomorrow' : n < 7 ? weekdayNames[d.weekday - 1] : 'in $n days';
}

class _StreakLine extends StatelessWidget {
  final int streak;
  final bool doneToday;
  const _StreakLine(this.streak, this.doneToday);

  @override
  Widget build(BuildContext context) {
    final big = context.type.displayLarge!;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (streak == 0)
        Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [Text('Start ', style: big), Highlighted('day 1', style: big)])
      else
        Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [Highlighted('$streak ${streak == 1 ? 'day' : 'days'}', style: big), Text(' in a row', style: big)]),
      const SizedBox(height: 10),
      Text(
        doneToday
            ? 'Today counts. See you tomorrow.'
            : streak == 0
                ? 'Finish the daily five and your streak begins.'
                : 'Finish the daily five or your goal to keep it going.',
        style: context.type.bodyMedium!.copyWith(color: context.rx.soft),
      ),
    ]);
  }
}

/// The last seven days, today at the right.
class _Week extends StatelessWidget {
  final Store s;
  const _Week(this.s);

  @override
  Widget build(BuildContext context) {
    final c = context.rx;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        for (var i = 6; i >= 0; i--)
          () {
            final d = addDays(s.today, -i);
            final log = s.day(d);
            final state = log.done ? 'done' : log.frozen ? 'covered by a freeze' : i == 0 ? 'not done yet' : 'missed';
            return Semantics(
              label: '${weekdayNames[d.weekday - 1]}: $state',
              excludeSemantics: true,
              child: Column(children: [
                Text(weekdayLetters[d.weekday - 1], style: context.type.bodySmall!.copyWith(color: i == 0 ? c.ink : c.soft, fontWeight: i == 0 ? FontWeight.w700 : null)),
                const SizedBox(height: 6),
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: log.done ? c.marker : log.frozen ? c.raised : null,
                    borderRadius: BorderRadius.circular(10),
                    border: log.done || log.frozen ? null : Border.all(color: i == 0 ? c.ink : c.line, width: i == 0 ? 2 : 1.5),
                  ),
                  child: log.done ? Icon(Icons.check, size: 20, color: c.onMarker) : log.frozen ? Icon(Icons.ac_unit, size: 18, color: c.ink) : null,
                ),
              ]),
            );
          }(),
      ]),
      if (s.freezes > 0) ...[
        const SizedBox(height: 10),
        Text('${plural(s.freezes, 'streak freeze')} saved. ${s.freezes == 1 ? 'It covers' : 'They cover'} a day you miss.', style: context.type.bodySmall),
      ],
    ]);
  }
}

class _DailyBlock extends StatelessWidget {
  final bool done;
  final VoidCallback onStart;
  const _DailyBlock({required this.done, required this.onStart});

  @override
  Widget build(BuildContext context) {
    final c = context.rx;
    if (done) {
      return const ActionRow(done: true, icon: Icons.check_circle_outline, title: 'Daily five done', detail: 'Want more? Try a smart quiz in Practice.');
    }
    return Material(
      color: c.violet,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onStart,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 16, 20),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Daily five', style: context.type.headlineMedium!.copyWith(color: c.onViolet)),
                const SizedBox(height: 4),
                Text('Five questions picked for you. +$xpDailyQuiz XP when you finish.', style: context.type.bodyMedium!.copyWith(color: c.onViolet)),
              ]),
            ),
            const SizedBox(width: 12),
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(color: c.marker, borderRadius: BorderRadius.circular(16)),
              child: Icon(Icons.play_arrow_rounded, size: 34, color: c.onMarker, semanticLabel: 'Start'),
            ),
          ]),
        ),
      ),
    );
  }
}
