import 'dart:math' as math;

import 'excluded_range.dart';
import 'trim_edit_decision.dart';

const Duration kExcludeRangeReach = Duration(seconds: 5);

typedef ExcludeRangeDraft = ({double start, double end});

List<double> boundaryPointsOf(
  List<double> splitPoints,
  List<ExcludedRange> ranges,
) => [
  ...splitPoints,
  for (final r in ranges) ...[r.startFraction, r.endFraction],
];

double snapToBoundary(
  double fraction,
  List<double> boundaryPoints,
  double minGap,
) {
  var snapped = fraction;
  var nearest = minGap;
  for (final boundary in [0.0, 1.0, ...boundaryPoints]) {
    final distance = (boundary - fraction).abs();
    if (distance < nearest - 1e-9) {
      snapped = boundary;
      nearest = distance;
    }
  }
  return snapped;
}

ExcludeRangeDraft initialExcludeDraft({
  required Duration playhead,
  required Duration total,
  required List<double> boundaryPoints,
  required double from,
  required double to,
  double apart = 0,
}) {
  final totalMs = total.inMilliseconds;
  final reach = math.max(
    kExcludeRangeReach.inMilliseconds / totalMs,
    apart / 2,
  );
  final at = (playhead.inMilliseconds / totalMs).clamp(from, to);
  double edge(double f) => snapToBoundary(f.clamp(from, to), [
    from,
    to,
    ...boundaryPoints,
  ], minSplitGapFraction(total));
  final start = edge(at - reach);
  final end = edge(at + reach);
  if (end - start >= apart) return (start: start, end: end);
  final wideEnd = edge(math.min(to, start + apart));
  return (start: edge(math.max(from, wideEnd - apart)), end: wideEnd);
}
