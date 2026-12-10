import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_link.dart';
import '../../../../shared/widgets/app_rule.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/app_tile.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../../shared/widgets/wide_page_sides.dart';
import '../../../genre/domain/entities/genre.dart';
import '../file_import_entry.dart';

import 'web_import_drop.dart';
import 'web_import_entry.dart';
import 'web_import_sending.dart';

class WebImportList extends StatelessWidget {
  const WebImportList({
    super.key,
    required this.entries,
    required this.genres,
    required this.errorEntryIds,
    required this.sentEntryIds,
    required this.failedEntryIds,
    required this.sendingEntryId,
    required this.errorKeys,
    required this.scrollController,
    required this.onRemove,
    required this.onPick,
    required this.onPickForAll,
    required this.onChoose,
    required this.onSend,
    required this.sending,
    required this.percent,
  });

  final List<FileImportEntry> entries;
  final List<Genre> genres;
  final Set<String> errorEntryIds;
  final Set<String> sentEntryIds;
  final Set<String> failedEntryIds;
  final String? sendingEntryId;
  final Map<String, GlobalKey> errorKeys;
  final ScrollController scrollController;
  final ValueChanged<String> onRemove;
  final void Function(FileImportEntry, ImportField) onPick;
  final VoidCallback onPickForAll;
  final VoidCallback onChoose;
  final VoidCallback onSend;
  final bool sending;
  final int percent;

  List<FileImportEntry> get _unsent =>
      entries.where((e) => !sentEntryIds.contains(e.id)).toList();

  ImportSendState _stateOf(FileImportEntry entry) {
    if (sentEntryIds.contains(entry.id)) return ImportSendState.sent;
    if (sending && entry.id == sendingEntryId) return ImportSendState.sending;
    return failedEntryIds.contains(entry.id)
        ? ImportSendState.notSent
        : ImportSendState.queued;
  }

  ImportSendState? _idleStateOf(FileImportEntry entry) {
    final state = _stateOf(entry);
    return state == ImportSendState.queued ? null : state;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final unsent = _unsent;
    final Widget list = sending || unsent.isEmpty
        ? WebImportSending(
            entries: entries,
            stateOf: _stateOf,
            percent: percent,
            sending: sending,
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  IntrinsicWidth(
                    child: SectionHeader(
                      title: l10n.import_toSend(unsent.length),
                    ),
                  ),
                  AppLink(
                    label: l10n.import_sameForAll,
                    onPressed: onPickForAll,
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
                        state: _idleStateOf(entry),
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
        if (unsent.isNotEmpty)
          _Summary(entries: unsent, onSend: sending ? null : onSend),
      ],
    );
    return WidePageSides(
      start: SpacingScale.s20,
      end: SpacingScale.s20,
      builder: (context, start, end) => LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          controller: scrollController,
          padding: EdgeInsetsDirectional.fromSTEB(start, 0, end, 40),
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
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.entries, required this.onSend});

  final List<FileImportEntry> entries;
  final VoidCallback? onSend;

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
          AppButton(
            label: l10n.import_sendCount(entries.length),
            sign: Sign.up,
            onPressed: onSend,
          ),
        ],
      ),
    );
  }
}
