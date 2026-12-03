// ignore_for_file: only_kit_pieces
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../core/router/navigation.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_question.dart';
import '../../../shared/widgets/brush_sign.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_notice.dart';
import '../../../shared/widgets/invite_dialog.dart';
import '../../../shared/widgets/quick_notice.dart';
import '../../../shared/widgets/round_button.dart';
import '../../auth/data/providers/role_provider.dart';
import '../../recording/presentation/notifiers/recordings_list_notifier.dart';
import '../../recording/presentation/notifiers/recordings_list_state.dart';
import '../../sync/presentation/notifiers/sync_notifier.dart';
import '../data/providers.dart';
import '../domain/entities/project.dart';
import '../domain/entities/project_member.dart';
import '../domain/entities/project_stats.dart';
import 'notifiers/member_notifier.dart';
import 'notifiers/project_notifier.dart';
import 'open_with_project_active.dart';
import 'widgets/edit_project_sheet.dart';
import 'widgets/member_list.dart';
import 'widgets/project_doors.dart';
import 'widgets/project_numbers.dart';
import 'widgets/project_page_head.dart';

class ProjectSettingsScreen extends ConsumerStatefulWidget {
  const ProjectSettingsScreen({super.key, required this.projectId});

  final String projectId;

  @override
  ConsumerState<ProjectSettingsScreen> createState() =>
      _ProjectSettingsScreenState();
}

class _ProjectSettingsScreenState extends ConsumerState<ProjectSettingsScreen> {
  Project? _project;

  /// Kept apart from [_project] because the review-flag counters have no home
  /// on a [Project] and stay null when the best-effort stats fetch fails.
  ProjectStats? _stats;

  bool get _isManager => ref
      .read(roleNotifierProvider.notifier)
      .canManageProject(widget.projectId);

  @override
  void initState() {
    super.initState();
    Future.microtask(_fetchAll);
  }

  void _fetchAll() {
    if (!ref.read(syncNotifierProvider).isOnline) return;
    _loadProject();
    ref
        .read(roleNotifierProvider.notifier)
        .fetchRoleForProject(widget.projectId)
        .then((_) {
          if (!mounted) return;
          ref
              .read(memberNotifierProvider.notifier)
              .fetchMembers(widget.projectId);
        });
  }

  Future<void> _loadProject() async {
    final repo = ref.read(projectRepositoryProvider);
    try {
      final project = await repo.getProject(widget.projectId);
      if (!mounted) return;

      // Stats are best-effort: a stats failure falls back to the project's own
      // counts instead of failing the whole screen load.
      ProjectStats? stats;
      try {
        stats = await repo.getProjectStats(widget.projectId);
      } on Exception {
        stats = null;
      }
      if (!mounted) return;

      final recordingCount = stats?.totalRecordings ?? project.recordingCount;
      final totalDuration =
          stats?.totalDurationSeconds ?? project.totalDurationSeconds;
      final storytellerCount =
          stats?.totalStorytellers ?? project.storytellerCount;

      final languages = ref.read(projectNotifierProvider).languages;
      final lang = languages
          .where((l) => l.id == project.languageId)
          .firstOrNull;

      final enriched = Project(
        id: project.id,
        name: project.name,
        languageId: project.languageId,
        languageName: lang?.name ?? project.languageName,
        languageCode: lang?.code ?? project.languageCode,
        description: project.description,
        memberCount: project.memberCount,
        recordingCount: recordingCount,
        totalDurationSeconds: totalDuration,
        storytellerCount: storytellerCount,
        createdAt: project.createdAt,
      );

      setState(() {
        _project = enriched;
        _stats = stats;
      });
    } on Exception catch (e) {
      if (!mounted) return;
      showErrorNotice(context, e);
    }
  }

