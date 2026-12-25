import 'days.dart';

/// Smart revision: a question answered wrong comes back after 1, 3, 7 and 16
/// days. Getting it right at every step means it is learned. Getting it wrong
/// at any point starts it again from the first step.
const revisionGaps = [1, 3, 7, 16];

class RevisionState {
  final int step;
  final String? due;
  const RevisionState(this.step, this.due);
  bool get learned => due == null;
}

/// The new state after an answer, or null if the question needs no revision.
RevisionState? reviseAfter(RevisionState? now, {required bool correct, required DateTime today}) {
  if (!correct) return RevisionState(0, dayKey(addDays(today, revisionGaps[0])));
  if (now == null || now.learned) return now;
  // Right answers before the due day do not count: remembering something
  // from an hour ago says little about remembering it next week.
  if (now.due!.compareTo(dayKey(today)) > 0) return now;
  final next = now.step + 1;
  if (next >= revisionGaps.length) return RevisionState(next, null);
  return RevisionState(next, dayKey(addDays(today, revisionGaps[next])));
}
