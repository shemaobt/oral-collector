import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/round_button.dart';
import '../../domain/entities/local_recording_entity.dart';

class CutTop extends StatelessWidget {
  const CutTop({
    super.key,
    required this.title,
    required this.recording,
    required this.onLeave,
    this.details,
  });

  final String title;
  final LocalRecordingEntity? recording;
  final VoidCallback? onLeave;
  final String? details;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = AppColors.of(context);
    final recording = this.recording;
    final details = this.details;
    final name = recording?.title?.trim() ?? '';

    return Column(
      spacing: 14,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: RoundButton.sign(
            sign: Sign.plus,
            turns: 0.125,
            semanticLabel: l10n.common_close,
            onPressed: onLeave,
            size: RoundButtonSize.small,
            tone: RoundButtonTone.resting,
          ),
        ),
        Text(
          title,
          style: text.displayMedium!.copyWith(color: colors.foreground),
        ),
        if (recording != null)
          Column(
            spacing: 4,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name.isEmpty
                    ? formatDayAndTime(
                        recording.recordedAt,
                        Localizations.localeOf(context).languageCode,
                      )
                    : name,
                style: text.bodyLarge!.copyWith(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: colors.foreground,
                ),
              ),
              if (details != null)
                Text(
                  details,
                  style: text.bodyMedium!.copyWith(
                    fontSize: 13,
                    color: colors.secondary,
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
