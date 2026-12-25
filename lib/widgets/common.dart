import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';

/// Text with a highlighter stroke behind it, drawn from left to right.
class Highlighted extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final bool animate;
  const Highlighted(this.text, {super.key, this.style, this.animate = true});

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context) || !animate;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: still ? 1 : 0, end: 1),
      duration: const Duration(milliseconds: 550),
      curve: Curves.easeOutCubic,
      builder: (_, t, child) => CustomPaint(painter: StrokePainter(context.rx.marker, t), child: child),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
        child: Text(text, style: (style ?? context.type.displayLarge!).copyWith(color: context.rx.onMarker)),
      ),
    );
  }
}

/// A slightly uneven marker stroke filling [t] of the width.
class StrokePainter extends CustomPainter {
  final Color color;
  final double t;
  const StrokePainter(this.color, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0) return;
    final w = size.width * t, h = size.height;
    final path = Path()
      ..moveTo(3, h * 0.10)
      ..quadraticBezierTo(w * 0.5, h * 0.02, w - 1, h * 0.07)
      ..lineTo(w + 2, h * 0.55)
      ..lineTo(w - 3, h * 0.95)
      ..quadraticBezierTo(w * 0.45, h * 0.99, 0, h * 0.94)
      ..lineTo(-2, h * 0.5)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(StrokePainter oldDelegate) => oldDelegate.t != t || oldDelegate.color != color;
}

class Bar extends StatelessWidget {
  final double value;
  final Color? color;
  final Color? track;
  final double height;
  const Bar(this.value, {super.key, this.color, this.track, this.height = 10});

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(height / 2),
        child: Container(
          height: height,
          color: track ?? context.rx.raised,
          alignment: Alignment.centerLeft,
          child: AnimatedFractionallySizedBox(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            widthFactor: value.clamp(0, 1),
            heightFactor: 1,
            child: DecoratedBox(decoration: BoxDecoration(color: color ?? context.rx.violet, borderRadius: BorderRadius.circular(height / 2))),
          ),
        ),
      );
}

/// A row that opens something: icon, title, a line of detail, and a count.
class ActionRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String detail;
  final String? count;
  final bool strong;

  /// Finished rather than unavailable, so it is not faded.
  final bool done;
  final VoidCallback? onTap;
  const ActionRow({super.key, required this.icon, required this.title, required this.detail, this.count, this.strong = false, this.done = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.rx;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: c.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: strong ? c.violet : c.line, width: strong ? 2 : 1)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Opacity(
            opacity: onTap == null && !done ? 0.62 : 1,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
              child: Row(children: [
                Icon(icon, size: 26, color: c.soft),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(title, style: context.type.titleMedium),
                    const SizedBox(height: 2),
                    Text(detail, style: context.type.bodySmall),
                  ]),
                ),
                if (count != null) ...[
                  const SizedBox(width: 10),
                  Text(count!, style: mono.copyWith(fontSize: 22, color: c.ink)),
                ] else if (onTap != null)
                  Icon(Icons.chevron_right, color: c.soft),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  final Widget? trailing;
  const SectionTitle(this.text, {super.key, this.trailing});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 26, bottom: 12),
        child: Row(children: [
          Expanded(child: Semantics(header: true, child: Text(text, style: context.type.titleLarge))),
          if (trailing != null) trailing!,
        ]),
      );
}

/// Choices of which exactly one is picked.
class Choice<T> extends StatelessWidget {
  final Map<T, String> options;
  final T value;
  final ValueChanged<T> onChanged;
  const Choice({super.key, required this.options, required this.value, required this.onChanged});
  @override
  Widget build(BuildContext context) => Wrap(spacing: 8, runSpacing: 4, children: [
        for (final MapEntry(key: v, value: label) in options.entries) ChoiceChip(label: Text(label), selected: v == value, onSelected: (_) => onChanged(v)),
      ]);
}

/// Page content with comfortable margins, also on tablets.
class PageBody extends StatelessWidget {
  final List<Widget> children;
  final EdgeInsets padding;
  const PageBody({super.key, required this.children, this.padding = const EdgeInsets.fromLTRB(20, 8, 20, 32)});
  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(padding: padding, children: children),
        ),
      );
}

/// A main button pinned under the page.
class BottomAction extends StatelessWidget {
  final List<Widget> children;
  const BottomAction({super.key, required this.children});
  @override
  Widget build(BuildContext context) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 580), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: children)),
          ),
        ),
      );
}

/// A question on a line or two. Questions made from notes all start with the
/// same instruction, which says nothing in a list.
String shortPrompt(String prompt) => prompt.split('\n\n').last.replaceAll('\n', ' ');

String plural(int n, String one, [String? many]) => '$n ${n == 1 ? one : many ?? '${one}s'}';

void say(BuildContext context, String text) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(text)));

Future<bool> confirm(BuildContext context, {required String title, required String body, required String yes, String no = 'Cancel'}) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(title: Text(title), content: Text(body), actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(no)),
        TextButton(onPressed: () => Navigator.pop(c, true), child: Text(yes)),
      ]),
    ) ??
    false;

/// The reason a phone request failed, in words for the user.
String phoneError(Object e) => e is PlatformException && (e.message ?? '').isNotEmpty ? e.message! : 'That did not work on this phone.';

Future<T?> open<T>(BuildContext context, Widget page) => Navigator.push<T>(context, MaterialPageRoute(builder: (_) => page));
