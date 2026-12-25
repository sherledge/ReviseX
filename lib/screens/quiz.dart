import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import '../logic/progress.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'results.dart';

class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({super.key});
  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> with WidgetsBindingObserver {
  late final Store _store = ref.read(storeProvider);
  late final QuizRun _run = _store.run!;
  late int _index = _run.picks.length;
  late final Timer _ticker;
  final _watch = Stopwatch();
  bool _busy = false;
  int _gained = 0;

  /// The current question was answered and its feedback is showing.
  bool get _answered => _run.picks.length > _index;
  double get _timeLeft => _run.seconds == 0 ? 1 : 1 - _watch.elapsedMilliseconds / (_run.seconds * 1000);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ticker = Timer.periodic(const Duration(milliseconds: 200), (_) => _tick());
    if (_run.finished) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _finish());
    } else {
      _watch.start();
    }
  }

  @override
  void dispose() {
    _ticker.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // A phone call should not cost a question.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (!_answered && ModalRoute.of(context)!.isCurrent) _watch.start();
    } else {
      _watch.stop();
    }
  }

  void _tick() {
    if (_run.seconds == 0 || _answered || _busy || !_watch.isRunning) return;
    if (_timeLeft <= 0) {
      _answer(null);
    } else {
      setState(() {});
    }
  }

  Future<void> _answer(int? chosen) async {
    if (_busy || _answered || _index >= _run.ids.length) return;
    _busy = true;
    _watch.stop();
    final before = _run.xp;
    await _store.answer(chosen, _watch.elapsedMilliseconds);
    if (!mounted) return;
    _busy = false;
    _gained = _run.xp - before;
    if (_store.vibrate && !_run.exam) {
      _run.picks.last.correct ? HapticFeedback.lightImpact() : HapticFeedback.heavyImpact();
    }
    if (_run.exam) {
      _next();
    } else {
      setState(() {});
    }
  }

  void _next() {
    if (_run.finished) {
      _finish();
      return;
    }
    setState(() => _index++);
    _watch
      ..reset()
      ..start();
  }

  Future<void> _finish() async {
    if (_busy) return;
    _busy = true;
    _watch.stop();
    final result = await _store.finish();
    if (mounted) await Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ResultsScreen(result)));
  }

  /// Shows something over the quiz with the clock stopped.
  Future<T> _paused<T>(Future<T> Function() show) async {
    _watch.stop();
    final r = await show();
    if (mounted && !_answered && !_run.finished) _watch.start();
    return r;
  }

  Future<void> _stop() async {
    final choice = await _paused(() => showModalBottomSheet<String>(
          context: context,
          isScrollControlled: true,
          builder: (c) => BottomAction(children: [
            Text('Stop here?', style: c.type.titleLarge),
            const SizedBox(height: 6),
            Text('Your place is saved. You can go on from the Today page.', style: c.type.bodyMedium),
            const SizedBox(height: 18),
            FilledButton(onPressed: () => Navigator.pop(c), child: const Text('Keep going')),
            const SizedBox(height: 10),
            OutlinedButton(onPressed: () => Navigator.pop(c, 'later'), child: const Text('Save and leave')),
            if (_run.picks.isNotEmpty) TextButton(onPressed: () => Navigator.pop(c, 'end'), child: const Text('End now and see my result')),
          ]),
        ));
    if (!mounted) return;
    if (choice == 'later') Navigator.pop(context);
    if (choice == 'end') await _finish();
  }

  Future<void> _hide(Question q) async {
    final yes = await _paused(() => confirm(context,
        title: 'Stop asking this question?', body: 'It will not appear in new quizzes. You can bring it back in the Library, under its subject.', yes: "Don't ask again"));
    if (!yes || !mounted) return;
    await _store.setHidden(q.id, true);
    if (mounted) say(context, 'You will not be asked this again.');
  }

  @override
  Widget build(BuildContext context) {
    if (_index >= _run.ids.length) return const Scaffold();
    ref.watch(storeProvider);
    final c = context.rx;
    final q = _store.questions[_run.ids[_index]]!;
    final order = _run.orders[_index];
    final pick = _answered ? _run.picks[_index] : null;
    final show = pick != null && !_run.exam;
    final secondsLeft = (_timeLeft.clamp(0, 1) * _run.seconds).ceil();
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (popped, _) {
        if (!popped && !_busy) _stop();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(icon: const Icon(Icons.close), tooltip: 'Stop', onPressed: _stop),
          titleSpacing: 0,
          title: Text('${_index + 1}/${_run.ids.length}', style: mono.copyWith(fontSize: 19, color: c.ink), semanticsLabel: 'Question ${_index + 1} of ${_run.ids.length}'),
          actions: [
            if (_run.seconds > 0)
              Text(show ? '' : '$secondsLeft s', style: mono.copyWith(fontSize: 19, color: secondsLeft <= 5 ? c.bad : c.ink), semanticsLabel: '$secondsLeft seconds left'),
            const SizedBox(width: 4),
            IconButton(
              tooltip: q.bookmarked ? 'Remove bookmark' : 'Bookmark',
              icon: Icon(q.bookmarked ? Icons.bookmark : Icons.bookmark_border),
              onPressed: () => _store.setBookmark(q.id, !q.bookmarked),
            ),
            PopupMenuButton<int>(
              tooltip: 'More',
              color: c.raised,
              onSelected: (_) => _hide(q),
              itemBuilder: (_) => [PopupMenuItem(value: 0, child: Text("Don't ask this again", style: context.type.bodyLarge))],
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(8),
            child: Bar((_index + (_answered ? 1 : 0)) / _run.ids.length, height: 5),
          ),
        ),
        body: PageBody(key: ValueKey(_index), padding: const EdgeInsets.fromLTRB(20, 22, 20, 24), children: [
          Text(q.subject, style: context.type.bodySmall),
          const SizedBox(height: 8),
          Text(q.prompt, style: context.type.titleLarge),
          const SizedBox(height: 22),
          for (final i in order)
            _Option(
              key: ValueKey(i),
              text: q.options[i],
              state: !show
                  ? _OptionState.open
                  : i == q.answer
                      ? _OptionState.right
                      : i == pick.chosen
                          ? _OptionState.wrong
                          : _OptionState.other,
              onTap: _answered ? null : () => _answer(i),
            ),
        ]),
        bottomNavigationBar: show ? _Feedback(question: q, pick: pick, gained: _gained, last: _run.finished, onNext: _next) : null,
      ),
    );
  }
}

