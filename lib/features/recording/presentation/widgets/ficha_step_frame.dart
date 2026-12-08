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
    this.alone = false,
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
  final bool alone;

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

  Widget _subtitle(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = widget.recording.title ?? '';
    final recording = [
      title.isNotEmpty
          ? title
          : formatDayAndTime(
              widget.recording.recordedAt,
              Localizations.localeOf(context).languageCode,
            ),
      ?_teller(l10n, widget.recording, widget.storyteller),
    ].join(' · ');
    final sentence = widget.alone
        ? l10n.recording_fichaOnlyThisLeft(recording)
        : l10n.recording_fichaOf(recording);
    final stop = l10n.recording_fichaOf('');
    return Text(
      RegExp(r'[.!?…。！？।؟]$').hasMatch(recording)
          ? sentence.replaceFirst('$recording$stop', recording)
          : sentence,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        fontSize: 15,
        color: AppColors.of(context).secondary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final motion = context.motion;
    final FichaStepFrame(:step, :total, :onClose, :question, :answers) = widget;
    final back = widget.onBack;
    final inWindow = AppWindow.contains(context);
    final alone = inWindow && widget.alone;
    final gap = inWindow ? 14.0 : 16.0;
    final text = Theme.of(context).textTheme;
    final close = RoundButton.sign(
      sign: Sign.plus,
      turns: 0.125,
      semanticLabel: l10n.common_close,
      onPressed: onClose,
      size: RoundButtonSize.small,
      tone: RoundButtonTone.onCard,
    );
    final title = Text(
      question,
      style: inWindow
          ? text.displayMedium?.copyWith(fontSize: 30, height: 1.1)
          : text.displayMedium,
    );
    final content = Column(
      key: ValueKey(step),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: gap,
      children: [
        if (alone)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: title),
              close,
            ],
          )
        else
          title,
        if (inWindow) _subtitle(context),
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
        padding: inWindow
            ? EdgeInsets.zero
            : EdgeInsets.fromLTRB(
                20,
                24,
                20,
                28 + MediaQuery.viewInsetsOf(context).bottom,
              ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: gap,
          children: [
            if (!alone)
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
                  close,
                ],
              ),
            if (!inWindow)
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

String? _teller(
  AppLocalizations l10n,
  LocalRecordingEntity recording,
  String? storyteller,
) =>
    storyteller ??
    ((recording.storytellerId?.isEmpty ?? true)
        ? l10n.recordings_noStoryteller
        : null);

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
      ?_teller(l10n, recording, storyteller),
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
