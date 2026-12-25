import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lottie/lottie.dart';

import '../logic/progress.dart';
import '../platform.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'launch.dart';

class ResultsScreen extends ConsumerWidget {
  final QuizResult result;
  const ResultsScreen(this.result, {super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(storeProvider);
    final c = context.rx;
    final run = result.run;
    final total = run.picks.length, right = run.right;
    final share = right / total;
    final bySubject = <String, (int, int)>{};
    final missed = <int>[];
    for (var i = 0; i < total; i++) {
      // A question of the user's own may have been deleted since.
      final q = s.questions[run.ids[i]];
      if (q == null) continue;
      final (r, n) = bySubject[q.subject] ?? (0, 0);
      bySubject[q.subject] = (r + (run.picks[i].correct ? 1 : 0), n + 1);
      if (!run.picks[i].correct) missed.add(q.id);
    }
    final headline = share == 1 ? 'All of them.' : share >= 0.8 ? 'Strong work.' : share >= 0.5 ? 'Good practice.' : 'Now you know what to revise.';
    return Scaffold(
      appBar: AppBar(automaticallyImplyLeading: false, title: Text(run.title), actions: [
        IconButton(icon: const Icon(Icons.share_outlined), tooltip: 'Share result', onPressed: () => showDialog<void>(context: context, builder: (_) => _ShareDialog(result, s.streak))),
        const SizedBox(width: 8),
      ]),
      body: PageBody(children: [
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SizedBox(height: 14),
              // Shrinks before it would break over two lines.
              FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Highlighted('$right of $total', style: context.type.displayLarge!.copyWith(fontSize: 52))),
              const SizedBox(height: 14),
              Text(headline, style: context.type.titleLarge),
            ]),
          ),
          if (share >= 0.8) ExcludeSemantics(child: SizedBox(width: 120, height: 120, child: Lottie.asset('assets/animations/celeb.json', repeat: false, animate: !MediaQuery.disableAnimationsOf(context)))),
        ]),
        const SizedBox(height: 22),
        _Gain(Icons.add_circle_outline, '+${result.xp} XP', 'Level ${s.level}, ${levelName(s.level).toLowerCase()}'),
        if (result.newLevel != null) _Gain(Icons.trending_up, 'Level ${result.newLevel}!', 'You are now: ${levelName(result.newLevel!).toLowerCase()}'),
        if (result.dayJustDone) _Gain(Icons.check_circle_outline, 'Today counts', '${plural(result.streak, 'day')} in a row'),
        for (final b in result.newBadges) _Gain(Icons.military_tech_outlined, 'New badge: ${b.name}', b.how),
        if (bySubject.length > 1) ...[
          const SectionTitle('By subject'),
          for (final MapEntry(key: name, value: (r, n)) in bySubject.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(children: [
                Row(children: [
                  Expanded(child: Text(name, style: context.type.bodyMedium!.copyWith(fontWeight: FontWeight.w500))),
                  Text('$r/$n', style: mono.copyWith(fontSize: 17, color: c.ink)),
                ]),
                const SizedBox(height: 6),
                Bar(r / n, height: 8),
              ]),
            ),
        ],
        const SectionTitle('Your answers'),
        for (var i = 0; i < total; i++)
          if (s.questions[run.ids[i]] != null) _AnswerTile(s, run, i),
      ]),
      bottomNavigationBar: BottomAction(children: [
        if (missed.isNotEmpty) ...[
          FilledButton(
            onPressed: () {
              launchQuiz(context, ref, QuizMode.mistakes, [for (final id in missed) s.questions[id]!]..shuffle());
            },
            child: Text('Try the ${plural(missed.length, 'mistake')} again'),
          ),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Done')),
        ] else
          FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Done')),
      ]),
    );
  }
}

class _Gain extends StatelessWidget {
  final IconData icon;
  final String title, detail;
  const _Gain(this.icon, this.title, this.detail);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(children: [
          Icon(icon, color: context.rx.soft),
          const SizedBox(width: 12),
          Expanded(
            child: Text.rich(TextSpan(children: [
              TextSpan(text: title, style: context.type.titleMedium),
              TextSpan(text: '   $detail', style: context.type.bodySmall!.copyWith(fontSize: 14.5)),
            ])),
          ),
        ]),
      );
}

