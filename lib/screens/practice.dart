import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'launch.dart';

const timerOptions = {0: 'Off', 15: '15 s', 30: '30 s', 60: '60 s', 90: '90 s'};

class PracticeTab extends ConsumerWidget {
  const PracticeTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(storeProvider);
    final due = s.dueQuestions.length, wrong = s.mistakes.length, saved = s.bookmarked.length;
    return PageBody(children: [
      const SizedBox(height: 10),
      Text('Practice', style: context.type.headlineMedium),
      const SizedBox(height: 18),
      ActionRow(icon: Icons.auto_awesome_outlined, title: 'Smart quiz', detail: 'More questions from your weak subjects', strong: true, onTap: () => open(context, const SmartSetup())),
      ActionRow(icon: Icons.tune, title: 'Custom quiz', detail: 'Choose subjects, length, timer and exam mode', onTap: () => open(context, const CustomSetup())),
      const SectionTitle('Go over again'),
      ActionRow(icon: Icons.history_edu, title: 'Smart revision', detail: due > 0 ? 'Due today' : 'Nothing due today', count: '$due', onTap: due > 0 ? () => launchRevision(context, ref) : null),
      ActionRow(
          icon: Icons.replay,
          title: 'Mistakes',
          detail: 'Questions you got wrong the last time',
          count: '$wrong',
          onTap: wrong > 0 ? () => launchQuiz(context, ref, QuizMode.mistakes, (s.mistakes..shuffle()).take(20).toList()) : null),
      ActionRow(
          icon: Icons.bookmark_border,
          title: 'Bookmarks',
          detail: saved > 0 ? 'Questions you saved' : 'Tap the bookmark in a quiz to save a question',
          count: '$saved',
          onTap: saved > 0 ? () => launchQuiz(context, ref, QuizMode.bookmarks, (s.bookmarked..shuffle()).take(20).toList()) : null),
    ]);
  }
}

class SmartSetup extends ConsumerStatefulWidget {
  const SmartSetup({super.key});
  @override
  ConsumerState<SmartSetup> createState() => _SmartSetupState();
}

class _SmartSetupState extends ConsumerState<SmartSetup> {
  int _count = 10;

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(storeProvider);
    final plan = s.smartPlan(_count).entries.where((e) => e.value > 0).toList()..sort((a, b) => b.value.compareTo(a.value));
    final total = plan.fold(0, (sum, e) => sum + e.value);
    final most = plan.isEmpty ? 1 : plan.first.value;
    return Scaffold(
      appBar: AppBar(title: const Text('Smart quiz')),
      body: PageBody(children: [
        Text('The weaker a subject, the more questions you get from it. This is worked out from your last 40 answers in each one.', style: context.type.bodyMedium),
        const SectionTitle('Length'),
        Choice(options: const {5: '5', 10: '10', 20: '20', 30: '30', 50: '50'}, value: _count, onChanged: (v) => setState(() => _count = v)),
        const SectionTitle('Your mix'),
        if (plan.isEmpty) const Text('All subjects are paused. Turn some on in the Library.'),
        for (final MapEntry(key: name, value: n) in plan)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Expanded(
                  child: Text.rich(TextSpan(children: [
                    TextSpan(text: name, style: context.type.titleMedium!.copyWith(fontSize: 16)),
                    TextSpan(text: s.form(name).accuracy == null ? '   not tried yet' : '   ${(s.form(name).accuracy! * 100).round()}% right', style: context.type.bodySmall),
                  ])),
                ),
                Text('$n', style: mono.copyWith(fontSize: 18, color: context.rx.ink)),
              ]),
              const SizedBox(height: 6),
              Bar(n / most, height: 8),
            ]),
          ),
      ]),
      bottomNavigationBar: BottomAction(children: [
        FilledButton(onPressed: total == 0 ? null : () => launchQuiz(context, ref, QuizMode.smart, s.pickSmart(_count)), child: Text('Start ${plural(total, 'question')}')),
      ]),
    );
  }
}

class CustomSetup extends ConsumerStatefulWidget {
  const CustomSetup({super.key});
  @override
  ConsumerState<CustomSetup> createState() => _CustomSetupState();
}

class _CustomSetupState extends ConsumerState<CustomSetup> {
  late final Set<String> _subjects = ref.read(storeProvider).activeSubjects.toSet();
  Pool _pool = Pool.all;
  int _count = 20;
  late int _seconds = ref.read(storeProvider).seconds;
  bool _exam = false;

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(storeProvider);
    final found = s.pickCustom(_subjects, _pool, _count).length;
    return Scaffold(
      appBar: AppBar(title: const Text('Custom quiz')),
      body: PageBody(children: [
        const SectionTitle('Subjects'),
        Wrap(spacing: 8, runSpacing: 4, children: [
          for (final name in s.subjects)
            FilterChip(label: Text(name), selected: _subjects.contains(name), onSelected: (on) => setState(() => on ? _subjects.add(name) : _subjects.remove(name))),
        ]),
        const SectionTitle('Which questions'),
        Choice(
            options: const {Pool.all: 'All', Pool.unseen: 'New to me', Pool.wrong: 'Got wrong', Pool.bookmarked: 'Bookmarked'}, value: _pool, onChanged: (v) => setState(() => _pool = v)),
        const SectionTitle('Length'),
        Choice(options: const {10: '10', 20: '20', 30: '30', 50: '50', 100: '100'}, value: _count, onChanged: (v) => setState(() => _count = v)),
        const SectionTitle('Time per question'),
        Choice(options: timerOptions, value: _seconds, onChanged: (v) => setState(() => _seconds = v)),
        const SizedBox(height: 18),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Exam mode'),
          subtitle: const Text('Answers are only shown at the end'),
          value: _exam,
          onChanged: (v) => setState(() => _exam = v),
        ),
      ]),
      bottomNavigationBar: BottomAction(children: [
        FilledButton(
          onPressed: found == 0
              ? null
              : () => launchQuiz(context, ref, QuizMode.custom, s.pickCustom(_subjects, _pool, _count), title: _exam ? 'Exam' : null, seconds: _seconds, exam: _exam),
          child: Text(_subjects.isEmpty ? 'Choose a subject' : found == 0 ? 'No questions match' : 'Start ${plural(found, 'question')}'),
        ),
      ]),
    );
  }
}
