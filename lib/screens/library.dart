import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import '../logic/csv.dart';
import '../logic/draft.dart';
import '../platform.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'editor.dart';
import 'launch.dart';
import 'notes.dart';

class LibraryTab extends ConsumerWidget {
  const LibraryTab({super.key});

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    try {
      final file = await Phone.openText();
      if (file == null || !context.mounted) return;
      final r = questionsFromCsv(file.text);
      final note = r.problems.isEmpty ? '' : '\n\nSkipped ${plural(r.problems.length, 'row')}:\n${r.problems.take(5).join('\n')}${r.problems.length > 5 ? '\n...' : ''}';
      if (r.drafts.isEmpty) {
        await showDialog<void>(
          context: context,
          builder: (c) => AlertDialog(
            title: const Text('No questions found'),
            content: SingleChildScrollView(child: Text('Each row needs these columns:\n${csvHeader.join(', ')}$note')),
            actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('OK'))],
          ),
        );
        return;
      }
      final yes = await confirm(context, title: 'Add ${plural(r.drafts.length, 'question')}?', body: 'From "${file.name}".$note', yes: 'Add');
      if (!yes) return;
      await ref.read(storeProvider).addQuestions(r.drafts, Source.mine);
      if (context.mounted) say(context, 'Added ${plural(r.drafts.length, 'question')}.');
    } catch (e) {
      if (context.mounted) say(context, phoneError(e));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(storeProvider);
    final paused = s.pausedSubjects;
    final own = s.subjects.where((n) => !builtInSubjects.contains(n));
    Widget row(String name) {
      final off = paused.contains(name);
      return ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(name),
        subtitle: Text(plural(s.inSubject(name).length, 'question') + (off ? ', left out of quizzes' : '')),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => open(context, SubjectScreen(name)),
      );
    }

    return PageBody(children: [
      const SizedBox(height: 10),
      Row(children: [
        Expanded(child: Text('Library', style: context.type.headlineMedium)),
        IconButton(icon: const Icon(Icons.search), tooltip: 'Search questions', onPressed: () => open(context, const SearchScreen())),
      ]),
      const SizedBox(height: 14),
      ActionRow(icon: Icons.bolt_outlined, title: 'QuickRevise', detail: 'Make questions from your notes', strong: true, onTap: () => open(context, const NotesScreen())),
      ActionRow(icon: Icons.add, title: 'Write a question', detail: 'With your own options and explanation', onTap: () => open(context, const EditorScreen())),
      ActionRow(icon: Icons.upload_file_outlined, title: 'Import a CSV file', detail: 'From a spreadsheet, many at once', onTap: () => _import(context, ref)),
      const SectionTitle('Your decks'),
      if (own.isEmpty) Text('Questions you add appear here.', style: context.type.bodyMedium!.copyWith(color: context.rx.soft)),
      for (final name in own) row(name),
      const SectionTitle('Built-in subjects'),
      for (final name in builtInSubjects) row(name),
    ]);
  }
}

class SubjectScreen extends ConsumerWidget {
  final String name;
  const SubjectScreen(this.name, {super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(storeProvider);
    final all = s.inSubject(name, withHidden: true);
    final ask = all.where((q) => !q.hidden).toList();
    final own = all.where((q) => q.source != Source.bank).toList();
    final builtIn = builtInSubjects.contains(name);
    return Scaffold(
      appBar: AppBar(title: Text(name), actions: [
        if (own.isNotEmpty)
          PopupMenuButton<String>(
            color: context.rx.raised,
            onSelected: (v) async {
              if (v == 'export') {
                await exportQuestions(context, own, name);
                return;
              }
              final yes = await confirm(context, title: 'Delete ${plural(own.length, 'question')}?', body: 'This deletes the questions you added to "$name". It cannot be undone.', yes: 'Delete');
              if (!yes) return;
              await s.deleteQuestions({for (final q in own) q.id});
              if (!builtIn) await s.setPaused(name, false);
              if (context.mounted && !builtIn) Navigator.pop(context);
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'export', child: Text('Export as CSV', style: context.type.bodyLarge)),
              PopupMenuItem(value: 'delete', child: Text(builtIn ? 'Delete my questions' : 'Delete deck', style: context.type.bodyLarge)),
            ],
          ),
      ]),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            itemCount: all.length + 1,
            itemBuilder: (_, i) => i == 0
                ? SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Use in quizzes'),
                    subtitle: const Text('For the daily five, smart quiz and revision'),
                    value: !s.pausedSubjects.contains(name),
                    onChanged: (on) => s.setPaused(name, !on),
                  )
                : QuestionTile(all[i - 1]),
          ),
        ),
      ),
      bottomNavigationBar: BottomAction(children: [
        FilledButton(
          onPressed: ask.isEmpty ? null : () => launchQuiz(context, ref, QuizMode.custom, (ask..shuffle()).take(20).toList(), title: name),
          child: Text('Quiz me on ${ask.length > 20 ? '20 of these' : plural(ask.length, 'question')}'),
        ),
      ]),
    );
  }
}

