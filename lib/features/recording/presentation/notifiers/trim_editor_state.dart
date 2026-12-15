import 'dart:math' as math;

import 'package:flutter/foundation.dart' show immutable;

import '../../domain/entities/local_recording_entity.dart';
import '../exclude_range_draft.dart';
import '../excluded_range.dart';
import '../trim_edit_decision.dart';

/// Editing + load state for the trim editor, extracted from the screen so the
/// orchestration can live in [TrimEditorNotifier]. The pure derivations the
/// screen used to compute inline (boundaries, segment timing, effective
/// taxonomy, the save [decision]) are getters here so the widget and the
/// notifier read them identically.
///
/// No value `==`/`hashCode`: there is no `.distinct()` consumer, and identity
/// equality reproduces the screen's original `setState` (which rebuilt on every
/// mutation), so the rebuild cadence is unchanged.
const Duration kShortestPart = Duration(seconds: 1);

typedef DivisionPart = ({
  int index,
  double start,
  double end,
  List<KeptPart> kept,
  bool out,
});

enum TrimUnavailable { secondaryEqualsPrimary, noAudio }

@immutable
class TrimEditorState {
  const TrimEditorState({
    this.recording,
    this.isLoading = true,
    this.isSaving = false,
    this.unavailable,
    this.loadError,
    this.totalDuration = Duration.zero,
    this.bars = const [],
    this.splitPoints = const [],
    this.excludedSegments = const {},
    this.excludedRanges = const [],
    this.startFraction = 0.0,
    this.endFraction = 1.0,
    this.gainDb = 0.0,
    this.segGenreBySig = const {},
    this.segSubcatBySig = const {},
    this.segRegisterBySig = const {},
  });

  final LocalRecordingEntity? recording;
  final bool isLoading;
  final bool isSaving;

  final TrimUnavailable? unavailable;

  /// A server-fetch failure; the widget localizes it via `friendlyErrorFor`.
  final Object? loadError;

  final Duration totalDuration;
  final List<double> bars;
  final List<double> splitPoints;
  final Set<int> excludedSegments;
  final List<ExcludedRange> excludedRanges;
  final double startFraction;
  final double endFraction;
  final double gainDb;
  final Map<String, String?> segGenreBySig;
  final Map<String, String?> segSubcatBySig;
  final Map<String, String?> segRegisterBySig;

  List<double> get sortedSplits => [...splitPoints]..sort();

  List<double> get boundaries => [0.0, ...sortedSplits, 1.0];

  List<double> get countedSplits => [
    for (final p in sortedSplits)
      if (p > startFraction && p < endFraction) p,
  ];

  int get segmentCount => boundaries.length - 1;

  List<KeptPart> get keptParts => decision.keptParts;

  int get keptCount => keptParts.length;

  int get totalPartCount => keptPartsOf(
    splitPoints: splitPoints,
    excludedSegments: const {},
    excludedRanges: excludedRanges,
  ).length;

  int get excludedStretchCount =>
      excludedSegments.length + mergedRanges(decision.removedRanges).length;

  Duration get keptDuration => keptParts.fold(
    Duration.zero,
    (sum, part) => sum + partEnd(part) - partStart(part),
  );

  List<ExcludedRange> get takenOut => mergedRanges(excludedRanges);

  Duration get keptShown => takenOut.fold(
    shownLength((start: startFraction, end: endFraction)),
    (kept, stretch) =>
        kept -
        shownLength((
          start: stretch.startFraction.clamp(startFraction, endFraction),
          end: stretch.endFraction.clamp(startFraction, endFraction),
        )),
  );

  Duration? staysFrom(Duration at) {
    for (final part in cutDecision.keptParts) {
      if (part.endFraction == 1 || at < partEnd(part)) {
        final start = partStart(part);
        return at < start ? start : at;
      }
    }
    return null;
  }

  Duration get lastKeptEnd => partEnd(cutDecision.keptParts.last);

  Duration shownLength(ExcludeRangeDraft draft) =>
      Duration(seconds: _atFraction(draft.end).inSeconds) -
      Duration(seconds: _atFraction(draft.start).inSeconds);

  ExcludeRangeDraft offeredStretch(Duration playhead) {
    final at = playhead.inMilliseconds / totalDuration.inMilliseconds;
    double distance(KeptPart p) => at < p.startFraction
        ? p.startFraction - at
        : math.max(0.0, at - p.endFraction);
    final nearest = _keptStretches.reduce(
      (a, b) => distance(b) < distance(a) ? b : a,
    );
    return initialExcludeDraft(
      playhead: playhead,
      total: totalDuration,
      boundaryPoints: boundaryPointsOf(splitPoints, excludedRanges),
      from: nearest.startFraction,
      to: nearest.endFraction,
    );
  }

