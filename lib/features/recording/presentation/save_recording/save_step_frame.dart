import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/round_button.dart';
import '../../../../shared/widgets/step_dots.dart';
import '../notifiers/recording_player_notifier.dart';
import '../widgets/recording_player_controls.dart';

const _steps = 5;
const _slot = SizedBox(width: 44);

class SaveStepFrame extends StatelessWidget {
  const SaveStepFrame({
    super.key,
    required this.step,
    required this.recording,
    required this.title,
    required this.body,
    this.onBack,
    this.later,
    this.foot,
  });

  final int step;
  final Widget recording;
  final String title;
  final Widget body;
  final VoidCallback? onBack;
  final Widget? later;
  final Widget? foot;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final back = onBack;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 20,
          children: [
            SizedBox(
              height: 48,
              child: Row(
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
                      tone: RoundButtonTone.resting,
                    ),
                  Expanded(
                    child: Center(
                      child: StepDots(
                        step: step,
                        count: _steps,
                        semanticLabel: l10n.saveForm_stepOf(step, _steps),
                      ),
                    ),
                  ),
                  later ?? _slot,
                ],
              ),
            ),
            recording,
            Text(title, style: Theme.of(context).textTheme.displayMedium),
            Expanded(child: SingleChildScrollView(child: body)),
            ?foot,
          ],
        ),
      ),
    );
  }
}

class SaveRecordingRow extends ConsumerStatefulWidget {
  const SaveRecordingRow({
    super.key,
    required this.filePath,
    required this.name,
    required this.meta,
    this.saved = false,
  });

  final String filePath;
  final String name;
  final String meta;
  final bool saved;

  @override
  ConsumerState<SaveRecordingRow> createState() => _SaveRecordingRowState();
}

class _SaveRecordingRowState extends ConsumerState<SaveRecordingRow> {
  @override
  void initState() {
    super.initState();
    final player = ref.read(recordingPlayerProvider(widget.filePath).notifier);
    Future.microtask(() => player.load(filePath: widget.filePath));
  }

  @override
  Widget build(BuildContext context) {
    final player = ref.watch(recordingPlayerProvider(widget.filePath).notifier);
    final text = Theme.of(context).textTheme;
    final sent = AppColors.of(context).info;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Row(
        spacing: 14,
        children: [
          PlayPauseDisc(
            player: player.audioPlayer(),
            onTap: player.togglePlay,
            tone: RoundButtonTone.resting,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 1,
              children: [
                Text(
                  widget.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleMedium,
                ),
                Text(
                  widget.meta,
                  style: text.bodySmall?.copyWith(
                    color: AppColors.of(context).secondary,
                  ),
                ),
              ],
            ),
          ),
          if (widget.saved)
            Row(
              spacing: 4,
              children: [
                BrushSign(Sign.check, size: 14, color: sent),
                Text(
                  AppLocalizations.of(context).saveForm_saved,
                  style: text.bodySmall?.copyWith(fontSize: 13, color: sent),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
