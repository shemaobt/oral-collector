import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_disc.dart';
import '../../../../shared/widgets/app_row.dart';
import '../../../../shared/widgets/app_table.dart';
import '../../../../shared/widgets/app_tick.dart';
import '../../../../shared/widgets/app_tile.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/quick_notice.dart';
import '../../../../shared/widgets/row_group.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../../shared/widgets/status_banner.dart';
import '../../../../shared/widgets/still_rows.dart';
import '../../../recording/domain/entities/recording.dart';
import '../../../recording/presentation/notifiers/recording_session_notifier.dart';
import '../../../sync/presentation/notifiers/sync_notifier.dart';
import '../notifiers/admin_notifier.dart';

const double _headingGap = 6;
const double _buttonGap = 10;
const _notStarted = #cleaningNotStarted;
const double _tableLeast = 920;

class CleaningSection extends ConsumerStatefulWidget {
  const CleaningSection({
    super.key,
    required this.recordings,
    this.waiting = false,
  });

  final List<Recording> recordings;
  final bool waiting;

  @override
  ConsumerState<CleaningSection> createState() => _CleaningSectionState();
}

class _CleaningSectionState extends ConsumerState<CleaningSection> {
  final Set<String> _selectedIds = {};
  int _starts = 0;

  void _toggleSelection(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  void _toggleSelectAll() {
    final ids = widget.recordings.map((r) => r.id);
    setState(() {
      if (ids.every(_selectedIds.contains)) {
        _selectedIds.removeAll(ids);
      } else {
        _selectedIds.addAll(ids);
      }
    });
  }

  void _clean(List<String> ids) => _start(
    ids,
    ref.read(adminNotifierProvider.notifier),
    quickNoticeOf(context),
    AppLocalizations.of(context),
  );

  Future<void> _start(
    List<String> asked,
    AdminNotifier admin,
    QuickNotice notices,
    AppLocalizations l10n,
  ) async {
    notices.drop(_notStarted);
    final ids = admin.stillQueued(asked);
    if (ids.isEmpty) return;
    if (mounted) setState(() => _starts++);
    final started = await admin.triggerBatchClean(ids);
    if (mounted) {
      setState(() {
        _starts--;
        _selectedIds.removeAll(ids);
      });
    }
    notices.show(
      switch (started) {
        0 => l10n.admin_cleaningFailed,
        1 when ids.length == 1 => l10n.admin_cleaningTriggered,
        _ when started == ids.length => l10n.admin_cleaningPartial(
          started,
          ids.length,
        ),
        _ => l10n.admin_cleaningOthersNot(
          l10n.admin_cleaningPartial(started, ids.length),
          ids.length - started,
        ),
      },
      tone: started == ids.length
          ? QuickNoticeTone.calm
          : QuickNoticeTone.failed,
      action: started == 0
          ? QuickNoticeAction(
              l10n.common_retry,
              () => _start(ids, admin, notices, l10n),
            )
          : null,
      key: started == 0 ? _notStarted : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!ref.watch(isWebPlatformProvider)) {
      return _PhoneQueue(widget.recordings, waiting: widget.waiting);
    }
    final l10n = AppLocalizations.of(context);
    final marked = [
      for (final r in widget.recordings)
        if (_selectedIds.contains(r.id)) r.id,
    ];
    final waiting = l10n.admin_inQueueCount(widget.recordings.length);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _OfflineBand(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: SpacingScale.s4),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: _buttonGap,
            runSpacing: SpacingScale.s8,
            children: [
              Text(
                marked.isEmpty
                    ? waiting
                    : '$waiting · ${l10n.admin_markedCount(marked.length)}',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontSize: 15,
                  color: AppColors.of(context).secondary,
                ),
              ),
              Wrap(
                spacing: _buttonGap,
                runSpacing: SpacingScale.s8,
                children: [
                  AppButton(
                    label: l10n.admin_refreshCleaning,
                    sign: Sign.again,
                    tone: HandCutButtonTone.quiet,
                    size: HandCutButtonSize.small,
                    onPressed: ref
                        .read(adminNotifierProvider.notifier)
                        .refreshCleaningQueue,
                  ),
                  if (marked.isNotEmpty)
                    AppButton(
                      label: l10n.admin_cleanSelected(marked.length),
                      sign: Sign.eraser,
                      size: HandCutButtonSize.small,
                      onPressed: _starts > 0 ? null : () => _clean(marked),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: SpacingScale.s8),
        if (widget.recordings.isEmpty)
          _EmptyQueue(waiting: widget.waiting)
        else
          _QueueTable(
            recordings: widget.recordings,
            marked: _selectedIds,
            onMark: _toggleSelection,
            onMarkAll: _toggleSelectAll,
            onClean: _starts > 0 ? null : (id) => _clean([id]),
          ),
      ],
    );
  }
}

class _QueueTable extends StatelessWidget {
  const _QueueTable({
    required this.recordings,
    required this.marked,
    required this.onMark,
    required this.onMarkAll,
    required this.onClean,
  });