enum _OptionState { open, right, wrong, other }

class _Option extends StatelessWidget {
  final String text;
  final _OptionState state;
  final VoidCallback? onTap;
  const _Option({super.key, required this.text, required this.state, this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.rx;
    final right = state == _OptionState.right, wrong = state == _OptionState.wrong;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        button: true,
        label: right ? 'Right answer' : wrong ? 'Your answer, wrong' : null,
        child: Material(
          color: c.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: right ? c.good : wrong ? c.bad : c.line, width: 1.5)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            // The right answer is marked like a line in a textbook.
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: right || wrong ? 1 : 0),
              duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 380),
              curve: Curves.easeOutCubic,
              builder: (_, t, child) => CustomPaint(painter: _Fill(right ? c.goodFill : c.badFill, t), child: child),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(children: [
                    Expanded(child: Text(text, style: context.type.bodyLarge!.copyWith(color: state == _OptionState.other ? c.soft : c.ink, height: 1.35))),
                    if (right || wrong) Padding(padding: const EdgeInsets.only(left: 10), child: Icon(right ? Icons.check : Icons.close, color: right ? c.good : c.bad)),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Fill extends CustomPainter {
  final Color color;
  final double t;
  const _Fill(this.color, this.t);
  @override
  void paint(Canvas canvas, Size size) => canvas.drawRect(Rect.fromLTWH(0, 0, size.width * t, size.height), Paint()..color = color);
  @override
  bool shouldRepaint(_Fill oldDelegate) => oldDelegate.t != t || oldDelegate.color != color;
}

class _Feedback extends StatelessWidget {
  final Question question;
  final Pick pick;
  final int gained;
  final bool last;
  final VoidCallback onNext;
  const _Feedback({required this.question, required this.pick, required this.gained, required this.last, required this.onNext});

  @override
  Widget build(BuildContext context) {
    final c = context.rx;
    final head = pick.correct ? 'Right' : pick.chosen == null ? 'Time ran out' : 'Not quite';
    return Material(
      color: c.surface,
      shape: Border(top: BorderSide(color: c.line)),
      child: BottomAction(children: [
        Semantics(
          liveRegion: true,
          child: Row(children: [
            Expanded(child: Text(head, style: context.type.titleLarge!.copyWith(color: pick.correct ? c.good : c.bad))),
            if (gained > xpTried) Text('+$gained XP', style: mono.copyWith(fontSize: 18, color: c.ink)),
          ]),
        ),
        ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.3),
          child: SingleChildScrollView(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (question.why.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4), child: Text(question.why, style: context.type.bodyMedium)),
              if (!pick.correct) Padding(padding: const EdgeInsets.only(top: 6), child: Text('This one comes back tomorrow.', style: context.type.bodySmall)),
            ]),
          ),
        ),
        const SizedBox(height: 14),
        FilledButton(onPressed: onNext, child: Text(last ? 'See result' : 'Next')),
      ]),
    );
  }
}
