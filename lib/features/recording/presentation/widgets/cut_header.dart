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
import 'cut_top.dart';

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
    this.back = false,
  });

  final String title;
  final LocalRecordingEntity recording;
  final Duration total;
  final Duration position;
  final bool playing;
  final VoidCallback? onLeave;
  final VoidCallback onToggle;
  final bool back;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = AppColors.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final known = storytellerNameOf(
      recording,
      resolved: ref.watch(
        recordingDetailProvider(
          recording.id,
        ).select((s) => s.resolvedStoryteller),
      ),
      names: ref.watch(storytellerNamesProvider).valueOrNull,
    );
    final id = recording.storytellerId;
    final storyteller =
        known ??
        (id == null || id.isEmpty
            ? null
            : ref.watch(storytellerByIdProvider(id)).valueOrNull?.name);
    final totalClock = formatClock(total);
    final time = text.bodyLarge!.copyWith(
      fontSize: 17,
      fontWeight: FontWeight.w600,
      color: colors.foreground,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        spacing: back ? 22 : 18,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CutTop(
            title: title,
            recording: recording,
            onLeave: onLeave,
            back: back,
            details:
                '${storyteller ?? l10n.recordings_noStoryteller}'
                ' · $totalClock · ${l10n.trim_recordedOn(formatDayAndMonth(recording.recordedAt, locale))}',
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
