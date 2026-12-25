import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import '../logic/draft.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Writes a new question, edits a saved one, or edits a draft from notes. A
/// draft is handed back to the page that opened this instead of being saved.
class EditorScreen extends ConsumerStatefulWidget {
  final Question? question;
  final Draft? draft;
  const EditorScreen({super.key, this.question, this.draft});
  @override
  ConsumerState<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends ConsumerState<EditorScreen> {
  late final Draft _old = widget.draft ??
      (widget.question == null
          ? const Draft(prompt: '', options: [], answer: 0, subject: 'My questions')
          : Draft(prompt: widget.question!.prompt, options: widget.question!.options, answer: widget.question!.answer, why: widget.question!.why, subject: widget.question!.subject));
  late final _prompt = TextEditingController(text: _old.prompt);
  late final _subject = TextEditingController(text: _old.subject);
  late final _why = TextEditingController(text: _old.why);
  late final _options = [for (var i = 0; i < 4; i++) TextEditingController(text: i < _old.options.length ? _old.options[i] : '')];
  late int _answer = _old.answer;
  String? _problem;

  @override
  void dispose() {
    for (final t in [_prompt, _subject, _why, ..._options]) {
      t.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final texts = [for (final o in _options) o.text.trim()];
    final filled = texts.where((t) => t.isNotEmpty).toList();
    final problem = _prompt.text.trim().isEmpty
        ? 'Write the question first.'
        : filled.length < 2
            ? 'Give at least two options.'
            : filled.map((t) => t.toLowerCase()).toSet().length < filled.length
                ? 'Two options are the same.'
                : texts[_answer].isEmpty
                    ? 'The option marked as right is empty.'
                    : null;
    if (problem != null) {
      setState(() => _problem = problem);
      return;
    }
    final d = Draft(
      prompt: _prompt.text.trim(),
      options: filled,
      answer: filled.indexOf(texts[_answer]),
      why: _why.text.trim(),
      subject: _subject.text.trim().isEmpty ? 'My questions' : _subject.text.trim(),
    );
    final store = ref.read(storeProvider);
    if (widget.question != null) {
      await store.editQuestion(widget.question!.id, d);
    } else if (widget.draft == null) {
      await store.addQuestions([d], Source.mine);
    }
    if (!mounted) return;
    if (widget.draft == null) say(context, 'Saved in "${d.subject}".');
    Navigator.pop(context, d);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.question == null && widget.draft == null ? 'New question' : 'Edit question')),
      body: PageBody(children: [
        const SizedBox(height: 8),
        TextField(controller: _prompt, minLines: 2, maxLines: 8, textCapitalization: TextCapitalization.sentences, decoration: const InputDecoration(labelText: 'Question', alignLabelWithHint: true)),
        const SectionTitle('Options'),
        Text('Tap the circle next to the right answer. The last two can stay empty.', style: context.type.bodySmall),
        const SizedBox(height: 10),
        for (var i = 0; i < 4; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(children: [
              Radio<int>(value: i, groupValue: _answer, onChanged: (v) => setState(() => _answer = v!)),
              const SizedBox(width: 4),
              Expanded(child: TextField(controller: _options[i], minLines: 1, maxLines: 3, decoration: InputDecoration(labelText: 'Option ${'ABCD'[i]}'))),
            ]),
          ),
        const SectionTitle('Extra'),
        TextField(controller: _why, minLines: 2, maxLines: 6, textCapitalization: TextCapitalization.sentences, decoration: const InputDecoration(labelText: 'Explanation (optional)', alignLabelWithHint: true)),
        if (widget.draft == null) ...[
          const SizedBox(height: 12),
          TextField(controller: _subject, textCapitalization: TextCapitalization.sentences, decoration: const InputDecoration(labelText: 'Deck or subject')),
        ],
      ]),
      bottomNavigationBar: Padding(
        // Keeps the button above the keyboard.
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: BottomAction(children: [
          if (_problem != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(_problem!, style: context.type.bodyMedium!.copyWith(color: context.rx.bad))),
          FilledButton(onPressed: _save, child: const Text('Save question')),
        ]),
      ),
    );
  }
}