  bool canDivideAt(Duration playhead) {
    final at = playhead.inMilliseconds / totalDuration.inMilliseconds;
    final gap = minSplitGapFraction(totalDuration) - 1e-9;
    return at >= startFraction + gap &&
        at <= endFraction - gap &&
        excludedRanges.every(
          (r) => at <= r.startFraction || at >= r.endFraction,
        ) &&
        boundaryPointsOf(
          splitPoints,
          excludedRanges,
        ).every((point) => (point - at).abs() >= gap);
  }

  List<KeptPart> get _keptStretches => keptParts.fold([], (joined, part) {
    if (joined.isNotEmpty && joined.last.endFraction == part.startFraction) {
      final last = joined.removeLast();
      part = KeptPart(
        segmentIndex: last.segmentIndex,
        startFraction: last.startFraction,
        endFraction: part.endFraction,
      );
    }
    return joined..add(part);
  });

  List<int> get keptSegmentIndices => [
    for (var i = 0; i < segmentCount; i++)
      if (!excludedSegments.contains(i)) i,
  ];

  Duration segmentStart(int i) => Duration(
    milliseconds: (boundaries[i] * totalDuration.inMilliseconds).round(),
  );

  Duration segmentEnd(int i) => Duration(
    milliseconds: (boundaries[i + 1] * totalDuration.inMilliseconds).round(),
  );

  Duration partStart(KeptPart part) => _atFraction(part.startFraction);

  Duration partEnd(KeptPart part) => _atFraction(part.endFraction);

  Duration _atFraction(double fraction) =>
      Duration(milliseconds: (fraction * totalDuration.inMilliseconds).round());

  Duration segmentDuration(int i) => segmentEnd(i) - segmentStart(i);

  String sigAt(double midpointFraction) => _sig(midpointFraction);

  String sigForSegment(int i) =>
      _sig((boundaries[i] + boundaries[i + 1]) / 2.0);

  String effectiveGenre(int i) {
    final sig = sigForSegment(i);
    final v = segGenreBySig.containsKey(sig)
        ? segGenreBySig[sig]
        : recording?.genreId;
    return v ?? recording?.genreId ?? '';
  }

  String? effectiveSubcategory(int i) {
    final sig = sigForSegment(i);
    return segSubcatBySig.containsKey(sig)
        ? segSubcatBySig[sig]
        : recording?.subcategoryId;
  }

  String? effectiveRegister(int i) {
    final sig = sigForSegment(i);
    return segRegisterBySig.containsKey(sig)
        ? segRegisterBySig[sig]
        : recording?.registerId;
  }

  bool hasOwnClassification(int i) {
    final sig = sigForSegment(i);
    return segGenreBySig.containsKey(sig) ||
        segSubcatBySig.containsKey(sig) ||
        segRegisterBySig.containsKey(sig);
  }

  List<DivisionPart> get divisionParts {
    final kept = keptPartsOf(
      splitPoints: splitPoints,
      excludedSegments: const {},
      excludedRanges: decision.removedRanges,
    );
    return [
      for (var i = 0; i < segmentCount; i++)
        if (boundaries[i] < endFraction && boundaries[i + 1] > startFraction)
          (
            index: i,
            start: math.max(boundaries[i], startFraction),
            end: math.min(boundaries[i + 1], endFraction),
            kept: [
              for (final p in kept)
                if (p.segmentIndex == i) p,
            ],
            out: excludedSegments.contains(i) || _becomesNoRecording(kept, i),
          ),
    ];
  }

  bool becomesNoRecording(DivisionPart part) =>
      _becomesNoRecording(part.kept, part.index);

  bool _becomesNoRecording(List<KeptPart> kept, int i) {
    final left = kept
        .where((p) => p.segmentIndex == i)
        .fold(Duration.zero, (sum, p) => sum + partEnd(p) - partStart(p));
    return left == Duration.zero ||
        (countedSplits.isNotEmpty && left < kShortestPart);
  }

  TrimEditDecision get cutDecision => TrimEditDecision(
    splitPoints: const [],
    excludedSegments: const {},
    excludedRanges: excludedRanges,
    startFraction: startFraction,
    endFraction: endFraction,
    gainDb: gainDb,
    totalDuration: totalDuration,
  );

  TrimEditDecision get decision => TrimEditDecision(
    splitPoints: splitPoints,
    excludedSegments: excludedSegments,
    excludedRanges: excludedRanges,
    startFraction: startFraction,
    endFraction: endFraction,
    gainDb: gainDb,
    totalDuration: totalDuration,
  );

