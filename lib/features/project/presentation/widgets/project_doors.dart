import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_row.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/pressable.dart';
import '../../../../shared/widgets/row_group.dart';

class ProjectDoors extends StatelessWidget {
  const ProjectDoors({
    super.key,
    required this.storytellerCount,
    required this.onStorytellers,
    required this.onHours,
  });

  final int? storytellerCount;
  final VoidCallback onStorytellers;
  final VoidCallback onHours;

  @override
  Widget build(BuildContext context) {
    return RowGroup(
      children: [
        Pressable(
          onTap: onStorytellers,
          child: AppRow(
            kind: AppRowKind.setting,
            title: AppLocalizations.of(context).storyteller_title,
            lead: const BrushSign(Sign.people, size: 24),
            state: Row(
              spacing: 8,
              children: [
                Text(
                  '${storytellerCount ?? '—'}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                BrushSign(
                  Sign.next,
                  size: 14,
                  color: AppColors.of(context).secondary,
                ),
              ],
            ),
          ),
        ),
        Pressable(
          onTap: onHours,
          child: AppRow(
            kind: AppRowKind.setting,
            title: AppLocalizations.of(context).projectHours_title,
            lead: const BrushSign(Sign.clock, size: 24),
            state: BrushSign(
              Sign.next,
              size: 14,
              color: AppColors.of(context).secondary,
            ),
          ),
        ),
      ],
    );
  }
}
