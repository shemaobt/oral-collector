import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/widgets/app_tile.dart';
import '../excluded_range.dart';
import 'cut_wave_card.dart' show WaveTimes;
import 'trim_waveform.dart';

class TrimWaveformPanel extends StatelessWidget {
  const TrimWaveformPanel({
    super.key,
    required this.waveformBars,
    required this.splitPoints,
    required this.totalDuration,
    required this.keptDuration,
    required this.onSplitPointsChanged,
    required this.excludedSegments,
    this.excludedRanges = const [],
    this.playheadFraction,
    this.onPlayheadSeek,
    this.onSeekAndPlay,
  });

  final List<double> waveformBars;
  final List<double> splitPoints;
  final Duration totalDuration;
  final Duration keptDuration;
  final ValueChanged<List<double>> onSplitPointsChanged;
  final Set<int> excludedSegments;
  final List<ExcludedRange> excludedRanges;
  final double? playheadFraction;
  final ValueChanged<double>? onPlayheadSeek;
  final ValueChanged<double>? onSeekAndPlay;

  @override
  Widget build(BuildContext context) {
    final total = formatClock(totalDuration);
    return AppTile(
      padding: const EdgeInsets.fromLTRB(18, SpacingScale.s16, 18, 14),
      child: Column(
        spacing: 10,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TrimWaveform(
            bars: waveformBars,
            splitPoints: splitPoints,
            totalDuration: totalDuration,
            onSplitPointsChanged: onSplitPointsChanged,
            excludedSegments: excludedSegments,
            excludedRanges: excludedRanges,
            playheadFraction: playheadFraction,
            onPlayheadSeek: onPlayheadSeek,
            onSeekAndPlay: onSeekAndPlay,
          ),
          WaveTimes(
            start: formatClock(Duration.zero),
            middle: AppLocalizations.of(
              context,
            ).trim_keptOfTotal(formatClock(keptDuration), total),
            end: total,
            inset: 0,
          ),
        ],
      ),
    );
  }
}