Future<void> exportQuestions(BuildContext context, List<Question> list, String name) async {
  try {
    final csv = questionsToCsv([for (final q in list) Draft(subject: q.subject, prompt: q.prompt, options: q.options, answer: q.answer, why: q.why)]);
    final done = await Phone.saveText('${name.replaceAll(RegExp(r'[\\/:*?"<>|]'), ' ')}.csv', csv);
    if (done && context.mounted) say(context, 'Saved ${plural(list.length, 'question')}.');
  } catch (e) {
    if (context.mounted) say(context, phoneError(e));
  }
}

class QuestionTile extends ConsumerWidget {
  final Question q;
  const QuestionTile(this.q, {super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.rx;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(shortPrompt(q.prompt), maxLines: 2, overflow: TextOverflow.ellipsis, style: context.type.bodyMedium!.copyWith(fontWeight: FontWeight.w500, color: q.hidden ? c.soft : c.ink)),
      subtitle: q.hidden ? const Text('Not being asked') : null,
      trailing: q.bookmarked ? Icon(Icons.bookmark, color: c.soft, semanticLabel: 'Bookmarked') : null,
      onTap: () => showModalBottomSheet<void>(context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => _QuestionSheet(q.id)),
    );
  }
}

class _QuestionSheet extends ConsumerWidget {
  final int id;
  const _QuestionSheet(this.id);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(storeProvider);
    final q = s.questions[id];
    if (q == null) return const SizedBox.shrink();
    final c = context.rx;
    final own = q.source != Source.bank;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 0, 22, 28),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(q.subject, style: context.type.bodySmall),
        const SizedBox(height: 6),
        Text(q.prompt, style: context.type.titleMedium),
        const SizedBox(height: 14),
        for (var i = 0; i < q.options.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(width: 30, child: i == q.answer ? Icon(Icons.check, size: 20, color: c.good, semanticLabel: 'Right answer') : null),
              Expanded(child: Text(q.options[i], style: context.type.bodyMedium!.copyWith(fontWeight: i == q.answer ? FontWeight.w700 : null))),
            ]),
          ),
        if (q.why.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text(q.why, style: context.type.bodyMedium)),
        const SizedBox(height: 12),
        Wrap(spacing: 4, children: [
          TextButton.icon(onPressed: () => s.setBookmark(id, !q.bookmarked), icon: Icon(q.bookmarked ? Icons.bookmark : Icons.bookmark_border), label: Text(q.bookmarked ? 'Bookmarked' : 'Bookmark')),
          TextButton.icon(
              onPressed: () => s.setHidden(id, !q.hidden),
              icon: Icon(q.hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined),
              label: Text(q.hidden ? 'Ask again' : "Don't ask again")),
          if (own)
            TextButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  open(context, EditorScreen(question: q));
                },
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit')),
          if (own)
            TextButton.icon(
                onPressed: () async {
                  final yes = await confirm(context, title: 'Delete this question?', body: 'It cannot be undone.', yes: 'Delete');
                  if (!yes || !context.mounted) return;
                  Navigator.pop(context);
                  await s.deleteQuestions({id});
                },
                icon: const Icon(Icons.delete_outline),
                label: const Text('Delete')),
        ]),
      ]),
    );
  }
}

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});
  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  String _text = '';

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(storeProvider);
    final words = _text.toLowerCase().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    final found = words.isEmpty
        ? const <Question>[]
        : s.questions.values.where((q) {
            if (q.retired) return false;
            final all = '${q.prompt} ${q.options.join(' ')}'.toLowerCase();
            return words.every(all.contains);
          }).toList();
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: TextField(
            autofocus: true,
            textInputAction: TextInputAction.search,
            onChanged: (v) => setState(() => _text = v),
            decoration: const InputDecoration(hintText: 'Search all questions', isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12)),
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            itemCount: found.length + 1,
            itemBuilder: (_, i) => i == 0
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(words.isEmpty ? 'Try a topic, such as "deadlock" or "B+ tree".' : found.isEmpty ? 'Nothing matches.' : plural(found.length, 'question'), style: context.type.bodySmall))
                : QuestionTile(found[i - 1]),
          ),
        ),
      ),
    );
  }
}
