// ignore_for_file: only_kit_pieces
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../core/router/navigation.dart';
import '../../../core/router/tab_visits.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens.dart';
import '../../../shared/preview_helpers.dart';
import '../../../shared/widgets/app_shell.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_notice.dart';
import '../../../shared/widgets/screen_header.dart';
import '../../../shared/widgets/sync_status_indicator.dart';
import '../../auth/data/providers/role_provider.dart';
import '../../sync/presentation/notifiers/sync_notifier.dart';
import 'create_project_dialog.dart';
import 'notifiers/project_notifier.dart';
import 'notifiers/project_state.dart';
import 'widgets/create_project_fab.dart';
import 'widgets/project_card.dart';

@Preview(name: 'Projects Screen', wrapper: previewWrapper)
Widget projectsScreenPreview() => const ProjectsScreen();

class ProjectsScreen extends ConsumerStatefulWidget {
  const ProjectsScreen({super.key});

  @override
  ConsumerState<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends ConsumerState<ProjectsScreen>
    with RefreshOnReturn {
  @override
  ShellTab get tab => ShellTab.projects;

  @override
  void refreshOnReturn() => _fetchRemoteData();

  @override
  void initState() {
    super.initState();
    Future.microtask(_fetchRemoteData);
  }

  Future<void> _fetchRemoteData() async {
    if (!ref.read(syncNotifierProvider).isOnline) return;
    if (!mounted) return;
    await ref.read(projectNotifierProvider.notifier).fetchProjects();
    if (!mounted) return;
    final projects = ref.read(projectNotifierProvider).projects;
    if (projects.isNotEmpty) {
      await ref
          .read(roleNotifierProvider.notifier)
          .fetchRolesForProjects(projects.map((p) => p.id).toList());
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(projectNotifierProvider);
    ref.watch(roleNotifierProvider);
    final roleNotifier = ref.read(roleNotifierProvider.notifier);
    final colors = AppColors.of(context);

    ref.listen(syncNotifierProvider.select((s) => s.isOnline), (prev, next) {
      if (next && prev == false) _fetchRemoteData();
    });

    ref.listen<ProjectState>(projectNotifierProvider, (previous, next) {
      if (next.error != null && previous?.error != next.error) {
        showErrorNotice(context, next.error!);
      }
    });

    final l10n = AppLocalizations.of(context);
    final canCreate = ref.read(canCreateProjectProvider);
    final fabOffset = AppShell.fabBottomOffset(context);

    return Scaffold(
      appBar: ScreenHeader(
        title: l10n.project_projects,
        actions: const [SyncStatusIndicator()],
      ),
      floatingActionButton: canCreate
          ? Padding(
              padding: EdgeInsets.only(bottom: fabOffset - 70),
              child: CreateProjectFab(
                colors: colors,
                onTap: () => _showCreateProjectDialog(),
              ),
            )
          : null,
      body: _buildBody(state, roleNotifier, colors),
    );
  }

  Widget _buildBody(
    ProjectState state,
    RoleNotifier roleNotifier,
    AppColorSet colors,
  ) {
    if (state.isLoading && state.projects.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.projects.isEmpty) {
      final l10n = AppLocalizations.of(context);
      return EmptyState(
        icon: LucideIcons.folderPlus,
        title: l10n.project_noProjectsTitle,
        description: l10n.project_noProjectsSubtitle,
      );
    }

    final activeId = state.activeProject?.id;

    return RefreshIndicator(
      onRefresh: _fetchRemoteData,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isTablet = constraints.maxWidth >= 500;

          if (isTablet) {
            return GridView.builder(
              padding: EdgeInsets.fromLTRB(
                SpacingScale.s20,
                SpacingScale.s20,
                SpacingScale.s20,
                AppShell.scrollPaddingFor(context),
              ),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 340,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.6,
              ),
              itemCount: state.projects.length,
              itemBuilder: (context, index) {
                final project = state.projects[index];
                return ProjectCard(
                  project: project,
                  isActive: project.id == activeId,
                  onTap: () => openScreen<void>(
                    context,
                    ref,
                    '/project/${project.id}/settings',
                  ),
                );
              },
            );
          }

          return ListView.builder(
            padding: EdgeInsets.fromLTRB(
              SpacingScale.s20,
              SpacingScale.s12,
              SpacingScale.s20,
              AppShell.scrollPaddingFor(context),
            ),
            itemCount: state.projects.length,
            itemBuilder: (context, index) {
              final project = state.projects[index];
              return ProjectCard(
                project: project,
                isActive: project.id == activeId,
                onTap: () => openScreen<void>(
                  context,
                  ref,
                  '/project/${project.id}/settings',
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _showCreateProjectDialog() async {
    final created = await showCreateProjectSheet(context);
    if (created == true && mounted) {
      unawaited(ref.read(projectNotifierProvider.notifier).fetchProjects());
    }
  }
}
