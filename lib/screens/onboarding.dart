import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lottie/lottie.dart';

import '../store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'settings.dart';

class Onboarding extends ConsumerWidget {
  const Onboarding({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(storeProvider);
    final paused = s.pausedSubjects;
    final big = context.type.displayLarge!.copyWith(fontSize: 40);
    return Scaffold(
      body: SafeArea(
        child: PageBody(children: [
          Align(
            alignment: Alignment.centerLeft,
            child: ExcludeSemantics(child: SizedBox(width: 130, height: 130, child: Lottie.asset('assets/animations/giraffe.json', animate: !MediaQuery.disableAnimationsOf(context)))),
          ),
          const SizedBox(height: 12),
          Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [Text('A little ', style: big), Highlighted('every day', style: big)]),
          const SizedBox(height: 14),
          Text('Five questions a day keep your streak alive. What you get wrong comes back until you know it.', style: context.type.bodyLarge),
          const SectionTitle('What are you studying?'),
          Wrap(spacing: 8, runSpacing: 4, children: [
            for (final n in builtInSubjects) FilterChip(label: Text(n), selected: !paused.contains(n), onSelected: (on) => s.setPaused(n, !on)),
          ]),
          const SizedBox(height: 8),
          Text('Something else? You can add your own notes and questions for any subject.', style: context.type.bodySmall),
          const SectionTitle('Questions a day'),
          Choice(options: goalOptions, value: s.goal, onChanged: (v) => s.set('goal', v)),
        ]),
      ),
      bottomNavigationBar: BottomAction(children: [
        FilledButton(onPressed: () => s.set('onboarded', true), child: const Text('Start revising')),
      ]),
    );
  }
}
