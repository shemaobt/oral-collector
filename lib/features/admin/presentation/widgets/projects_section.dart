import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_disc.dart';
import '../../../../shared/widgets/app_table.dart';
import '../../../../shared/widgets/app_tile.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/row_group.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../../shared/widgets/still_rows.dart';
import '../../../project/domain/entities/project.dart';

const double _headingGap = 6;
const double _rowHeight = 76;
const double _signGap = 14;
const double _lineGap = 2;
const _dash = '—';

class ProjectsSection extends StatelessWidget {
  const ProjectsSection({
    super.key,
    required this.projects,
    this.waiting = false,
    this.unknown = false,
    this.failed = false,
    this.wide = false,
    this.onRetry,
  });

  final List<Project> projects;
  final bool waiting;
  final bool unknown;
  final bool failed;
  final bool wide;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final kept = switch (projects) {
      _ when waiting => const AppTile(
        padding: EdgeInsets.all(18),
        child: StillRows(),
      ),
      [] when failed && onRetry != null => _NoProjects(
        l10n.admin_projectsNotLoadedWeb,
        onRetry: onRetry,
      ),
      [] when failed => _NoProjects(l10n.admin_projectsNotLoaded),
      [] when unknown => const SizedBox.shrink(),
      [] => _NoProjects(l10n.admin_noProjects),
      _ when wide => _ProjectsTable(projects),
      _ => null,
    };
    if (wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _headingGap,
        children: [
          SectionHeader(title: l10n.admin_projects),
          ?kept,
        ],
      );
    }
    if (kept != null) return kept;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: l10n.admin_allProjects,
          trailing: Text(
            l10n.admin_projectCount(projects.length),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.of(context).secondary,
            ),
          ),
        ),
        const SizedBox(height: _headingGap),
        RowGroup(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          children: [for (final p in projects) _ProjectRow(p)],
        ),
      ],
    );
  }
}

class _NoProjects extends StatelessWidget {
  const _NoProjects(this.words, {this.onRetry});

  final String words;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: AppTile(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: SpacingScale.s12,
        children: [
          Text(
            words,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.of(context).secondary,
            ),
          ),
          if (onRetry != null)
            AppButton(
              label: AppLocalizations.of(context).common_retry,
              sign: Sign.again,
              tone: HandCutButtonTone.quietOnCard,
              size: HandCutButtonSize.small,
              onPressed: onRetry,
            ),
        ],
      ),
    ),
  );
}

class _ProjectsTable extends StatelessWidget {
  const _ProjectsTable(this.projects);

  final List<Project> projects;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final text = Theme.of(context).textTheme;
    final muted = AppColors.of(context).secondary;
    final body = text.bodyLarge?.copyWith(fontSize: 15);
    final name = body?.copyWith(fontWeight: FontWeight.w600);
    Text cell(String value, [TextStyle? style]) =>
        Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: style);
    return AppTable.plain(
      columns: [
        AppTableColumn.share(l10n.admin_projectColumn, 16),
        AppTableColumn.share(l10n.admin_projectLanguage, 12),
        AppTableColumn.share(
          l10n.admin_projectMembers,
          8,
          end: true,
          fits: true,
        ),
        AppTableColumn.share(
          l10n.admin_projectRecordings,
          9,
          end: true,
          fits: true,
        ),
        AppTableColumn.share(
          l10n.admin_projectDuration,
          10,
          end: true,
          fits: true,
        ),
        AppTableColumn.share(l10n.admin_projectCreated, 10, fits: true),
      ],
      rows: [
        for (final p in projects)
          AppTableRow(
            cells: [
              cell(p.name, name),
              cell(
                p.languageName ?? _dash,
                p.languageName == null ? body?.copyWith(color: muted) : body,
              ),
              cell('${p.memberCount}', body),
              cell('${p.recordingCount}', body),
              cell(formatHoursMinutes(p.totalDurationSeconds), body),
              cell(switch (p.createdAt) {
                final created? => formatDayMonthYear(created.toLocal(), locale),
                null => _dash,
              }, body),
            ],
          ),
      ],
    );
  }
}

class _ProjectRow extends StatelessWidget {
  const _ProjectRow(this.project);

  final Project project;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(
      color: AppColors.of(context).secondary,
    );
    final members = l10n.admin_memberCount(project.memberCount);
    final recordings = project.recordingCount == 0
        ? l10n.admin_noRecordings
        : l10n.admin_recordingCount(project.recordingCount);
    final counts = '$members · $recordings';
    final seconds = project.totalDurationSeconds;
    final timed = project.recordingCount > 0;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _rowHeight),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: SpacingScale.s8),
        child: Row(
          spacing: _signGap,
          children: [
            const AppDisc(tone: DiscTone.onCard, child: BrushSign(Sign.folder)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                spacing: _lineGap,
                children: [
                  Text(project.name, style: text.bodyLarge),
                  Text(
                    project.languageName ?? l10n.admin_unknownLanguage,
                    style: muted,
                  ),
                  Text(
                    timed ? '$counts · ${formatHoursMinutes(seconds)}' : counts,
                    semanticsLabel: timed
                        ? '$counts · ${spokenHoursMinutes(l10n, seconds)}'
                        : null,
                    style: muted,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
