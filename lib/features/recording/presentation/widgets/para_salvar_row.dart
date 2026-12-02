import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' as intl;

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_link.dart';
import '../../../../shared/widgets/app_word_button.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/round_button.dart';
import '../../data/services/recovery_coordinator.dart';
import '../notifiers/interrupted_sessions_notifier.dart';
import '../notifiers/recording_player_notifier.dart';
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
    unawaited(
      sessions.audioOf(widget.session.sessionId).then(player.loadFiles),
    );
  }

  String _when(AppLocalizations l10n, String locale) {
    final started = widget.session.startedAt;
    final now = DateTime.now();
    final day = DateTime(started.year, started.month, started.day);
    final dayWord = day == DateTime(now.year, now.month, now.day)
        ? l10n.when_today
        : day == DateTime(now.year, now.month, now.day - 1)
        ? l10n.when_yesterday
        : intl.DateFormat.MMMd(locale).format(started);
    final when = l10n.paraSalvar_when(
      dayWord,
      intl.DateFormat.Hm(locale).format(started),
    );
    return widget.mostRecent ? '$when · ${l10n.paraSalvar_mostRecent}' : when;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final player = ref.watch(recordingPlayerProvider(_playerKey).notifier);
    final seconds = widget.session.totalDuration.inMilliseconds / 1000;
    final canContinue =
        !ref.watch(isWebPlatformProvider) && !widget.session.finished;
    return Container(
      decoration: BoxDecoration(
        border: widget.divided
            ? Border(top: BorderSide(color: AppColors.of(context).border))
            : null,
      ),
      padding: const EdgeInsets.only(top: 14, bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          LayoutBuilder(
            builder: (context, box) => Row(
              spacing: _discGap,
              children: [
                PlayPauseDisc(
                  player: player.audioPlayer(),
                  onTap: player.togglePlay,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 1,
                    children: [
                      Text(
                        formatLength(seconds),
                        style: text.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        _when(l10n, locale),
                        style: text.bodySmall?.copyWith(
                          color: AppColors.of(context).secondary,
                        ),
                      ),
                    ],
                  ),
                ),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: box.maxWidth / 2),
                  child: AppButton(
                    label: l10n.recovery_save,
                    tone: HandCutButtonTone.quietOnCard,
                    size: HandCutButtonSize.small,
                    onPressed: widget.onSave,
                  ),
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
                AppWordButton(
                  label: l10n.recovery_discard,
                  sign: Sign.trash,
                  small: true,
                  onPressed: () {
                    unawaited(player.audioPlayer().pause());
                    widget.onDiscard();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
