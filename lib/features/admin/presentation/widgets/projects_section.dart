// ignore_for_file: only_kit_pieces
import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/widgets/app_disc.dart';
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

class ProjectsSection extends StatelessWidget {
  const ProjectsSection({
    super.key,
    required this.projects,
    this.waiting = false,
  });

  final List<Project> projects;
  final bool waiting;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (waiting) {
      return const AppTile(padding: EdgeInsets.all(18), child: StillRows());
    }
    if (projects.isEmpty) {
      return SizedBox(
        width: double.infinity,
        child: AppTile(
          padding: const EdgeInsets.all(18),
          child: Text(
            l10n.admin_noProjects,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.of(context).secondary,
            ),
          ),
        ),
      );
    }

    final isWide = MediaQuery.of(context).size.width >= 800;

    if (isWide) {
      return Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(RadiusScale.r16),
        ),
        clipBehavior: Clip.antiAlias,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: [
              DataColumn(label: Text(l10n.admin_projectName)),
              DataColumn(label: Text(l10n.admin_projectLanguage)),
              DataColumn(label: Text(l10n.admin_projectMembers), numeric: true),
              DataColumn(
                label: Text(l10n.admin_projectRecordings),
                numeric: true,
              ),
              DataColumn(label: Text(l10n.admin_projectDuration)),
              DataColumn(label: Text(l10n.admin_projectCreated)),
            ],
            rows: projects.map((p) {
              return DataRow(
                cells: [
                  DataCell(
                    Text(
                      p.name,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  DataCell(Text(p.languageName ?? '\u2014')),
                  DataCell(Text('${p.memberCount}')),
                  DataCell(Text('${p.recordingCount}')),
                  DataCell(Text(formatDurationCompact(p.totalDurationSeconds))),
                  DataCell(Text(formatDateISO(p.createdAt))),
                ],
              );
            }).toList(),
          ),
        ),
      );
    }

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
