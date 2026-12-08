import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/progress_beads.dart';
import '../../../../shared/widgets/round_button.dart';
import '../../../storyteller/domain/entities/storyteller.dart';
import '../../../sync/presentation/notifiers/sync_notifier.dart';
import '../../domain/entities/classification.dart';
import '../../domain/entities/local_recording_entity.dart';
import '../../domain/recording_row_state.dart';
import '../notifiers/recording_session_notifier.dart';
import '../notifiers/storyteller_names_provider.dart';

const double _rowHeight = 48;
const double _word = 15;

String recordingPageName(LocalRecordingEntity recording, String locale) {
  final title = recording.title?.trim() ?? '';
  return title.isEmpty ? formatDayAndTime(recording.recordedAt, locale) : title;
}

class RecordingPageHeader extends ConsumerWidget {
  const RecordingPageHeader({
    super.key,
    required this.recording,
    required this.resolvedStoryteller,
    this.genreName,
    this.subcategoryName,
    this.registerName,
    this.secondaryLine,
    this.onBack,
    this.menu,
    this.now = DateTime.now,
  });

  final LocalRecordingEntity recording;
  final Storyteller? resolvedStoryteller;
  final String? genreName;
  final String? subcategoryName;
  final String? registerName;
  final String? secondaryLine;
  final VoidCallback? onBack;
  final Widget? menu;
  final DateTime Function() now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).languageCode;
    final r = recording;
    final percent = ref.watch(
      syncNotifierProvider.select(
        (s) => s.uploadingId == (r.deviceId ?? r.id) ? s.syncProgress : null,
      ),
    );
    final state = recordingRowState(
      r,
      recordingActive: ref.watch(
        recordingSessionNotifierProvider.select((s) => s.isRecording),
      ),
      sendingPercent: percent,
    );
    final storyteller = storytellerNameOf(
      r,
      resolved: resolvedStoryteller,
      names: ref.watch(storytellerNamesProvider).valueOrNull,
    );
    final hasGenre = recordingHasGenre(r.genreId);
    final genreLine = [
      if (hasGenre) ?genreName,
      if (hasGenre) ?subcategoryName,
      ?registerName,
    ].join(' · ');
    final muted = text.bodyMedium!.copyWith(
      fontSize: _word,
      color: colors.secondary,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (onBack case final back?)
          RecordingPageTopRow(onBack: back, menu: menu),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [
              Text(
                recordingPageName(r, locale),
                style: text.bodyLarge!.copyWith(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  height: 1.15,
                  color: colors.foreground,
                ),
              ),
              Text(
                '${storyteller ?? l10n.recordings_noStoryteller}'
                ' · ${formatDayMonthYear(r.recordedAt, locale)}',
                style: muted,
              ),
              if (genreLine.isNotEmpty) Text(genreLine, style: muted),
              if (secondaryLine case final line?)
                Text(l10n.recording_alsoClassifiedAsLine(line), style: muted),
              ?_stateLine(context, state, percent),
            ],
          ),
        ),
      ],
    );
  }

  Widget? _stateLine(
    BuildContext context,
    RecordingRowState state,
    int? percent,
  ) {
    if (recordingNeeds(recording).isNotEmpty) return null;
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final (sign, color, word) = switch (state) {
      RecordingRowState.sent => (Sign.check, colors.info, _sent(context)),
      RecordingRowState.sending => (
        Sign.up,
        colors.deep,
        percent == null
            ? l10n.sendState_sending
            : l10n.sendState_sendingPercent(percent),
      ),
      RecordingRowState.onDevice => (
        Sign.device,
        colors.secondary,
        l10n.sendState_onDevice,
      ),
      RecordingRowState.paused => (
        Sign.pause,
        colors.secondary,
        l10n.sendState_pausedWhileRecording,
      ),
      _ => (null, null, null),
    };
    if (sign == null) return null;
    final beads =
        state == RecordingRowState.sending || state == RecordingRowState.paused
        ? ProgressBeads(percent: percent ?? sentPercent(recording))
        : null;
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Row(
            children: [
              BrushSign(sign, size: 18, color: color),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  word!,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontSize: _word,
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          ?beads,
        ],
      ),
    );
  }

  String _sent(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final at = recording.uploadedAt;
    if (at == null) return l10n.sendState_sent;
    final when = formatWhen(
      at.toLocal(),
      now: now(),
      locale: Localizations.localeOf(context).languageCode,
      l10n: l10n,
    );
    return '${l10n.sendState_sent} · $when';
  }
}

class RecordingPageTopRow extends StatelessWidget {
  const RecordingPageTopRow({super.key, required this.onBack, this.menu});

  final VoidCallback onBack;
  final Widget? menu;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _rowHeight),
      child: Row(
        children: [
          RoundButton.sign(
            sign: Sign.back,
            semanticLabel: AppLocalizations.of(context).common_back,
            onPressed: onBack,
            size: RoundButtonSize.small,
            tone: RoundButtonTone.resting,
          ),
          const Spacer(),
          ?menu,
        ],
      ),
    );
  }
}
