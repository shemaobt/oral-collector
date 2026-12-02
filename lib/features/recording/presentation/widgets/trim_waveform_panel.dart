import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/pressable.dart';
import '../exclude_range_draft.dart';
import '../excluded_range.dart';
import 'exclude_range_handles.dart';
import 'trim_waveform.dart';
import 'waveform_tools_row.dart';

class TrimWaveformPanel extends StatelessWidget {
  const TrimWaveformPanel({
    super.key,
    required this.waveformBars,
    required this.splitPoints,
    required this.totalDuration,
    required this.onSplitPointsChanged,
    required this.playingSegment,
    required this.excludedSegments,
    required this.hasSplits,
    required this.keptCount,
    required this.segmentCount,
    required this.totalDurationLabel,
    required this.totalDurationShortLabel,
    required this.onClearAll,
    this.excludedRanges = const [],
    this.excludeEditing,
    this.playheadPosition = Duration.zero,
    this.canSplitAtPosition = false,
    this.onSplitAtPosition,
    this.isWeb = false,
    this.onExcludeRange,
    this.playheadFraction,
    this.onPlayheadSeek,
    this.onSeekAndPlay,
  });

  final List<double> waveformBars;
  final List<double> splitPoints;

  /// Passed through to [TrimWaveform] so the minimum-segment floor can be
  /// expressed in time rather than as a fraction of the file (ENG-66). The
  /// `*Label` fields below are the same duration already formatted for display
  /// and cannot serve this purpose.
  final Duration totalDuration;
  final ValueChanged<List<double>> onSplitPointsChanged;
  final int? playingSegment;
  final Set<int> excludedSegments;
  final List<ExcludedRange> excludedRanges;
  final ExcludeRangeEditing? excludeEditing;
  final Duration playheadPosition;
  final bool canSplitAtPosition;
  final VoidCallback? onSplitAtPosition;
  final bool isWeb;
  final VoidCallback? onExcludeRange;
  final bool hasSplits;
  final int keptCount;
  final int segmentCount;
  final String totalDurationLabel;
  final String totalDurationShortLabel;
  final VoidCallback onClearAll;
  final double? playheadFraction;
  final ValueChanged<double>? onPlayheadSeek;
  final ValueChanged<double>? onSeekAndPlay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? colors.surfaceAlt.withValues(alpha: 0.5)
            : colors.surfaceAlt.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(RadiusScale.r16),
      ),
      padding: const EdgeInsets.fromLTRB(
        SpacingScale.s16,
        SpacingScale.s12,
        SpacingScale.s16,
        SpacingScale.s16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(LucideIcons.scissors, size: 14, color: colors.accent),
              const SizedBox(width: SpacingScale.s8),
              Expanded(
                child: Text(
                  hasSplits
                      ? 'Tap to jump. Long-press to add. Long-press marker to remove.'
                      : 'Tap to jump and listen. Long-press to add a split.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.foreground.withValues(alpha: 0.5),
                  ),
                ),
              ),
              if (hasSplits)
                Pressable(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    onClearAll();
                  },
                  child: Padding(
                    padding: const EdgeInsets.only(left: SpacingScale.s8),
                    child: Text(
                      AppLocalizations.of(context).filter_clearAll,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.accent,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: SpacingScale.s8),
          WaveformToolsRow(
            position: playheadPosition,
            canSplitAtPosition: canSplitAtPosition,
            onSplitAtPosition: onSplitAtPosition,
            isWeb: isWeb,
            onExcludeRange: onExcludeRange,
          ),
          const SizedBox(height: SpacingScale.s8),
          Stack(
            children: [
              Padding(
                padding: EdgeInsets.only(
                  bottom: excludeEditing == null ? 0 : kExcludeRangeDiscReach,
                ),
                child: TrimWaveform(
                  bars: waveformBars,
                  splitPoints: splitPoints,
                  totalDuration: totalDuration,
                  onSplitPointsChanged: onSplitPointsChanged,
                  playingSegment: playingSegment,
                  excludedSegments: excludedSegments,
                  excludedRanges: excludedRanges,
                  allowSplit: excludeEditing == null,
                  playheadFraction: playheadFraction,
                  onPlayheadSeek: onPlayheadSeek,
                  onSeekAndPlay: onSeekAndPlay,
                  stretch: excludeEditing == null
                      ? null
                      : (
                          start: excludeEditing!.draft.start,
                          end: excludeEditing!.draft.end,
                        ),
                ),
              ),
              if (excludeEditing != null)
                Positioned.fill(
                  child: ExcludeRangeHandles(
                    draft: excludeEditing!.draft,
                    totalDuration: totalDuration,
                    snapPoints: boundaryPointsOf(splitPoints, excludedRanges),
                    zoom: 1,
                    panFraction: 0,
                    onChanged: excludeEditing!.onChanged,
                  ),
                ),
            ],
          ),
          const SizedBox(height: SpacingScale.s8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '00:00.00',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.foreground.withValues(alpha: 0.4),
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: SpacingScale.s8,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: colors.accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(RadiusScale.r12),
                ),
                child: Text(
                  hasSplits
                      ? '$keptCount of $segmentCount kept'
                      : totalDurationShortLabel,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                totalDurationLabel,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.foreground.withValues(alpha: 0.4),
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
