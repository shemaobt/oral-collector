import 'package:flutter/material.dart' show Theme;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_choice.dart';
import '../../../../shared/widgets/pressable.dart';
import '../../../../shared/widgets/still_rows.dart';
import '../../../project/domain/entities/project.dart';
import '../../../project/presentation/notifiers/project_notifier.dart';

class ProjectSwitcherSheet extends ConsumerWidget {
  const ProjectSwitcherSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(projectNotifierProvider);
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
                  ],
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
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          AppLocalizations.of(context).project_switchTitle,
          style: Theme.of(
            context,
          ).textTheme.displayMedium?.copyWith(fontSize: 32),
        ),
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