  Future<void> _confirmRemoveMember(ProjectMember member) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAppDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.projectSettings_removeMember),
        content: Text(
          l10n.projectSettings_removeMemberConfirm(
            member.displayName ?? member.email,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.common_cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.of(context).error,
              foregroundColor: AppColors.white,
            ),
            child: Text(l10n.common_remove),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final success = await ref
        .read(memberNotifierProvider.notifier)
        .removeMember(widget.projectId, member.userId);

    if (!mounted) return;

    if (success) {
      showQuickNotice(context, l10n.projectSettings_memberRemoved);
    } else {
      final error = ref.read(memberNotifierProvider).error;
      showErrorNotice(
        context,
        error ?? l10n.projectSettings_memberRemoveFailed,
      );
    }
  }

  void _showEveryMissing() {
    final list = ref.read(recordingsListNotifierProvider.notifier);
    unawaited(list.setView(RecordingsView.missing, refresh: false));
    unawaited(list.clearAllFilters(clearSearch: true));
  }

  Future<void> _showInviteDialog() async {
    final result = await showAppDialog<bool>(
      context: context,
      builder: (_) => InviteDialog(projectId: widget.projectId),
    );

    if (result == true && mounted) {
      showQuickNotice(
        context,
        AppLocalizations.of(context).projectSettings_inviteSent,
      );
      unawaited(
        ref
            .read(memberNotifierProvider.notifier)
            .fetchMembers(widget.projectId),
      );
    }
  }

  void _edit() {
    unawaited(
      showEditProjectSheet(
        context,
        project: _project!,
        onSaved: (name, description) {
          if (!mounted) return;
          setState(
            () => _project = _project!.withDetails(
              name: name,
              description: description,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final syncState = ref.watch(syncNotifierProvider);
    final l10n = AppLocalizations.of(context);

    ref.listen(syncNotifierProvider.select((s) => s.isOnline), (prev, next) {
      if (next && prev == false) _fetchAll();
    });

    if (_project == null) {
      final isOffline = !syncState.isOnline;
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(LucideIcons.arrowLeft),
            onPressed: () => popOrGo(context, '/home'),
          ),
          title: Text(l10n.projectSettings_title),
        ),
        body: isOffline
            ? EmptyState(
                icon: LucideIcons.wifiOff,
                title: l10n.projectSettings_offlineTitle,
                description: l10n.projectSettings_offlineDescription,
              )
            : const Center(child: CircularProgressIndicator()),
      );
    }

    final teamColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.projectSettings_team,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
              ),
            ),
            if (_isManager)
              TextButton.icon(
                onPressed: _showInviteDialog,
                icon: const Icon(LucideIcons.userPlus, size: 15),
                label: Text(l10n.common_invite),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: SpacingScale.s12,
                    vertical: SpacingScale.s8,
                  ),
                  textStyle: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: SpacingScale.s8),
        MemberList(
          projectId: widget.projectId,
          onRemove: _isManager ? _confirmRemoveMember : null,
        ),
      ],
    );

    final project = _project!;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, SpacingScale.s48),
          children: [
            Padding(
              padding: const EdgeInsets.all(4),
              child: SizedBox(
                height: 48,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: RoundButton.sign(
                    sign: Sign.back,
                    semanticLabel: MaterialLocalizations.of(
                      context,
                    ).backButtonTooltip,
                    onPressed: () => popOrGo(context, '/home'),
                    size: RoundButtonSize.small,
                    tone: RoundButtonTone.resting,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            ProjectPageHead(project: project),
            if (_isManager) ...[
              const SizedBox(height: SpacingScale.s4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: AppButton(
                    label: l10n.projectSettings_edit,
                    sign: Sign.pencil,
                    tone: HandCutButtonTone.quiet,
                    size: HandCutButtonSize.small,
                    onPressed: _edit,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 18),
            ProjectNumbers(
              project: project,
              withoutRecord: _stats?.recordingsWithReviewFlags,
              onIncomplete: () => unawaited(
                openWithProjectActive(
                  context,
                  ref,
                  project,
                  '/recordings?view=missing',
                  backTo: '/project/${project.id}/settings',
                  beforeOpen: _showEveryMissing,
                ),
              ),
            ),
            const SizedBox(height: 18),
            ProjectDoors(
              storytellerCount: project.storytellerCount,
              onStorytellers: () => openScreen<void>(
                context,
                ref,
                '/project/${widget.projectId}/storytellers',
              ),
            ),
            const SizedBox(height: SpacingScale.s28),
            teamColumn,
          ],
        ),
      ),
    );
  }
}
