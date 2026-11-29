import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/utils/genre_helpers.dart';
import '../../../../shared/widgets/app_disc.dart';
import '../../../../shared/widgets/app_link.dart';
import '../../../../shared/widgets/app_row.dart';
import '../../../../shared/widgets/app_rule.dart';
import '../../../../shared/widgets/app_tile.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/pressable.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../../shared/widgets/todo_mark.dart';
import '../../../../shared/widgets/upload_status_badge.dart';
import '../../../genre/domain/entities/genre.dart';
import '../../../recording/domain/entities/review_pendency.dart';
import '../../../recording/domain/server_deletion_policy.dart';
import '../../../sync/presentation/notifiers/sync_notifier.dart';
import '../notifiers/latest_recordings_provider.dart';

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
                for (final (i, latest) in recordings.indexed) ...[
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
    final percent = ref.watch(
      syncNotifierProvider.select(
        (s) => s.uploadingId == (r.deviceId ?? r.id) ? s.syncProgress : null,
      ),
    );
    final sent = serverHasRecording(
      serverId: r.serverId,
      uploadStatus: r.uploadStatus,
    );
    final title = r.title?.trim() ?? '';
    return Pressable(
      onTap: onTap,
      child: AppRow(
        lead: AppDisc(tone: DiscTone.onCard, child: BrushSign(sign)),
        title: title.isEmpty ? formatDayAndTime(r.recordedAt, locale) : title,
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
        state: switch (percent) {
          final p? => UploadStatusBadge(
            status: 'uploading',
            percent: p,
            compact: true,
          ),
          _ when sent && recordingPendencies(r).isNotEmpty => TodoMark(
            label: l10n.sendState_missingDetails,
          ),
          _ => UploadStatusBadge(status: r.uploadStatus, compact: true),
        },
      ),
    );
  }
}