  final List<Recording> recordings;
  final Set<String> marked;
  final ValueChanged<String> onMark;
  final VoidCallback onMarkAll;
  final ValueChanged<String>? onClean;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final body = Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: 15);
    final muted = body?.copyWith(color: AppColors.of(context).secondary);
    Text cell(String value, [TextStyle? style]) =>
        Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: style);
    AppTableRow row(Recording r) {
      final given = r.title?.trim() ?? '';
      final title = given.isEmpty ? l10n.common_untitled : given;
      return AppTableRow(
        cells: [
          _Tick(
            marked: marked.contains(r.id),
            onTap: () => onMark(r.id),
            name: l10n.admin_markRecording(title),
          ),
          cell(title, given.isEmpty ? muted : body),
          cell(formatLength(r.durationSeconds), body),
          cell(formatFileSize(r.fileSizeBytes, locale: l10n.localeName), body),
          cell(r.format.toUpperCase(), body),
          cell(formatDayMonthYear(r.recordedAt.toLocal(), locale), body),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: SpacingScale.s8),
            child: AppButton(
              label: l10n.admin_clean,
              semanticLabel: l10n.admin_cleanRecording(title),
              tone: HandCutButtonTone.quietOnCard,
              size: HandCutButtonSize.small,
              onPressed: switch (onClean) {
                final clean? => () => clean(r.id),
                null => null,
              },
            ),
          ),
        ],
      );
    }

    final table = AppTable.plain(
      columns: [
        AppTableColumn.fixed(
          l10n.admin_markAll,
          64,
          heading: _Tick(
            marked: recordings.every((r) => marked.contains(r.id)),
            onTap: onMarkAll,
            name: l10n.admin_markAll,
          ),
        ),
        AppTableColumn.share(l10n.admin_cleaningTitle, 22),
        AppTableColumn.share(l10n.admin_cleaningDuration, 8, end: true),
        AppTableColumn.share(l10n.admin_cleaningSize, 9, end: true),
        AppTableColumn.share(l10n.admin_cleaningFormat, 8),
        AppTableColumn.share(l10n.admin_cleaningRecorded, 12),
        const AppTableColumn.fixed('', 116, end: true),
      ],
      rows: [for (final r in recordings) row(r)],
    );
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: math.max(constraints.maxWidth, _tableLeast),
          child: table,
        ),
      ),
    );
  }
}

class _Tick extends StatelessWidget {
  const _Tick({required this.marked, required this.onTap, required this.name});

  final bool marked;
  final VoidCallback onTap;
  final String name;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: SpacingScale.s4),
    child: AppTick(
      marked: marked,
      onChanged: (_) => onTap(),
      semanticLabel: name,
      onCard: true,
    ),
  );
}

class _PhoneQueue extends ConsumerWidget {
  const _PhoneQueue(this.recordings, {required this.waiting});

  final List<Recording> recordings;
  final bool waiting;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final muted = Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(color: AppColors.of(context).secondary);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _OfflineBand(),
        StatusBanner(
          sign: Sign.info,
          text: l10n.admin_cleanOnComputer,
          margin: const EdgeInsets.only(bottom: SpacingScale.s12),
        ),
        if (recordings.isEmpty)
          _EmptyQueue(waiting: waiting)
        else ...[
          SectionHeader(
            title: l10n.admin_inQueue,
            trailing: Text(
              l10n.admin_recordingCount(recordings.length),
              style: muted,
            ),
          ),
          const SizedBox(height: _headingGap),
          RowGroup(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
            children: [for (final r in recordings) _QueueRow(r)],
          ),
        ],
      ],
    );
  }
}

class _OfflineBand extends ConsumerWidget {
  const _OfflineBand();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOffline = ref.watch(
      syncNotifierProvider.select((s) => s.connectivityKnown && !s.isOnline),
    );
    if (!isOffline) return const SizedBox.shrink();
    return StatusBanner(
      sign: Sign.offline,
      text: AppLocalizations.of(context).admin_offline,
      margin: const EdgeInsets.only(bottom: SpacingScale.s12),
    );
  }
}

class _EmptyQueue extends StatelessWidget {
  const _EmptyQueue({required this.waiting});

  final bool waiting;

  @override
  Widget build(BuildContext context) => AppTile(
    padding: const EdgeInsets.all(18),
    child: waiting
        ? const StillRows()
        : Text(
            AppLocalizations.of(context).admin_noCleaningRecordings,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.of(context).secondary,
            ),
          ),
  );
}

class _QueueRow extends StatelessWidget {
  const _QueueRow(this.recording);

  final Recording recording;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = recording.title?.trim() ?? '';
    final size = formatSizeAndFormat(
      recording.fileSizeBytes,
      recording.format,
      locale: l10n.localeName,
    );
    return AppRow(
      lead: const AppDisc(tone: DiscTone.onCard, child: BrushSign(Sign.file)),
      title: title.isEmpty ? l10n.common_untitled : title,
      muted: title.isEmpty,
      detail: '${formatLength(recording.durationSeconds)} · $size',
    );
  }
}
