import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/utils/genre_helpers.dart';
import '../../../../shared/widgets/app_disc.dart';
import '../../../../shared/widgets/app_row.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/pressable.dart';
import '../../../../shared/widgets/progress_beads.dart';
import '../../../../shared/widgets/todo_mark.dart';
import '../../../../shared/widgets/upload_status_badge.dart';
import '../../../genre/presentation/notifiers/genre_notifier.dart';
import '../../../sync/presentation/notifiers/sync_notifier.dart';
import '../../domain/entities/local_recording_entity.dart';
import '../../domain/entities/review_pendency.dart';
import '../../domain/recording_row_state.dart';
import '../notifiers/recording_session_notifier.dart';
import '../notifiers/stopped_web_sends_provider.dart';
import '../notifiers/storyteller_names_provider.dart';
import '../pendency_label.dart';

class RecordingRow extends ConsumerWidget {
  const RecordingRow({
    super.key,
    required this.recording,
    required this.onTap,
    this.showsMissing = false,
    this.reason,
    this.now = DateTime.now,
  });

  final LocalRecordingEntity recording;
  final VoidCallback onTap;
  final bool showsMissing;
  final String? reason;
  final DateTime Function() now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final r = recording;
    final genre = ref.watch(
      genreNotifierProvider.select(
        (s) => s.genres.where((g) => g.id == r.genreId).firstOrNull,
      ),
    );
    final storyteller =
        r.storytellerName ??
        ref.watch(storytellerNamesProvider).valueOrNull?[r.storytellerId];
    final (state, percent) = watchRecordingRowState(ref, r);
    final title = r.title?.trim() ?? '';
    final missing = showsMissing ? whatIsMissing(r) : const <MissingDetail>[];
    return Pressable(
      onTap: onTap,
      child: AppRow(
        kind: reason == null ? AppRowKind.recording : AppRowKind.needsYou,
        lead: AppDisc(
          tone: DiscTone.onCard,
          child: BrushSign(genre == null ? Sign.tag : genreSign(genre.icon)),
        ),
        title: title.isEmpty ? formatDayAndTime(r.recordedAt, locale) : title,
        detailLead: reason == null && missing.isEmpty
            ? storyteller ?? l10n.recordings_noStoryteller
            : null,
        detail:
            reason ??
            (missing.isEmpty
                ? [
                    formatLength(r.durationSeconds),
                    formatWhen(
                      r.recordedAt,
                      now: now(),
                      locale: locale,
                      l10n: l10n,
                    ),
                  ].join(' · ')
                : missingDetailsLine(l10n, missing)),
        state: reason != null
            ? null
            : missing.isEmpty || state == RecordingRowState.needsYou
            ? _State(state, percent)
            : null,
        stacksWideState: true,
        detailWraps: reason != null || missing.isNotEmpty,
        below: switch (state) {
          RecordingRowState.sending || RecordingRowState.paused =>
            ProgressBeads(percent: percent ?? sentPercent(r)),
          _ => null,
        },
      ),
    );
  }
}

(RecordingRowState, int?) watchRecordingRowState(
  WidgetRef ref,
  LocalRecordingEntity r,
) {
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
    sendStopped: ref.watch(
      stoppedSendServerIdsProvider.select((ids) => ids.contains(r.serverId)),
    ),
  );
  return (state, percent);
}

class RecordingStateMark extends ConsumerWidget {
  const RecordingStateMark(this.recording, {super.key});

  final LocalRecordingEntity recording;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (state, percent) = watchRecordingRowState(ref, recording);
    return _State(state, percent);
  }
}

class _State extends StatelessWidget {
  const _State(this.state, this.percent);

  final RecordingRowState state;
  final int? percent;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    UploadStatusBadge badge(String status) =>
        UploadStatusBadge(status: status, percent: percent, compact: true);
    return switch (state) {
      RecordingRowState.needsYou => badge('failed_exhausted'),
      RecordingRowState.sending => badge('uploading'),
      RecordingRowState.onDevice => badge('local'),
      RecordingRowState.sent => badge('uploaded'),
      RecordingRowState.incomplete => TodoMark(
        label: l10n.sendState_missingDetails,
      ),
      RecordingRowState.paused => Text(
        l10n.sendState_paused,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.of(context).secondary,
        ),
      ),
    };
  }
}
