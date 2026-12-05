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
    this.back = false,
  });

  final String title;
  final LocalRecordingEntity? recording;
  final VoidCallback? onLeave;
  final String? details;
  final bool back;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = AppColors.of(context);
    final recording = this.recording;
    final details = this.details;
    final name = recording?.title?.trim() ?? '';

    return Column(
      spacing: back ? 10 : 14,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: RoundButton.sign(
            sign: back ? Sign.back : Sign.plus,
            turns: back ? 0 : 0.125,
            semanticLabel: back ? l10n.common_back : l10n.common_close,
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
          Padding(
            padding: EdgeInsets.only(top: back ? 12 : 0),
            child: Column(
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
          ),
      ],
    );
  }
}
