import 'dart:async';

import 'package:flutter/material.dart' show Theme;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/router/navigation.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_choice.dart';
import '../../../../shared/widgets/app_rule.dart';
import '../../../../shared/widgets/app_sheet.dart';
import '../../../../shared/widgets/app_window.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/pressable.dart';
import '../../../../shared/widgets/round_button.dart';
import '../../../../shared/widgets/still_rows.dart';
import '../../../auth/data/providers/role_provider.dart';
import '../../../project/domain/entities/project.dart';
import '../../../project/presentation/create_project_dialog.dart';
import '../../../project/presentation/notifiers/project_notifier.dart';
import '../../../recording/presentation/widgets/finish_recording_first.dart';
import '../../../sync/presentation/notifiers/sync_notifier.dart';

Future<void> createProjectAndRefresh(
  BuildContext context,
  WidgetRef ref,
) async {
  final created = await showCreateProjectSheet(context);
  if (created == true && context.mounted) {
    unawaited(ref.read(projectNotifierProvider.notifier).fetchProjects());
  }
}

void showProjectSwitcher(BuildContext context, WidgetRef ref) {
  showAppSheet(
    context: context,
    scrollable: false,
    constraints: const BoxConstraints(maxWidth: 600),
    builder: (_) => ProjectSwitcherSheet(
      onNewProject: () => unawaited(createProjectAndRefresh(context, ref)),
    ),
  );
}

class ProjectSwitcherSheet extends ConsumerStatefulWidget {
  const ProjectSwitcherSheet({super.key, required this.onNewProject});

  final VoidCallback onNewProject;

  @override
  ConsumerState<ProjectSwitcherSheet> createState() =>
      _ProjectSwitcherSheetState();
}

class _ProjectSwitcherSheetState extends ConsumerState<ProjectSwitcherSheet> {
  var _asking = false;

  @override
  void initState() {
    super.initState();
    if (ref.read(syncNotifierProvider).isOnline) {
      _asking = true;
      Future.microtask(_askServer);
    }
    final projects = ref.read(projectNotifierProvider).projects;
    unawaited(
      ref.read(roleNotifierProvider.notifier).fetchRolesForProjects([
        for (final project in projects) project.id,
      ]),
    );
  }

  Future<void> _askServer() async {
    await ref.read(projectNotifierProvider.notifier).fetchProjects();
    if (mounted) setState(() => _asking = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(projectNotifierProvider);
    final offline = ref.watch(
      syncNotifierProvider.select((s) => s.connectivityKnown && !s.isOnline),
    );
    final answered = state.lastFetched != null;
    final running = _asking || state.isLoading;
    final failed =
        !running &&
        !answered &&
        state.cacheRead &&
        (state.error != null || offline);
    final canCreate = ref.watch(canCreateProjectProvider);
    final active = state.activeProject;
    final window = AppWindow.contains(context);
    return SafeArea(
      top: false,
      minimum: EdgeInsets.only(bottom: window ? 0 : 54),
      child: Padding(
        padding: window
            ? EdgeInsets.zero
            : const EdgeInsets.fromLTRB(
                SpacingScale.s20,
                SpacingScale.s24,
                SpacingScale.s20,
                0,
              ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            const _Title(),
            if (state.projects.isEmpty && failed)
              _Words(title: l10n.home_loadFailed)
            else if (state.projects.isEmpty && (running || !answered))
              const StillRows()
            else if (state.projects.isEmpty)
              _Words(
                title: l10n.home_noProject,
                description: canCreate
                    ? l10n.home_noProjectCreateOrAsk
                    : l10n.home_noProjectAskInvite,
              )
            else
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  children: [
                    for (final project in state.projects)
                      _ProjectRow(
                        project: project,
                        active: project.id == active?.id,
                        onTap: () {
                          Navigator.pop(context);
                          if (refusedWhileRecording(context, ref)) return;
                          ref
                              .read(projectNotifierProvider.notifier)
                              .setActiveProject(project);
                        },
                      ),
                    if (active != null)
                      _DoorRow(
                        title: l10n.project_viewProject,
                        hint: l10n.project_viewProjectHint,
                        onTap: () {
                          Navigator.pop(context);
                          openScreen<void>(
                            context,
                            ref,
                            '/project/${active.id}/settings',
                          );
                        },
                      ),
                    if (active != null) const AppRule(),
                  ],
                ),
              ),
            if (canCreate)
              Padding(
                padding: const EdgeInsets.only(top: SpacingScale.s4),
                child: AppButton(
                  label: l10n.project_newProject,
                  sign: Sign.plus,
                  tone: HandCutButtonTone.quietOnCard,
                  onPressed: () {
                    Navigator.pop(context);
                    if (refusedWhileRecording(context, ref)) return;
                    widget.onNewProject();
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
          RoundButton.sign(
            sign: Sign.plus,
            size: RoundButtonSize.small,
            turns: 0.125,
            tone: RoundButtonTone.onCard,
            semanticLabel: l10n.common_close,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}

class _Words extends StatelessWidget {
  const _Words({required this.title, this.description});

  final String title;
  final String? description;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 1,
      children: [
        Text(
          title,
          style: text.bodyLarge?.copyWith(fontSize: 17, height: 1.25),
        ),
        if (description case final description?)
          Text(
            description,
            style: text.bodySmall?.copyWith(color: colors.secondary),
          ),
      ],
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
        child: Column(
          children: [
            Container(
              constraints: const BoxConstraints(minHeight: 53),
              padding: const EdgeInsets.symmetric(vertical: SpacingScale.s8),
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
                            fontWeight: active
                                ? FontWeight.w600
                                : FontWeight.w500,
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
            const AppRule(),
          ],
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
          padding: const EdgeInsets.symmetric(vertical: SpacingScale.s8),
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
