import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/widgets/app_window.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/round_button.dart';
import '../../../../shared/widgets/step_dots.dart';
import '../../domain/entities/local_recording_entity.dart';
import '../notifiers/recording_player_notifier.dart';
import 'recording_player_controls.dart';

const _slot = SizedBox(width: 44);

class FichaStepFrame extends StatefulWidget {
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
    this.busy = false,
  });

  final int step;
  final int total;
  final VoidCallback? onBack;
  final VoidCallback onClose;
  final LocalRecordingEntity recording;
  final String? storyteller;
  final String question;
  final Widget answers;
  final bool busy;

  @override
  State<FichaStepFrame> createState() => _FichaStepFrameState();
}

class _FichaStepFrameState extends State<FichaStepFrame>
    with SingleTickerProviderStateMixin {
  var _forward = true;
  late final AnimationController _sliding;

  @override
  void initState() {
    super.initState();
    _sliding = AnimationController(vsync: this);
  }

  @override
  void didUpdateWidget(FichaStepFrame old) {
    super.didUpdateWidget(old);
    if (widget.step == old.step) return;
    _forward = widget.step > old.step;
    if (context.motion.still) return;
    _sliding
      ..duration = context.motion.base
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _sliding.dispose();
    super.dispose();
  }

  Widget _slide(Widget child, Animation<double> run) {
    final motion = context.motion;
    final side = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
    return AnimatedBuilder(
      animation: run,
      child: child,
      builder: (_, child) {
        final leaving = run.status == AnimationStatus.reverse;
        final away = (leaving == _forward ? -1 : 1) * side * motion.slide;
        final shown = motion.enter.transform(run.value);
        return IgnorePointer(
          ignoring: !run.isCompleted,
          child: Opacity(
            opacity: shown,
            child: Transform.translate(
              offset: Offset(away * (1 - shown), 0),
              child: child,
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final motion = context.motion;
    final FichaStepFrame(:step, :total, :onClose, :question, :answers) = widget;
    final back = widget.onBack;
    final content = Column(
      key: ValueKey(step),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Text(question, style: Theme.of(context).textTheme.displayMedium),
        Flexible(
          child: SingleChildScrollView(
            child: AbsorbPointer(
              absorbing: widget.busy,
              child: ExcludeFocus(
                excluding: widget.busy,
                child: Opacity(
                  opacity: widget.busy ? OpacityScale.o40 : 1,
                  child: answers,
                ),
              ),
            ),
          ),
        ),
      ],
    );
    return ColoredBox(
      color: AppColors.of(context).card,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          24,
          20,
          28 +
              (AppWindow.contains(context)
                  ? 0
                  : MediaQuery.viewInsetsOf(context).bottom),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            Row(
              children: [
                if (back == null)
                  _slot
                else
                  AnimatedBuilder(
                    animation: _sliding,
                    child: RoundButton.sign(
                      sign: Sign.back,
                      semanticLabel: MaterialLocalizations.of(
                        context,
                      ).backButtonTooltip,
                      onPressed: widget.busy ? null : back,
                      size: RoundButtonSize.small,
                      tone: RoundButtonTone.onCard,
                    ),
                    builder: (_, child) => IgnorePointer(
                      ignoring: _sliding.isAnimating,
                      child: child,
                    ),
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
            _RecordingLine(
              recording: widget.recording,
              storyteller: widget.storyteller,
            ),
            Flexible(
              child: motion.still
                  ? content
                  : AnimatedSize(
                      duration: motion.base,
                      curve: motion.enter,
                      alignment: Alignment.topCenter,
                      child: AnimatedSwitcher(
                        duration: motion.base,
                        transitionBuilder: _slide,
                        layoutBuilder: (current, leaving) => Stack(
                          alignment: Alignment.topCenter,
                          children: [...leaving, ?current],
                        ),
                        child: content,
                      ),
                    ),
            ),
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
      if (storyteller != null)
        storyteller!
      else if (recording.storytellerId?.isEmpty ?? true)
        l10n.recordings_noStoryteller,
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
          tone: RoundButtonTone.onCard,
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
