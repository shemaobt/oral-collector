import '../domain/audible_gain.dart';
import 'excluded_range.dart';

/// The shortest segment the trim editor lets you create or drag to (ENG-66).
/// Expressed in time rather than as a fraction of the file, so the floor stops
/// growing with the recording: the old 3% fraction meant ~1 s on a 33 s file and
/// ~5.4 s on a 3-minute one.
const Duration kMinTrimSegment = Duration(milliseconds: 250);

/// [kMinTrimSegment] as a fraction of [totalDuration], for the fraction-space
/// gesture maths. Split points are `double`s in `[0, 1]`, so every caller that
/// enforces the floor needs it in that space.
///
/// A recording shorter than twice the floor yields a gap of 0.5 or more, which
/// leaves no legal cut on either gesture path — refusing to split such a file is
/// the honest answer, and is why this is deliberately not capped. An unknown
/// duration refuses for the same reason: there is no time basis to convert from,
/// and guessing a fraction would silently pick a floor unrelated to 250 ms.
double minSplitGapFraction(Duration totalDuration) {
  final totalMs = totalDuration.inMilliseconds;
  if (totalMs <= 0) return 0.5;
  return kMinTrimSegment.inMilliseconds / totalMs;
}

enum TrimSaveMode { boostOnly, split, removeStretch, saveAsNew }

class TrimSegment {
  const TrimSegment({
    required this.startSeconds,
    required this.endSeconds,
    required this.gainDb,
  });

  final double startSeconds;
  final double endSeconds;
  final double gainDb;
}

class TrimEditDecision {
  const TrimEditDecision({
    required this.splitPoints,
    required this.excludedSegments,
    required this.gainDb,
    required this.totalDuration,
    this.excludedRanges = const [],
    this.startFraction = 0.0,
    this.endFraction = 1.0,
  });

  final List<double> splitPoints;
  final Set<int> excludedSegments;
  final List<ExcludedRange> excludedRanges;
  final double startFraction;
  final double endFraction;
  final double gainDb;
  final Duration totalDuration;

  static const int _minDurationMs = 200;

  bool get hasSplits => splitPoints.isNotEmpty;
  bool get hasGainChange => isAudibleGain(gainDb);
  bool get hasExclusion => excludedSegments.isNotEmpty || hasRanges;
  bool get hasRanges => removedRanges.isNotEmpty;
  bool get hasCuts => hasSplits || hasRanges;
  bool get hasEdits => hasCuts || hasGainChange;
  bool get isAudioLongEnough => totalDuration.inMilliseconds > _minDurationMs;

  int get segmentCount => splitPoints.length + 1;
  List<KeptPart> get keptParts => keptPartsOf(
    splitPoints: splitPoints,
    excludedSegments: excludedSegments,
    excludedRanges: removedRanges,
  );
  List<ExcludedRange> get removedRanges => [
    if (startFraction > 0)
      ExcludedRange(startFraction: 0, endFraction: startFraction),
    ...excludedRanges,
    if (endFraction < 1)
      ExcludedRange(startFraction: endFraction, endFraction: 1),
  ];
  int get keptCount => keptParts.length;

  TrimSaveMode get mode =>
      hasCuts ? TrimSaveMode.split : TrimSaveMode.boostOnly;

  TrimSaveMode localModeFor(TrimSaveMode requested) =>
      requested == TrimSaveMode.split && keptCount < 2
      ? TrimSaveMode.removeStretch
      : requested;

  bool offersJoinChoice({required bool isWeb}) =>
      !isWeb && hasExclusion && keptCount > 0;

  bool get canSave {
    if (!isAudioLongEnough) return false;
    if (!hasEdits) return false;
    if (hasCuts && keptCount == 0) return false;
    return true;
  }

  List<TrimSegment> get segments {
    final totalMs = totalDuration.inMilliseconds;
    return [
      for (final part in keptParts)
        TrimSegment(
          startSeconds: (part.startFraction * totalMs).round() / 1000.0,
          endSeconds: (part.endFraction * totalMs).round() / 1000.0,
          gainDb: gainDb,
        ),
    ];
  }
}
