// ignore_for_file: only_kit_pieces
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/widgets/app_disc.dart';
import '../../../../shared/widgets/app_row.dart';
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
import 'admin_mini_stat.dart';

const double _headingGap = 6;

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
  bool _isCleaning = false;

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
    setState(() {
      if (_selectedIds.length == widget.recordings.length) {
        _selectedIds.clear();
      } else {
        _selectedIds
          ..clear()
          ..addAll(widget.recordings.map((r) => r.id));
      }
    });
  }

  Future<void> _cleanSingle(String recordingId) async {
    final success = await ref
        .read(adminNotifierProvider.notifier)
        .triggerClean(recordingId);
    if (mounted) {
      final l10n = AppLocalizations.of(context);
      showQuickNotice(
        context,
        success ? l10n.admin_cleaningTriggered : l10n.admin_cleaningFailed,
        tone: success ? QuickNoticeTone.calm : QuickNoticeTone.failed,
      );
    }
    _selectedIds.remove(recordingId);
  }

  Future<void> _cleanSelected() async {
    if (_selectedIds.isEmpty) return;

    setState(() => _isCleaning = true);
    final ids = _selectedIds.toList();
    final count = await ref
        .read(adminNotifierProvider.notifier)
        .triggerBatchClean(ids);

    if (mounted) {
      showQuickNotice(
        context,
        AppLocalizations.of(context).admin_cleaningPartial(count, ids.length),
        tone: count > 0 ? QuickNoticeTone.calm : QuickNoticeTone.failed,
      );
      setState(() {
        _isCleaning = false;
        _selectedIds.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!ref.watch(isWebPlatformProvider)) {
      return _PhoneQueue(widget.recordings, waiting: widget.waiting);
    }
    final colors = AppColors.of(context);
    final l10n = AppLocalizations.of(context);
    final isWide = MediaQuery.of(context).size.width >= 800;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.admin_cleaningQueue,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            if (_selectedIds.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(right: SpacingScale.s8),
                child: FilledButton.icon(
                  onPressed: _isCleaning ? null : _cleanSelected,
                  icon: _isCleaning
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.white,
                          ),
                        )
                      : const Icon(LucideIcons.sparkles, size: 18),
                  label: Text(l10n.admin_cleanSelected(_selectedIds.length)),
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.primary,
                    minimumSize: const Size(0, 48),
                  ),
                ),
              ),
            IconButton(
              icon: const Icon(LucideIcons.refreshCw, size: 20),
              onPressed: () => ref
                  .read(adminNotifierProvider.notifier)
                  .refreshCleaningQueue(),
              tooltip: l10n.admin_refreshCleaning,
            ),
          ],
        ),
        const SizedBox(height: SpacingScale.s8),

        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(RadiusScale.r12),
          ),
          color: colors.info.withValues(alpha: 0.1),
          elevation: 0,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: SpacingScale.s12,
              vertical: SpacingScale.s8,
            ),
            child: Row(
              children: [
                Icon(LucideIcons.monitor, size: 16, color: colors.info),
                const SizedBox(width: SpacingScale.s8),
                Expanded(
                  child: Text(
                    l10n.admin_cleaningWebOnly,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: colors.info),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: SpacingScale.s12),

        if (widget.recordings.isEmpty)
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(RadiusScale.r16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(SpacingScale.s24),
              child: Center(child: Text(l10n.admin_noCleaningRecordings)),
            ),
          )
        else if (isWide)
          _buildDesktopTable()
        else
          _buildMobileList(),
      ],
    );
  }

  Widget _buildDesktopTable() {
    final colors = AppColors.of(context);
    final l10n = AppLocalizations.of(context);
    final allSelected =
        _selectedIds.length == widget.recordings.length &&
        widget.recordings.isNotEmpty;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(RadiusScale.r16),
      ),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: [
            DataColumn(
              label: Checkbox(
                value: allSelected,
                onChanged: (_) => _toggleSelectAll(),
                activeColor: colors.primary,
              ),
            ),
            DataColumn(label: Text(l10n.admin_cleaningTitle)),
            DataColumn(label: Text(l10n.admin_cleaningDuration)),
            DataColumn(label: Text(l10n.admin_cleaningSize)),
            DataColumn(label: Text(l10n.admin_cleaningFormat)),
            DataColumn(label: Text(l10n.admin_cleaningRecorded)),
            DataColumn(label: Text(l10n.admin_cleaningActions)),
          ],
          rows: widget.recordings.map((recording) {
            final isSelected = _selectedIds.contains(recording.id);
            return DataRow(
              selected: isSelected,
              cells: [
                DataCell(
                  Checkbox(
                    value: isSelected,
                    onChanged: (_) => _toggleSelection(recording.id),
                    activeColor: colors.primary,
                  ),
                ),
                DataCell(
                  Text(
                    recording.title ?? l10n.common_untitled,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                DataCell(
                  Text(formatDurationCompact(recording.durationSeconds)),
                ),
                DataCell(
                  Text(
                    formatFileSize(
                      recording.fileSizeBytes,
                      locale: l10n.localeName,
                    ),
                  ),
                ),
                DataCell(Text(recording.format.toUpperCase())),
                DataCell(Text(formatDateISO(recording.createdAt))),
                DataCell(
                  FilledButton.tonal(
                    onPressed: () => _cleanSingle(recording.id),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 36),
                      padding: const EdgeInsets.symmetric(
                        horizontal: SpacingScale.s12,
                      ),
                    ),
                    child: Text(AppLocalizations.of(context).admin_clean),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildMobileList() {
    final colors = AppColors.of(context);
    final l10n = AppLocalizations.of(context);
    final allSelected =
        _selectedIds.length == widget.recordings.length &&
        widget.recordings.isNotEmpty;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: SpacingScale.s8),
          child: Row(
            children: [
              Checkbox(
                value: allSelected,
                onChanged: (_) => _toggleSelectAll(),
                activeColor: colors.primary,
              ),
              Text(
                allSelected ? l10n.admin_deselectAll : l10n.admin_selectAll,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        ...widget.recordings.map((recording) {
          final isSelected = _selectedIds.contains(recording.id);
          return Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(RadiusScale.r16),
            ),
            margin: const EdgeInsets.only(bottom: SpacingScale.s8),
            child: Padding(
              padding: const EdgeInsets.all(SpacingScale.s12),
              child: Row(
                children: [
                  Checkbox(
                    value: isSelected,
                    onChanged: (_) => _toggleSelection(recording.id),
                    activeColor: colors.primary,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          recording.title ?? l10n.common_untitled,
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: SpacingScale.s4),
                        Row(
                          children: [
                            AdminMiniStat(
                              icon: LucideIcons.clock,
                              value: formatDurationCompact(
                                recording.durationSeconds,
                              ),
                            ),
                            const SizedBox(width: SpacingScale.s12),
                            AdminMiniStat(
                              icon: LucideIcons.hardDrive,
                              value: formatFileSize(
                                recording.fileSizeBytes,
                                locale: l10n.localeName,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  FilledButton.tonal(
                    onPressed: () => _cleanSingle(recording.id),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(
                        horizontal: SpacingScale.s12,
                      ),
                    ),
                    child: Text(AppLocalizations.of(context).admin_clean),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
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
    final isOffline = ref.watch(
      syncNotifierProvider.select((s) => s.connectivityKnown && !s.isOnline),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isOffline)
          StatusBanner(
            sign: Sign.offline,
            text: l10n.admin_offline,
            margin: const EdgeInsets.only(bottom: SpacingScale.s12),
          ),
        StatusBanner(
          sign: Sign.info,
          text: l10n.admin_cleanOnComputer,
          margin: const EdgeInsets.only(bottom: SpacingScale.s12),
        ),
        if (recordings.isEmpty)
          AppTile(
            padding: const EdgeInsets.all(18),
            child: waiting
                ? const StillRows()
                : Text(
                    l10n.admin_noCleaningRecordings,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.of(context).secondary,
                    ),
                  ),
          )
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
