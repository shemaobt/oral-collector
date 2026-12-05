import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/widgets/app_disc.dart';
import '../../../../shared/widgets/app_row.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/progress_beads.dart';
import '../../../../shared/widgets/row_group.dart';
import '../../../../shared/widgets/upload_status_badge.dart';
import '../file_import_entry.dart';

enum ImportSendState { queued, sending, sent, notSent }

class ImportSendMark extends StatelessWidget {
  const ImportSendMark(this.state, {super.key, this.percent = 0});

  final ImportSendState state;
  final int percent;

  @override
  Widget build(BuildContext context) => switch (state) {
    ImportSendState.sent => const UploadStatusBadge(
      status: 'uploaded',
      compact: true,
    ),
    ImportSendState.sending => UploadStatusBadge(
      status: 'uploading',
      percent: percent,
      compact: true,
    ),
    ImportSendState.queued => _word(
      context,
      AppLocalizations.of(context).import_queued,
      AppColors.of(context).secondary,
    ),
    ImportSendState.notSent => _word(
      context,
      AppLocalizations.of(context).import_notSent,
      AppColors.of(context).error,
    ),
  };

  Widget _word(BuildContext context, String word, Color color) => Text(
    word,
    style: Theme.of(context).textTheme.labelSmall?.copyWith(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: color,
    ),
  );
}

class WebImportSending extends StatelessWidget {
  const WebImportSending({
    super.key,
    required this.entries,
    required this.stateOf,
    required this.percent,
    required this.sending,
  });

  final List<FileImportEntry> entries;
  final ImportSendState Function(FileImportEntry) stateOf;
  final int percent;
  final bool sending;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        RowGroup(
          padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 14),
          children: [
            for (final entry in entries)
              AppRow(
                title: entry.fileName.replaceAll(RegExp(r'\.[^.]+$'), ''),
                lead: const AppDisc(
                  tone: DiscTone.onCard,
                  child: BrushSign(Sign.file),
                ),
                detailLead:
                    entry.storyteller?.name ?? l10n.recordings_noStoryteller,
                detail: formatClock(
                  Duration(seconds: entry.durationSeconds.round()),
                ),
                state: ImportSendMark(stateOf(entry), percent: percent),
                below: stateOf(entry) == ImportSendState.sending
                    ? ProgressBeads(percent: percent)
                    : null,
              ),
          ],
        ),
        if (sending)
          Text(
            l10n.import_keepTabOpen,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontSize: 15,
              color: AppColors.of(context).secondary,
            ),
          ),
      ],
    );
  }
}
