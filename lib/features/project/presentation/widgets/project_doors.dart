import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_tile.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/pressable.dart';

class ProjectDoors extends StatelessWidget {
  const ProjectDoors({
    super.key,
    required this.storytellerCount,
    required this.onStorytellers,
  });

  final int storytellerCount;
  final VoidCallback onStorytellers;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AppTile(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Pressable(
        onTap: onStorytellers,
        child: Container(
          constraints: const BoxConstraints(minHeight: 58),
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Row(
            spacing: 14,
            children: [
              const BrushSign(Sign.people, size: 24),
              Expanded(
                child: Text(
                  AppLocalizations.of(context).storyteller_title,
                  style: text.bodyLarge?.copyWith(fontSize: 17, height: 1.25),
                ),
              ),
              Text(
                '$storytellerCount',
                style: text.bodyMedium?.copyWith(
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
    );
  }
}
