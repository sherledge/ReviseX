import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import '../store.dart';
import '../widgets/common.dart';
import 'quiz.dart';

const dailyCount = 5;

/// Starts a quiz, checking first about one that is still unfinished.
Future<void> launchQuiz(BuildContext context, WidgetRef ref, QuizMode mode, List<Question> list, {String? title, int? seconds, bool exam = false}) async {
  final store = ref.read(storeProvider);
  if (list.isEmpty) {
    say(context, 'There are no questions here yet.');
    return;
  }
  final open = store.run;
  if (open != null && open.picks.isNotEmpty && !open.finished) {
    final replace = await confirm(
      context,
      title: 'Leave "${open.title}"?',
      body: 'You stopped at question ${open.picks.length + 1} of ${open.ids.length}. Your answers so far are saved, but you will not be able to go on with that quiz.',
      yes: 'Start new quiz',
      no: 'Go back',
    );
    if (!replace || !context.mounted) return;
  }
  await store.start(mode, list, title: title, seconds: seconds, exam: exam);
  if (context.mounted) await resumeQuiz(context);
}

/// Closes setup and result pages, so a quiz always leads back to the main tabs.
Future<void> resumeQuiz(BuildContext context) => Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const QuizScreen()), (r) => r.isFirst);

/// Up to 20 due questions, so a long break does not turn into a wall.
void launchRevision(BuildContext context, WidgetRef ref) => launchQuiz(context, ref, QuizMode.revision, ref.read(storeProvider).dueQuestions.take(20).toList()..shuffle());

void launchDaily(BuildContext context, WidgetRef ref) => launchQuiz(context, ref, QuizMode.daily, ref.read(storeProvider).pickSmart(dailyCount));
