import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/widgets/stat_tile.dart';
import '../../domain/entities/project.dart';
import 'project_still_shapes.dart';

const _dash = '—';

class ProjectNumbers extends StatelessWidget {
  const ProjectNumbers({
    super.key,
    required this.project,
    required this.withoutRecord,
    required this.onIncomplete,
    this.waiting = false,
    this.unknown = false,
    this.wide = false,
  });

  final Project project;

  /// Distinct recordings with a gap, never the sum of `reviewFlagCounts`
  /// (a recording missing two fields is under two codes). Null if stats failed.
  final int? withoutRecord;
  final VoidCallback onIncomplete;
  final bool waiting;
  final bool unknown;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final incomplete = unknown ? null : withoutRecord;
    final padding = wide
        ? const EdgeInsets.symmetric(horizontal: 16, vertical: 14)
        : null;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: wide ? 12 : 10,
        children: [
          Expanded(
            flex: 100,
            child: StatTile(
              padding: padding,
              value: unknown ? _dash : '${project.recordingCount}',
              label: l10n.projectPage_recordings,
              semanticLabel: unknown ? null : '${project.recordingCount}',
            ),
          ),
          Expanded(
            flex: wide ? 130 : 145,
            child: StatTile(
              padding: padding,
              value: unknown
                  ? _dash
                  : formatHoursMinutes(project.totalDurationSeconds),
              label: l10n.projectPage_hoursRecorded,
              semanticLabel: unknown
                  ? null
                  : spokenHoursMinutes(l10n, project.totalDurationSeconds),
            ),
          ),
          if (incomplete != null)
            Expanded(
              flex: 100,
              child: StatTile(
                padding: wide
                    ? const EdgeInsetsDirectional.fromSTEB(16, 14, 10, 14)
                    : null,
                value: '$incomplete',
                oneLine: wide,
                label: l10n.projectPage_incomplete,
                hot: incomplete > 0,
                opens: true,
                onTap: onIncomplete,
                semanticLabel: l10n.projectPage_incompleteSpoken(incomplete),
              ),
            )
          else if (waiting)
            const Expanded(flex: 100, child: ProjectStillNumber())
          else if (unknown)
            Expanded(
              flex: 100,
              child: StatTile(
                padding: padding,
                value: _dash,
                label: l10n.projectPage_incomplete,
              ),
            ),
        ],
      ),
    );
  }
}
