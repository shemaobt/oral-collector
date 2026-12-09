import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/utils/genre_helpers.dart';
import '../../../../shared/widgets/app_disc.dart';
import '../../../../shared/widgets/app_link.dart';
import '../../../../shared/widgets/app_row.dart';
import '../../../../shared/widgets/app_rule.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/app_table.dart';
import '../../../../shared/widgets/app_tile.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/pressable.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../../shared/widgets/todo_mark.dart';
import '../../../../shared/widgets/upload_status_badge.dart';
import '../../../genre/domain/entities/genre.dart';
import '../../../recording/domain/entities/local_recording_entity.dart';
import '../../../recording/domain/entities/review_pendency.dart';
import '../../../recording/domain/recording_row_state.dart';
import '../../../recording/domain/server_deletion_policy.dart';
import '../../../recording/presentation/notifiers/stopped_web_sends_provider.dart';
import '../../../sync/presentation/notifiers/sync_notifier.dart';
import '../notifiers/latest_recordings_provider.dart';

const _phoneRows = 3;

class LatestRecordings extends StatelessWidget {
  const LatestRecordings({
    super.key,
    required this.recordings,
    required this.genres,
    required this.onOpen,
    required this.onSeeAll,
    this.padding = EdgeInsets.zero,
  });

  final List<LatestRecording> recordings;
  final List<Genre> genres;
  final ValueChanged<String> onOpen;
  final VoidCallback onSeeAll;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.sizeOf(context).width >= AppShell.wideBreakpoint) {
      return LatestTable(
        recordings: recordings,
        genres: genres,
        onOpen: onOpen,
        onSeeAll: onSeeAll,
        padding: padding,
      );
    }
    final l10n = AppLocalizations.of(context);
    final signs = {for (final g in genres) g.id: genreSign(g.icon)};
    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          SectionHeader(
            title: l10n.home_latestRecordings,
            trailing: AppLink(label: l10n.home_seeAll, onPressed: onSeeAll),
          ),
          AppTile(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, latest)
                    in recordings.take(_phoneRows).indexed) ...[
                  if (i > 0) const AppRule(),
                  _LatestRow(
                    latest: latest,
                    sign: signs[latest.recording.genreId] ?? Sign.tag,
                    onTap: () => onOpen(latest.recording.id),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LatestRow extends ConsumerWidget {
  const _LatestRow({
    required this.latest,
    required this.sign,
    required this.onTap,
  });

  final LatestRecording latest;
  final Sign sign;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final r = latest.recording;
    return Pressable(
      onTap: onTap,
      child: AppRow(
        lead: AppDisc(tone: DiscTone.onCard, child: BrushSign(sign)),
        title: _titleOf(r, locale),
        detailLead: latest.storytellerName,
        detail: [
          formatLength(r.durationSeconds),
          formatWhen(
            r.recordedAt,
            now: DateTime.now(),
            locale: locale,
            l10n: l10n,
          ),
        ].join(' · '),
        state: _LatestState(r),
        stacksWideState: true,
      ),
    );
  }
}

class _LatestState extends ConsumerWidget {
  const _LatestState(this.r);

  final LocalRecordingEntity r;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final percent = ref.watch(
      syncNotifierProvider.select(
        (s) => s.uploadingId == (r.deviceId ?? r.id) ? s.syncProgress : null,
      ),
    );
    final stopped = ref.watch(
      stoppedSendServerIdsProvider.select((ids) => ids.contains(r.serverId)),
    );
    final sent = serverHasRecording(
      serverId: r.serverId,
      uploadStatus: r.uploadStatus,
    );
    return switch (percent) {
      _ when stopped => const UploadStatusBadge(
        status: 'failed_exhausted',
        compact: true,
      ),
      final p? => UploadStatusBadge(
        status: 'uploading',
        percent: p,
        compact: true,
      ),
      _ when sent && recordingPendencies(r).isNotEmpty => TodoMark(
        label: AppLocalizations.of(context).sendState_missingDetails,
      ),
      _
          when r.uploadStatus == 'failed_description' &&
              recordingNeeds(r).isEmpty =>
        TodoMark(label: AppLocalizations.of(context).sendState_missingDetails),
      _ => UploadStatusBadge(status: r.uploadStatus, compact: true),
    };
  }
}

class LatestTable extends StatelessWidget {
  const LatestTable({
    super.key,
    required this.recordings,
    required this.genres,
    required this.onOpen,
    required this.onSeeAll,
    this.padding = EdgeInsets.zero,
  });

  final List<LatestRecording> recordings;
  final List<Genre> genres;
  final ValueChanged<String> onOpen;
  final VoidCallback onSeeAll;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final body = text.bodyLarge?.copyWith(fontSize: 15);
    final signs = {for (final g in genres) g.id: genreSign(g.icon)};
    Text cell(String value, [TextStyle? style]) =>
        Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: style);
    final table = AppTable(
      columns: [
        const AppTableColumn.fixed('', 44),
        AppTableColumn.share(l10n.home_tableRecording, 22),
        AppTableColumn.share(l10n.detail_storyteller, 12),
        AppTableColumn.fixed(l10n.detail_duration, 80),
        AppTableColumn.fixed(l10n.home_tableWhen, 110),
        AppTableColumn.fixed(l10n.home_tableState, 120, end: true),
      ],
      rows: [
        for (final latest in recordings)
          AppTableRow(
            onTap: () => onOpen(latest.recording.id),
            cells: [
              AppDisc(
                tone: DiscTone.onCard,
                child: BrushSign(signs[latest.recording.genreId] ?? Sign.tag),
              ),
              cell(
                _titleOf(latest.recording, locale),
                text.bodyLarge?.copyWith(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
              cell(latest.storytellerName ?? '', body),
              cell(
                formatLength(latest.recording.durationSeconds),
                body?.copyWith(
                  fontWeight: FontWeight.w500,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              cell(
                formatWhen(
                  latest.recording.recordedAt,
                  now: DateTime.now(),
                  locale: locale,
                  l10n: l10n,
                ),
                body?.copyWith(color: colors.secondary),
              ),
              _LatestState(latest.recording),
            ],
          ),
      ],
    );
    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          SectionHeader(
            title: l10n.home_latestRecordings,
            trailing: AppLink(label: l10n.home_seeAll, onPressed: onSeeAll),
          ),
          table,
        ],
      ),
    );
  }
}

String _titleOf(LocalRecordingEntity r, String locale) {
  final title = r.title?.trim() ?? '';
  return title.isEmpty ? formatDayAndTime(r.recordedAt, locale) : title;
}
