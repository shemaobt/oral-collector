// ignore_for_file: only_kit_pieces
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../project/domain/entities/project.dart';

class ProjectSwitcherSheet extends StatelessWidget {
  const ProjectSwitcherSheet({
    super.key,
    required this.projects,
    required this.activeProjectId,
    required this.onProjectSelected,
    required this.colors,
    required this.theme,
  });

  final List<Project> projects;
  final String? activeProjectId;
  final ValueChanged<Project> onProjectSelected;
  final AppColorSet colors;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: SpacingScale.s16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                SpacingScale.s24,
                SpacingScale.s4,
                SpacingScale.s24,
                SpacingScale.s16,
              ),
              child: Text(
                l10n.project_switchTitle,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemCount: projects.length,
                itemBuilder: (context, index) {
                  final project = projects[index];
                  final isActive = project.id == activeProjectId;
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: SpacingScale.s24,
                    ),
                    leading: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: isActive
                            ? colors.accent.withValues(alpha: 0.15)
                            : colors.surfaceAlt,
                        borderRadius: BorderRadius.circular(RadiusScale.r12),
                      ),
                      child: Icon(
                        LucideIcons.folderOpen,
                        size: 20,
                        color: isActive ? colors.accent : colors.secondary,
                      ),
                    ),
                    title: Text(
                      project.name,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: isActive
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                    subtitle: project.languageName != null
                        ? Text(project.languageName!)
                        : null,
                    trailing: isActive
                        ? Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: colors.accent.withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              LucideIcons.check,
                              size: 16,
                              color: colors.accent,
                            ),
                          )
                        : null,
                    onTap: () => onProjectSelected(project),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
