import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_link.dart';
import '../../../../shared/widgets/app_rule.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/app_tile.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/progress_beads.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../genre/domain/entities/genre.dart';
import '../file_import_entry.dart';

import 'web_import_drop.dart';
import 'web_import_entry.dart';

typedef SendProgress = ({int done, int sent, int total});

class WebImportList extends StatelessWidget {
  const WebImportList({
    super.key,
    required this.entries,
    required this.genres,
    required this.errorEntryIds,
    required this.sentEntryIds,
    required this.errorKeys,
    required this.scrollController,
    required this.onRemove,
    required this.onPick,
    required this.onPickForAll,
    required this.onChoose,
    required this.onSend,
    required this.sending,
    this.progress,
  });

  final List<FileImportEntry> entries;
  final List<Genre> genres;
  final Set<String> errorEntryIds;
  final Set<String> sentEntryIds;
  final Map<String, GlobalKey> errorKeys;
  final ScrollController scrollController;
  final ValueChanged<String> onRemove;
  final void Function(FileImportEntry, ImportField) onPick;
  final VoidCallback onPickForAll;
  final VoidCallback onChoose;
  final VoidCallback onSend;
  final bool sending;
  final SendProgress? progress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final list = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            IntrinsicWidth(
              child: SectionHeader(title: l10n.import_toSend(entries.length)),
            ),
            AppLink(
              label: l10n.import_sameForAll,
              onPressed: sending ? null : onPickForAll,
            ),
          ],
        ),
        AppTile(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Column(
            children: [
              for (final (i, entry) in entries.indexed) ...[
                if (i > 0) const AppRule(),
                WebImportEntry(
                  key: errorKeys[entry.id],
                  entry: entry,
                  genres: genres,
                  flagged: errorEntryIds.contains(entry.id),
                  onRemove: () => onRemove(entry.id),
                  onPick: (field) => onPick(entry, field),
                  sending: sending,
                  sent: sentEntryIds.contains(entry.id),
                ),
              ],
            ],
          ),
        ),
      ],
    );
    final side = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        WebImportDrop(onChoose: sending ? null : onChoose, more: true),
        _Summary(
          entries: entries,
          onSend: sending ? null : onSend,
          progress: progress,
        ),
      ],
    );
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
        child: box.maxWidth >= AppShell.wideBreakpoint
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 24,
                children: [
                  Expanded(child: list),
                  SizedBox(
                    width: 360,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 36),
                      child: side,
                    ),
                  ),
                ],
              )
            : Column(spacing: 24, children: [list, side]),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({
    required this.entries,
    required this.onSend,
    required this.progress,
  });

  final List<FileImportEntry> entries;
  final VoidCallback? onSend;
  final SendProgress? progress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final strong = text.bodyLarge?.copyWith(fontWeight: FontWeight.w600);
    final total = entries.fold<double>(0, (t, e) => t + e.durationSeconds);
    return AppTile(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.import_audioCount(entries.length),
                  style: strong,
                ),
              ),
              Text(
                formatClock(Duration(seconds: total.round())),
                style: strong,
              ),
            ],
          ),
          Text(
            l10n.import_sendSummary,
            style: text.bodyMedium?.copyWith(
              fontSize: 15,
              height: 1.45,
              color: AppColors.of(context).secondary,
            ),
          ),
          ?_progressOf(context),
          AppButton(
            label: l10n.import_sendCount(entries.length),
            sign: Sign.up,
            onPressed: onSend,
          ),
        ],
      ),
    );
  }

  Widget? _progressOf(BuildContext context) {
    final p = progress;
    if (p == null) return null;
    final locale = AppLocalizations.of(context).localeName;
    final share = p.total > 0 ? p.sent / p.total : 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        ProgressBeads(
          percent: ((p.done + share) / entries.length * 100).round(),
        ),
        Text(
          [
            '${p.done} / ${entries.length}',
            if (p.total > 0)
              '${formatFileSize(p.sent, locale: locale)} / '
                  '${formatFileSize(p.total, locale: locale)}',
          ].join(' · '),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.of(context).secondary,
          ),
        ),
      ],
    );
  }
}
