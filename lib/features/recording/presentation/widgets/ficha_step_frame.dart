import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/round_button.dart';
import '../../../../shared/widgets/step_dots.dart';
import '../../domain/entities/local_recording_entity.dart';
import '../notifiers/recording_player_notifier.dart';
import 'recording_player_controls.dart';

const _slot = SizedBox(width: 44);

class FichaStepFrame extends StatelessWidget {
  const FichaStepFrame({
    super.key,
    required this.step,
    required this.total,
    required this.onBack,
    required this.onClose,
    required this.recording,
    required this.storyteller,
    required this.question,
    required this.answers,
  });

  final int step;
  final int total;
  final VoidCallback? onBack;
  final VoidCallback onClose;
  final LocalRecordingEntity recording;
  final String? storyteller;
  final String question;
  final Widget answers;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final back = onBack;
    return ColoredBox(
      color: AppColors.of(context).card,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            Row(
              children: [
                if (back == null)
                  _slot
                else
                  RoundButton.sign(
                    sign: Sign.back,
                    semanticLabel: MaterialLocalizations.of(
                      context,
                    ).backButtonTooltip,
                    onPressed: back,
                    size: RoundButtonSize.small,
                    tone: RoundButtonTone.onCard,
                  ),
                Expanded(
                  child: Center(
                    child: StepDots(
                      step: step,
                      count: total,
                      semanticLabel: l10n.saveForm_stepOf(step, total),
                    ),
                  ),
                ),
                RoundButton.sign(
                  sign: Sign.plus,
                  turns: 0.125,
                  semanticLabel: l10n.common_close,
                  onPressed: onClose,
                  size: RoundButtonSize.small,
                  tone: RoundButtonTone.onCard,
                ),
              ],
            ),
            _RecordingLine(recording: recording, storyteller: storyteller),
            Text(question, style: Theme.of(context).textTheme.displayMedium),
            Flexible(child: SingleChildScrollView(child: answers)),
          ],
        ),
      ),
    );
  }
}

class _RecordingLine extends ConsumerWidget {
  const _RecordingLine({required this.recording, required this.storyteller});

  final LocalRecordingEntity recording;
  final String? storyteller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final player = ref.watch(recordingPlayerProvider(recording.id).notifier);
    final meta = [
      storyteller ?? l10n.recordings_noStoryteller,
      formatLength(recording.durationSeconds),
      formatDayAndMonth(
        recording.recordedAt,
        Localizations.localeOf(context).languageCode,
      ),
    ].join(' · ');
    return Row(
      spacing: 14,
      children: [
        PlayPauseDisc(
          player: player.audioPlayer(),
          onTap: () async {
            await player.load(
              filePath: kIsWeb ? null : recording.localFilePath,
              url: recording.gcsUrl,
            );
            await player.togglePlay();
          },
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                recording.title ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.titleMedium,
              ),
              Text(
                meta,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodySmall?.copyWith(
                  color: AppColors.of(context).secondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
