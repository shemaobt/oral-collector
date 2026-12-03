import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/widgets/stat_tile.dart';
import '../../domain/entities/project.dart';
import 'project_still_shapes.dart';

class ProjectNumbers extends StatelessWidget {
  const ProjectNumbers({
    super.key,
    required this.project,
    required this.withoutRecord,
    required this.onIncomplete,
    this.waiting = false,
  });

  final Project project;

  /// Distinct recordings with a gap, never the sum of `reviewFlagCounts`
  /// (a recording missing two fields is under two codes). Null if stats failed.
  final int? withoutRecord;
  final VoidCallback onIncomplete;
  final bool waiting;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final incomplete = withoutRecord;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Expanded(
            flex: 100,
            child: StatTile(
              value: '${project.recordingCount}',
              label: l10n.projectPage_recordings,
              semanticLabel: '${project.recordingCount}',
            ),
          ),
          Expanded(
            flex: 145,
            child: StatTile(
              value: formatHoursMinutes(project.totalDurationSeconds),
              label: l10n.projectPage_hoursRecorded,
              semanticLabel: spokenHoursMinutes(
                l10n,
                project.totalDurationSeconds,
              ),
            ),
          ),
          if (incomplete != null)
            Expanded(
              flex: 100,
              child: StatTile(
                value: '$incomplete',
                label: l10n.projectPage_incomplete,
                hot: incomplete > 0,
                opens: true,
                onTap: onIncomplete,
                semanticLabel: l10n.projectPage_incompleteSpoken(incomplete),
              ),
            )
          else if (waiting)
            const Expanded(flex: 100, child: ProjectStillNumber()),
        ],
      ),
    );
  }
}
