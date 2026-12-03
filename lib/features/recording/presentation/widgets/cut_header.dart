import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/round_button.dart';
import '../../domain/entities/local_recording_entity.dart';
import '../notifiers/recording_detail_notifier.dart';
import '../notifiers/storyteller_names_provider.dart';

class CutHeader extends ConsumerWidget {
  const CutHeader({
    super.key,
    required this.title,
    required this.recording,
    required this.total,
    required this.position,
    required this.playing,
    required this.onLeave,
    required this.onToggle,
  });

  final String title;
  final LocalRecordingEntity recording;
  final Duration total;
  final Duration position;
  final bool playing;
  final VoidCallback onLeave;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = AppColors.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final storyteller = storytellerNameOf(
      recording,
      resolved: ref.watch(
        recordingDetailProvider(
          recording.id,
        ).select((s) => s.resolvedStoryteller),
      ),
      names: ref.watch(storytellerNamesProvider).valueOrNull,
    );
    final name = recording.title?.trim() ?? '';
    final totalClock = formatClock(total);
    final muted = text.bodyMedium!.copyWith(
      fontSize: 13,
      color: colors.secondary,
    );
    final time = text.bodyLarge!.copyWith(
      fontSize: 17,
      fontWeight: FontWeight.w600,
      color: colors.foreground,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        spacing: 18,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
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
              Column(
                spacing: 4,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name.isEmpty
                        ? formatDayAndTime(recording.recordedAt, locale)
                        : name,
                    style: time,
                  ),
                  Text(
                    '${storyteller ?? l10n.recordings_noStoryteller}'
                    ' · $totalClock · ${l10n.trim_recordedOn(formatDayAndMonth(recording.recordedAt, locale))}',
                    style: muted,
                  ),
                ],
              ),
            ],
          ),
          Row(
            spacing: 14,
            children: [
              RoundButton.sign(
                sign: playing ? Sign.pause : Sign.play,
                semanticLabel: playing
                    ? l10n.a11y_pauseAudio
                    : l10n.trim_listen,
                onPressed: onToggle,
                size: RoundButtonSize.player,
              ),
              Flexible(
                child: Text.rich(
                  TextSpan(
                    text: formatClock(position),
                    style: time,
                    children: [
                      TextSpan(
                        text: ' / $totalClock',
                        style: time.copyWith(
                          fontWeight: FontWeight.w500,
                          color: colors.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
