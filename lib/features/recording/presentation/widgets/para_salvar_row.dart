import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_link.dart';
import '../../../../shared/widgets/app_window.dart';
import '../../../../shared/widgets/app_word_button.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/round_button.dart';
import '../../data/services/recovery_coordinator.dart';
import '../notifiers/interrupted_sessions_notifier.dart';
import '../notifiers/recording_player_notifier.dart';
import '../notifiers/recording_player_state.dart';
import '../notifiers/recording_session_notifier.dart';
import 'recording_player_controls.dart';

final double _discGap =
    14 - (RoundButton.minTouchTarget - RoundButtonSize.small.diameter) / 2;

class ParaSalvarRow extends ConsumerStatefulWidget {
  const ParaSalvarRow({
    super.key,
    required this.session,
    required this.mostRecent,
    this.divided = false,
    required this.onSave,
    required this.onContinue,
    required this.onDiscard,
  });

  final InterruptedSession session;
  final bool mostRecent;
  final bool divided;
  final VoidCallback onSave;
  final VoidCallback onContinue;
  final VoidCallback onDiscard;

  @override
  ConsumerState<ParaSalvarRow> createState() => _ParaSalvarRowState();
}

class _ParaSalvarRowState extends ConsumerState<ParaSalvarRow> {
  late final _playerKey = 'unsaved:${widget.session.sessionId}';

  @override
  void initState() {
    super.initState();
    final sessions = ref.read(interruptedSessionsNotifierProvider.notifier);
    final player = ref.read(recordingPlayerProvider(_playerKey).notifier);
    final web = ref.read(isWebPlatformProvider);
    unawaited(
      sessions
          .audioOf(widget.session.sessionId)
          .then(
            (audio) => web && audio.isNotEmpty
                ? player.loadStored(audio.single)
                : player.loadFiles(audio),
          ),
    );
  }

  String _when(AppLocalizations l10n, String locale) {
    final when = formatDayWordAndClock(
      widget.session.startedAt,
      now: DateTime.now(),
      locale: locale,
      l10n: l10n,
    );
    final project = ref.watch(keptProjectProvider(widget.session.projectId));
    final detail = [
      when,
      if (widget.mostRecent) l10n.paraSalvar_mostRecent,
      ?project?.name,
    ];
    return detail.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final player = ref.watch(recordingPlayerProvider(_playerKey).notifier);
    final failure = switch (ref
        .watch(recordingPlayerProvider(_playerKey))
        .errorKind) {
      RecordingPlayerError.fileNotFound => l10n.recording_audioFileNotFound,
      RecordingPlayerError.loadFailed => l10n.recording_audioLoadFailed,
      null => null,
    };
    final seconds = widget.session.totalDuration.inMilliseconds / 1000;
    final canContinue = !ref.watch(isWebPlatformProvider);
    final window = AppWindow.contains(context) && !canContinue;
    final disc = failure == null
        ? PlayPauseDisc(player: player.audioPlayer(), onTap: player.togglePlay)
        : const SizedBox.square(dimension: RoundButton.minTouchTarget);
    final told = Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 1,
        children: [
          Text(
            formatLength(seconds),
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          Text(
            _when(l10n, locale),
            style: text.bodySmall?.copyWith(
              color: AppColors.of(context).secondary,
            ),
          ),
          if (failure != null)
            Text(
              failure,
              style: text.bodySmall?.copyWith(
                color: AppColors.of(context).error,
              ),
            ),
        ],
      ),
    );
    final discard = AppWordButton(
      label: l10n.recovery_discard,
      sign: window ? null : Sign.trash,
      small: true,
      padding: window ? const EdgeInsets.symmetric(horizontal: 6) : null,
      onPressed: () {
        unawaited(player.audioPlayer().pause());
        widget.onDiscard();
      },
    );
    final save = AppButton(
      label: l10n.recovery_save,
      tone: HandCutButtonTone.quietOnCard,
      size: HandCutButtonSize.small,
      onPressed: widget.onSave,
    );
    final border = BoxDecoration(
      border: widget.divided
          ? Border(top: BorderSide(color: AppColors.of(context).border))
          : null,
    );
    if (window) {
      return Container(
        decoration: border,
        constraints: const BoxConstraints(minHeight: 68),
        child: Row(spacing: 14, children: [disc, told, discard, save]),
      );
    }
    return Container(
      decoration: border,
      padding: const EdgeInsets.only(top: 14, bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          LayoutBuilder(
            builder: (context, box) => Row(
              spacing: _discGap,
              children: [
                disc,
                told,
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: box.maxWidth / 2),
                  child: save,
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: RoundButton.minTouchTarget + _discGap - AppLink.flushInset,
            ),
            child: Wrap(
              alignment: canContinue
                  ? WrapAlignment.spaceBetween
                  : WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (canContinue)
                  AppLink(
                    label: l10n.paraSalvar_continue,
                    sign: Sign.mic,
                    flush: true,
                    onPressed: widget.onContinue,
                  ),
                discard,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
