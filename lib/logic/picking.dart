import 'dart:math';

/// How well a subject is known, from recent answers.
class SubjectForm {
  final int correct, answered;
  const SubjectForm(this.correct, this.answered);

  double? get accuracy => answered == 0 ? null : correct / answered;

  /// 0 = always right, 1 = always wrong. Starts at one half and moves only as
  /// answers come in, so one lucky or unlucky answer does not decide much.
  double get weakness => 1 - (correct + 2) / (answered + 4);
}

/// Shares [count] questions between subjects in proportion to [weights],
/// never asking for more than a subject has. Every subject gets at least one
/// when there is room, so strong subjects are not forgotten.
Map<String, int> shareOut(Map<String, double> weights, Map<String, int> available, int count) {
  final names = weights.keys.where((s) => (available[s] ?? 0) > 0).toList();
  final result = {for (final s in names) s: 0};
  var left = min(count, names.fold(0, (sum, s) => sum + available[s]!));
  if (left >= names.length) {
    for (final s in names) {
      result[s] = 1;
    }
    left -= names.length;
  }
  final target = left + result.values.fold(0, (a, b) => a + b);
  final totalWeight = names.fold(0.0, (sum, s) => sum + max(weights[s]!, 0.05));
  for (; left > 0; left--) {
    // Give the next question to whoever is furthest below their fair share.
    String? best;
    var bestGap = double.negativeInfinity;
    for (final s in names) {
      if (result[s]! >= available[s]!) continue;
      final gap = target * max(weights[s]!, 0.05) / totalWeight - result[s]!;
      if (gap > bestGap) {
        bestGap = gap;
        best = s;
      }
    }
    result[best!] = result[best]! + 1;
  }
  return result;
}

/// The order to show options in. Options such as "All of the above" keep their
/// place, because they only make sense there.
List<int> optionOrder(List<String> options, Random random) {
  final pinned = RegExp(r'^(all|none|both|neither|any)\b', caseSensitive: false);
  final free = [for (var i = 0; i < options.length; i++) if (!pinned.hasMatch(options[i].trim())) i];
  final mixed = [...free]..shuffle(random);
  final order = List.generate(options.length, (i) => i);
  for (var i = 0; i < free.length; i++) {
    order[free[i]] = mixed[i];
  }
  return order;
}
