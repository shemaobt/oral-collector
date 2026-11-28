import 'package:flutter/material.dart' show Theme;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_choice.dart';
import '../../../../shared/widgets/app_disc.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/pressable.dart';
import '../../../../shared/widgets/still_rows.dart';
import '../../../auth/data/providers/role_provider.dart';
import '../../../project/domain/entities/project.dart';
import '../../../project/presentation/notifiers/project_notifier.dart';

class ProjectSwitcherSheet extends ConsumerWidget {
  const ProjectSwitcherSheet({
    super.key,
    required this.onViewProject,
    required this.onNewProject,
  });

  final VoidCallback onViewProject;
  final VoidCallback onNewProject;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(projectNotifierProvider);
    final canCreate = ref.watch(canCreateProjectProvider);
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 54),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            const _Title(),
            if (state.projects.isEmpty && state.lastFetched == null)
              const StillRows()
            else
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  children: [
                    for (final project in state.projects)
                      _ProjectRow(
                        project: project,
                        active: project.id == state.activeProject?.id,
                        onTap: () {
                          Navigator.pop(context);
                          ref
                              .read(projectNotifierProvider.notifier)
                              .setActiveProject(project);
                        },
                      ),
                    if (state.activeProject != null)
                      _DoorRow(
                        title: l10n.project_viewProject,
                        hint: l10n.project_viewProjectHint,
                        onTap: () {
                          Navigator.pop(context);
                          onViewProject();
                        },
                      ),
                  ],
                ),
              ),
            if (canCreate)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: AppButton(
                  label: l10n.project_newProject,
                  sign: Sign.plus,
                  tone: HandCutButtonTone.quietOnCard,
                  onPressed: () {
                    Navigator.pop(context);
                    onNewProject();
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    void close() => Navigator.pop(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.project_switchTitle,
              style: Theme.of(
                context,
              ).textTheme.displayMedium?.copyWith(fontSize: 32, height: 1.1),
            ),
          ),
          Semantics(
            button: true,
            label: l10n.common_close,
            onTap: close,
            excludeSemantics: true,
            child: SizedBox.square(
              dimension: 48,
              child: Pressable(
                onTap: close,
                customBorder: const CircleBorder(),
                child: const Center(
                  child: AppDisc(
                    pressable: true,
                    child: BrushSign(Sign.plus, turns: 0.125),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProjectRow extends StatelessWidget {
  const _ProjectRow({
    required this.project,
    required this.active,
    required this.onTap,
  });

  final Project project;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final language = project.languageName;
    return Semantics(
      button: true,
      selected: active,
      inMutuallyExclusiveGroup: true,
      label: language == null ? project.name : '${project.name}, $language',
      onTap: onTap,
      excludeSemantics: true,
      child: Pressable(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 54),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: colors.border)),
          ),
          child: Row(
            spacing: 14,
            children: [
              AppChoice(chosen: active, onChosen: onTap),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 1,
                  children: [
                    Text(
                      project.name,
                      style: text.bodyLarge?.copyWith(
                        fontSize: 17,
                        height: 1.25,
                        fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                    if (language != null)
                      Text(
                        language,
                        style: text.bodySmall?.copyWith(
                          color: colors.secondary,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DoorRow extends StatelessWidget {
  const _DoorRow({
    required this.title,
    required this.hint,
    required this.onTap,
  });

  final String title;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: '$title. $hint',
      onTap: onTap,
      excludeSemantics: true,
      child: Pressable(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 62),
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            spacing: 14,
            children: [
              const BrushSign(Sign.folder, size: 26),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 1,
                  children: [
                    Text(
                      title,
                      style: text.bodyLarge?.copyWith(
                        fontSize: 17,
                        height: 1.25,
                      ),
                    ),
                    Text(
                      hint,
                      style: text.bodySmall?.copyWith(color: colors.secondary),
                    ),
                  ],
                ),
              ),
              BrushSign(Sign.next, size: 14, color: colors.secondary),
            ],
          ),
        ),
      ),
    );
  }
}
