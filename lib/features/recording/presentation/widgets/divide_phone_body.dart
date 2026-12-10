import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_link.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/screen_foot.dart';
import '../../domain/entities/local_recording_entity.dart';
import '../excluded_range.dart';
import 'cut_header.dart';
import 'cut_wave_card.dart';

class DividePhoneBody extends StatelessWidget {
  const DividePhoneBody({
    super.key,
    required this.recording,
    required this.total,
    required this.position,
    required this.playing,
    required this.bars,
    required this.onLeave,
    required this.onToggle,
    required this.onSeek,
    required this.start,
    required this.end,
    required this.parts,
    required this.divisions,
    required this.onDivideHere,
    required this.onUndoLast,
    this.onContinue,
    this.takenOut = const [],
  });

  final LocalRecordingEntity recording;
  final Duration total;
  final Duration position;
  final bool playing;
  final List<double> bars;
  final VoidCallback onLeave;
  final VoidCallback onToggle;
  final ValueChanged<double> onSeek;
  final double start;
  final double end;
  final List<WavePart> parts;
  final int divisions;
  final VoidCallback? onDivideHere;
  final VoidCallback onUndoLast;
  final VoidCallback? onContinue;
  final List<ExcludedRange> takenOut;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final muted = Theme.of(
      context,
    ).textTheme.bodyMedium!.copyWith(fontSize: 15, color: colors.secondary);

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 18),
            child: Column(
              spacing: 18,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CutHeader(
                  title: l10n.trim_divideTitle,
                  recording: recording,
                  total: total,
                  position: position,
                  playing: playing,
                  onLeave: onLeave,
                  onToggle: onToggle,
                ),
                Column(
                  spacing: 12,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CutWaveCard(
                      bars: bars,
                      playheadFraction: total.inMilliseconds > 0
                          ? (position.inMilliseconds / total.inMilliseconds)
                                .clamp(0.0, 1.0)
                          : 0,
                      onSeek: onSeek,
                      total: total,
                      start: start,
                      end: end,
                      takenOut: takenOut,
                      parts: parts,
                    ),
                    AppButton(
                      label: l10n.trim_divideHere(formatClock(position)),
                      sign: Sign.scissors,
                      tone: HandCutButtonTone.quiet,
                      onPressed: onDivideHere,
                    ),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 44),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 4,
                          alignment: WrapAlignment.spaceBetween,
                          runAlignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              divisions == 0
                                  ? l10n.trim_noDivision
                                  : l10n.trim_divisionCount(
                                      divisions,
                                      parts.length,
                                    ),
                              style: muted,
                            ),
                            if (divisions > 0)
                              AppLink(
                                label: l10n.trim_undoLastDivision,
                                sign: Sign.undo,
                                onPressed: onUndoLast,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        ScreenFoot(
          children: [
            AppButton(label: l10n.common_continue, onPressed: onContinue),
          ],
        ),
      ],
    );
  }
}