class _AnswerTile extends StatelessWidget {
  final Store s;
  final QuizRun run;
  final int i;
  const _AnswerTile(this.s, this.run, this.i);

  @override
  Widget build(BuildContext context) {
    final c = context.rx;
    final q = s.questions[run.ids[i]]!;
    final p = run.picks[i];
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.fromLTRB(36, 0, 8, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        iconColor: c.soft,
        collapsedIconColor: c.soft,
        leading: Icon(p.correct ? Icons.check : Icons.close, color: p.correct ? c.good : c.bad, semanticLabel: p.correct ? 'Right' : 'Wrong'),
        title: Text(shortPrompt(q.prompt), maxLines: 2, overflow: TextOverflow.ellipsis, style: context.type.bodyMedium!.copyWith(fontWeight: FontWeight.w500)),
        children: [
          Text(q.prompt, style: context.type.bodyMedium),
          const SizedBox(height: 10),
          if (!p.correct) Text(p.chosen == null ? 'You ran out of time.' : 'You said: ${q.options[p.chosen!]}', style: context.type.bodyMedium!.copyWith(color: c.bad)),
          Text('Answer: ${q.options[q.answer]}', style: context.type.bodyMedium!.copyWith(color: c.good, fontWeight: FontWeight.w700)),
          if (q.why.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text(q.why, style: context.type.bodyMedium)),
          TextButton.icon(
            onPressed: () => s.setBookmark(q.id, !q.bookmarked),
            icon: Icon(q.bookmarked ? Icons.bookmark : Icons.bookmark_border, size: 20),
            label: Text(q.bookmarked ? 'Bookmarked' : 'Bookmark'),
          ),
        ],
      ),
    );
  }
}

/// Shows the picture that will be shared, then shares exactly that.
class _ShareDialog extends StatefulWidget {
  final QuizResult result;
  final int streak;
  const _ShareDialog(this.result, this.streak);
  @override
  State<_ShareDialog> createState() => _ShareDialogState();
}

class _ShareDialogState extends State<_ShareDialog> {
  final _key = GlobalKey();

  Future<void> _share() async {
    final run = widget.result.run;
    try {
      final box = _key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await box.toImage(pixelRatio: 4);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      await Phone.shareImage(png!.buffer.asUint8List(), 'I got ${run.right} of ${run.picks.length} right on ReviseX.');
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        say(context, phoneError(e));
      }
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        contentPadding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
        content: SingleChildScrollView(child: RepaintBoundary(key: _key, child: ShareCard(widget.result, widget.streak))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: _share, child: const Text('Share')),
        ],
      );
}

/// Always in the same colours, whatever theme the phone uses.
class ShareCard extends StatelessWidget {
  final QuizResult result;
  final int streak;
  const ShareCard(this.result, this.streak, {super.key});

  @override
  Widget build(BuildContext context) {
    const c = Rx.dark;
    final run = result.run;
    return MediaQuery.withNoTextScaling(
      child: Container(
        width: 270,
        color: c.violet,
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text(run.title, style: context.type.titleMedium!.copyWith(color: c.onViolet)),
          const SizedBox(height: 14),
          CustomPaint(
            painter: StrokePainter(c.marker, 1),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              child: Text('${run.right} of ${run.picks.length}', style: context.type.displayLarge!.copyWith(color: c.onMarker, fontSize: 50)),
            ),
          ),
          const SizedBox(height: 18),
          Wrap(spacing: 5, runSpacing: 5, children: [
            for (final p in run.picks.take(50))
              Container(
                width: 15,
                height: 15,
                decoration: BoxDecoration(color: p.correct ? c.marker : null, border: Border.all(color: p.correct ? c.marker : c.onViolet, width: 1.5), borderRadius: BorderRadius.circular(4)),
              ),
          ]),
          const SizedBox(height: 22),
          Row(children: [
            Expanded(child: Text(streak > 0 ? '${plural(streak, 'day')} in a row' : '', style: context.type.bodyMedium!.copyWith(color: c.onViolet, fontWeight: FontWeight.w500))),
            Text('ReviseX', style: context.type.titleMedium!.copyWith(color: c.onViolet, fontWeight: FontWeight.w900)),
          ]),
        ]),
      ),
    );
  }
}