  TrimEditorState copyWith({
    LocalRecordingEntity? recording,
    bool clearRecording = false,
    bool? isLoading,
    bool? isSaving,
    TrimUnavailable? unavailable,
    bool clearUnavailable = false,
    Object? loadError,
    bool clearLoadError = false,
    Duration? totalDuration,
    List<double>? bars,
    List<double>? splitPoints,
    Set<int>? excludedSegments,
    List<ExcludedRange>? excludedRanges,
    double? startFraction,
    double? endFraction,
    double? gainDb,
    Map<String, String?>? segGenreBySig,
    Map<String, String?>? segSubcatBySig,
    Map<String, String?>? segRegisterBySig,
  }) {
    return TrimEditorState(
      recording: clearRecording ? null : (recording ?? this.recording),
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      unavailable: clearUnavailable ? null : (unavailable ?? this.unavailable),
      loadError: clearLoadError ? null : (loadError ?? this.loadError),
      totalDuration: totalDuration ?? this.totalDuration,
      bars: bars ?? this.bars,
      splitPoints: splitPoints ?? this.splitPoints,
      excludedSegments: excludedSegments ?? this.excludedSegments,
      excludedRanges: excludedRanges ?? this.excludedRanges,
      startFraction: startFraction ?? this.startFraction,
      endFraction: endFraction ?? this.endFraction,
      gainDb: gainDb ?? this.gainDb,
      segGenreBySig: segGenreBySig ?? this.segGenreBySig,
      segSubcatBySig: segSubcatBySig ?? this.segSubcatBySig,
      segRegisterBySig: segRegisterBySig ?? this.segRegisterBySig,
    );
  }
}

/// Six decimals, not three: adjacent segments are only `kMinTrimSegment /
/// totalDuration` apart, so from ENG-66's 250 ms floor three decimals start
/// colliding past ~4 minutes of audio and two neighbours would share one
/// override key. Six keeps them distinct well past any plausible recording.
String _sig(double midpointFraction) => midpointFraction.toStringAsFixed(6);

/// Ceiling on how far a segment midpoint may travel and still keep its
/// overrides, for segmentations coarse enough that half a segment is wider.
const double _maxRemapDistance = 0.02;

Set<int> remapExcludedSegments(
  Set<int> previous,
  List<double> previousBoundaries,
  List<double> newBoundaries,
) {
  if (previousBoundaries.length == newBoundaries.length) return previous;
  bool allOut(double start, double end) => [
    for (var i = 0; i < previousBoundaries.length - 1; i++)
      if (previousBoundaries[i] < end && previousBoundaries[i + 1] > start) i,
  ].every(previous.contains);
  return {
    for (var j = 0; j < newBoundaries.length - 1; j++)
      if (allOut(newBoundaries[j], newBoundaries[j + 1])) j,
  };
}

/// Remaps per-segment taxonomy overrides from the old segmentation onto the new
/// one by nearest segment midpoint. Used when split points change so a small
/// edit keeps a segment's overrides. Dividing a part gives both pieces the
/// overrides of the part they were inside.
///
/// The match tolerance is capped at half the receiving segment's own width, not
/// only at [_maxRemapDistance]. That cap is what makes "small edit" mean
/// anything: a tolerance wider than half a segment can pull in a midpoint that
/// belongs to a different segment. The flat 0.02 used to satisfy this on its own
/// because no segment could be narrower than 3% of the file — once ENG-66 let
/// segments be 250 ms, 0.02 spanned a dozen of them on a long recording and a
/// re-split carried overrides far from where they were set.
Map<String, String?> remapTaxonomyBySig(
  Map<String, String?> previous,
  List<double> previousBoundaries,
  List<double> newBoundaries,
) {
  final result = <String, String?>{};
  final previousSegCount = previousBoundaries.length - 1;
  final newSegCount = newBoundaries.length - 1;
  final dividing = newSegCount > previousSegCount;
  final previousMids = <double>[
    for (var i = 0; i < previousSegCount; i++)
      (previousBoundaries[i] + previousBoundaries[i + 1]) / 2.0,
  ];

  for (var j = 0; j < newSegCount; j++) {
    final newMid = (newBoundaries[j] + newBoundaries[j + 1]) / 2.0;
    if (dividing) {
      for (var i = 0; i < previousSegCount; i++) {
        final oldSig = _sig(previousMids[i]);
        if (newMid > previousBoundaries[i] &&
            newMid < previousBoundaries[i + 1] &&
            previous.containsKey(oldSig)) {
          result[_sig(newMid)] = previous[oldSig];
        }
      }
      continue;
    }
    final halfWidth = (newBoundaries[j + 1] - newBoundaries[j]) / 2.0;
    final tolerance = halfWidth < _maxRemapDistance
        ? halfWidth
        : _maxRemapDistance;
    double bestDist = double.infinity;
    int? bestIdx;
    for (var i = 0; i < previousMids.length; i++) {
      final d = (newMid - previousMids[i]).abs();
      if (d < bestDist) {
        bestDist = d;
        bestIdx = i;
      }
    }
    if (bestIdx == null || bestDist > tolerance) continue;
    final oldSig = _sig(previousMids[bestIdx]);
    if (!previous.containsKey(oldSig)) continue;
    final newSig = _sig(newMid);
    result[newSig] = previous[oldSig];
  }
  return result;
}
