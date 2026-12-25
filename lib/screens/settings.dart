import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'library.dart';
import 'practice.dart';

const goalOptions = {5: '5', 10: '10', 20: '20', 30: '30', 50: '50'};

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(storeProvider);
    final own = s.questions.values.where((q) => q.source != Source.bank).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: PageBody(children: [
        const SectionTitle('Questions a day'),
        Choice(options: goalOptions, value: s.goal, onChanged: (v) => s.set('goal', v)),
        const SectionTitle('Time per question'),
        Choice(options: timerOptions, value: s.seconds, onChanged: (v) => s.set('seconds', v)),
        const SectionTitle('Look'),
        Choice(options: const {'system': 'Same as phone', 'light': 'Light', 'dark': 'Dark'}, value: s.theme, onChanged: (v) => s.set('theme', v)),
        const SizedBox(height: 18),
        SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Vibrate on answers'), value: s.vibrate, onChanged: (v) => s.set('vibrate', v)),
        const SectionTitle('Streak freezes'),
        Text('Every 7 days in a row earns a freeze. It covers a missed day by itself. You can hold two, and you have ${s.freezes} now.', style: context.type.bodyMedium),
        const SectionTitle('Your data'),
        Text('Everything stays on this phone. ReviseX has no account and sends nothing anywhere.', style: context.type.bodyMedium),
        const SizedBox(height: 8),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.download_outlined),
          title: const Text('Export my questions'),
          subtitle: Text(own.isEmpty ? 'You have not added any yet' : '${plural(own.length, 'question')}, as a CSV file'),
          enabled: own.isNotEmpty,
          onTap: () => exportQuestions(context, own, 'My ReviseX questions'),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.restart_alt),
          title: const Text('Reset my progress'),
          subtitle: const Text('Answers, streak, XP and revision'),
          onTap: () async {
            final yes = await confirm(context, title: 'Reset all progress?', body: 'Your answers, streak, XP, badges and revision schedule are deleted. Your questions and bookmarks stay. This cannot be undone.', yes: 'Reset');
            if (!yes) return;
            await s.resetProgress();
            if (context.mounted) say(context, 'Progress reset.');
          },
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.info_outline),
          title: const Text('Licences'),
          onTap: () => showLicensePage(context: context, applicationName: 'ReviseX', applicationVersion: '2.0.1'),
        ),
      ]),
    );
  }
}
