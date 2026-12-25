import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import '../logic/draft.dart';
import '../logic/notes.dart';
import '../platform.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'editor.dart';
import 'launch.dart';

const _maxNotes = 60000;

List<Draft> _make(String notes) => questionsFromNotes(notes);

/// QuickRevise, step one: the notes.
class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});
  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final _title = TextEditingController();
  final _notes = TextEditingController();
  bool _working = false;
  String? _problem;

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _file() async {
    try {
      final f = await Phone.openText();
      if (f == null || !mounted) return;
      setState(() {
        _notes.text = f.text.length > _maxNotes ? f.text.substring(0, _maxNotes) : f.text;
        if (_title.text.trim().isEmpty) _title.text = f.name;
        _problem = f.text.length > _maxNotes ? 'That file is long, so only the first part was loaded.' : null;
      });
    } catch (e) {
      if (mounted) setState(() => _problem = phoneError(e));
    }
  }

  Future<void> _go() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _working = true;
      _problem = null;
    });
    final drafts = await compute(_make, _notes.text);
    if (!mounted) return;
    setState(() {
      _working = false;
      if (drafts.isEmpty) _problem = 'There is not enough here to make questions. Add more full sentences, or definitions such as "Term: meaning".';
    });
    if (drafts.isEmpty) return;
    final title = _title.text.trim();
    await open(context, DraftsScreen(title: title.isEmpty ? 'My notes' : title, drafts: drafts));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('QuickRevise')),
      body: PageBody(children: [
        Text('Paste your notes and get a quiz. It all happens on your phone, without the internet.', style: context.type.bodyMedium),
        const SizedBox(height: 18),
        TextField(controller: _title, textCapitalization: TextCapitalization.sentences, decoration: const InputDecoration(labelText: 'Deck name', hintText: 'Such as "Biology, chapter 3"')),
        const SizedBox(height: 12),
        TextField(
          controller: _notes,
          minLines: 9,
          maxLines: 16,
          maxLength: _maxNotes,
          buildCounter: (_, {required currentLength, required isFocused, required maxLength}) => null,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(alignLabelWithHint: true, labelText: 'Your notes', hintText: 'Osmosis: movement of water through a membrane\n\nThe mitochondria release energy from glucose.\n\nQ: What carries oxygen in blood?\nA: Haemoglobin'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(onPressed: _working ? null : _file, icon: const Icon(Icons.description_outlined), label: const Text('Open a text file')),
        const SectionTitle('What works best'),
        Text('Definitions ("Term: meaning"), clear full sentences, and lines starting with Q: and A:. For a PDF or Word file, copy the text and paste it here.', style: context.type.bodyMedium!.copyWith(color: context.rx.soft)),
      ]),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: BottomAction(children: [
          if (_problem != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(_problem!, style: context.type.bodyMedium!.copyWith(color: context.rx.bad))),
          FilledButton(onPressed: _working || _notes.text.trim().isEmpty ? null : _go, child: Text(_working ? 'Reading your notes...' : 'Make questions')),
        ]),
      ),
    );
  }
}

/// Step two: check what was made, then save it as a deck.
class DraftsScreen extends ConsumerStatefulWidget {
  final String title;
  final List<Draft> drafts;
  const DraftsScreen({super.key, required this.title, required this.drafts});
  @override
  ConsumerState<DraftsScreen> createState() => _DraftsScreenState();
}

class _DraftsScreenState extends ConsumerState<DraftsScreen> {
  late final List<Draft> _drafts = [...widget.drafts];

  Future<void> _save({required bool start}) async {
    final store = ref.read(storeProvider);
    final before = store.questions.keys.toSet();
    await store.addQuestions([for (final d in _drafts) Draft(prompt: d.prompt, options: d.options, answer: d.answer, why: d.why, subject: widget.title)], Source.notes);
    if (!mounted) return;
    final added = [for (final q in store.questions.values) if (!before.contains(q.id)) q];
    if (!start) say(context, 'Saved as "${widget.title}" in your Library.');
    // Pages under this one go away first, so an open quiz that is kept does
    // not lead back to drafts that are already saved.
    final nav = Navigator.of(context);
    if (start) await launchQuiz(context, ref, QuizMode.notes, added..shuffle(), title: widget.title);
    if (mounted && (ModalRoute.of(context)?.isActive ?? false)) nav.popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.rx;
    return Scaffold(
      appBar: AppBar(title: Text(plural(_drafts.length, 'question'))),
      body: PageBody(children: [
        Text('Remove any that make no sense, or tap one to change it.', style: context.type.bodyMedium!.copyWith(color: c.soft)),
        const SizedBox(height: 14),
        for (final (i, d) in _drafts.indexed)
          Padding(
            key: ObjectKey(d),
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: c.surface,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: c.line)),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () async {
                  final changed = await open<Draft>(context, EditorScreen(draft: d));
                  if (changed != null) setState(() => _drafts[i] = changed);
                },
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(d.prompt.replaceAll('\n\n', '\n'), style: context.type.bodyMedium),
                        const SizedBox(height: 6),
                        Text(d.options[d.answer], style: context.type.bodyMedium!.copyWith(color: c.good, fontWeight: FontWeight.w700)),
                      ]),
                    ),
                    IconButton(icon: Icon(Icons.close, color: c.soft), tooltip: 'Remove', onPressed: () => setState(() => _drafts.removeAt(i))),
                  ]),
                ),
              ),
            ),
          ),
      ]),
      bottomNavigationBar: BottomAction(children: [
        FilledButton(onPressed: _drafts.isEmpty ? null : () => _save(start: true), child: const Text('Save and start quiz')),
        TextButton(onPressed: _drafts.isEmpty ? null : () => _save(start: false), child: const Text('Save for later')),
      ]),
    );
  }
}
