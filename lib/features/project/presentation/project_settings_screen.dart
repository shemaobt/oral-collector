import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../core/router/navigation.dart';
import '../../../core/theme/tokens.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_question.dart';
import '../../../shared/widgets/brush_sign.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_notice.dart';
import '../../../shared/widgets/invite_dialog.dart';
import '../../../shared/widgets/quick_notice.dart';
import '../../../shared/widgets/round_button.dart';
import '../../../shared/widgets/updating_line.dart';
import '../../auth/data/providers/role_provider.dart';
import '../../home/presentation/widgets/home_not_loaded.dart';
import '../../recording/presentation/notifiers/recordings_list_notifier.dart';
import '../../recording/presentation/notifiers/recordings_list_state.dart';
import '../../sync/presentation/notifiers/sync_notifier.dart';
import '../data/providers.dart';
import '../domain/entities/project.dart';
import '../domain/entities/project_stats.dart';
import 'notifiers/member_notifier.dart';
import 'notifiers/project_notifier.dart';
import 'open_with_project_active.dart';
import 'widgets/edit_project_sheet.dart';
import 'widgets/member_list.dart';
import 'widgets/project_doors.dart';
import 'widgets/project_numbers.dart';
import 'widgets/project_page_head.dart';
import 'widgets/project_still_shapes.dart';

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
  bool _numbersUnknown = false;

  int _load = 0;
  bool _asking = false;
  bool _failed = false;

  Project? _heldIn(List<Project> projects) =>
      projects.where((p) => p.id == widget.projectId).firstOrNull;

  @override
  void initState() {
    super.initState();
    Future.microtask(_fetchAll);
  }

  void _fetchAll() {
    if (ref.read(syncNotifierProvider).isOnline) _askServer();
  }

  void _askServer() {
    unawaited(_loadProject());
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
    final load = ++_load;
    setState(() {
      _asking = true;
      _failed = false;
    });
    final repo = ref.read(projectRepositoryProvider);
    try {
      final project = await repo.getProject(widget.projectId);
      if (!mounted || load != _load) return;

      // Stats are best-effort: a stats failure falls back to the project's own
      // counts instead of failing the whole screen load.
      ProjectStats? stats;
      try {
        stats = await repo.getProjectStats(widget.projectId);
      } on Exception {
        stats = null;
      }
      if (!mounted || load != _load) return;

      final projects = ref.read(projectNotifierProvider);
      final held = _heldIn(projects.projects);
      final before = _numbersUnknown ? held : _project ?? held;
      final enriched = project.filledFrom(
        before,
        stats: stats,
        language: projects.languages
            .where((l) => l.id == project.languageId)
            .firstOrNull,
      );

      setState(() {
        _project = enriched;
        _stats = stats ?? _stats;
        _numbersUnknown = stats == null && before == null;
        _asking = false;
      });
      await ref.read(projectNotifierProvider.notifier).holdFromServer(enriched);
    } on Exception catch (e) {
      if (!mounted || load != _load) return;
      setState(() {
        _asking = false;
        _failed = true;
      });
      showErrorNotice(context, e);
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

  void _edit(Project shown) {
    unawaited(
      showEditProjectSheet(
        context,
        project: shown,
        onSaved: (name, description) {
          if (!mounted) return;
          setState(
            () => _project = (_project ?? shown).withDetails(
              name: name,
              description: description,
            ),
          );
          if (_asking) unawaited(_loadProject());
        },
      ),
    );
  }

  Widget _backRow(BuildContext context) => Padding(
    padding: const EdgeInsets.all(4),
    child: SizedBox(
      height: 48,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: RoundButton.sign(
          sign: Sign.back,
          semanticLabel: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => popOrGo(context, '/home'),
          size: RoundButtonSize.small,
          tone: RoundButtonTone.resting,
        ),
      ),
    ),
  );

  Widget _noInternet(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
          child: _backRow(context),
        ),
        Expanded(
          child: EmptyState.sign(
            sign: Sign.offline,
            tone: EmptyTone.failed,
            title: l10n.projectSettings_noInternet,
            description: l10n.projectSettings_noInternetDescription,
            padding: const EdgeInsets.fromLTRB(26, 0, 26, 60),
            titleGap: 20,
            action: AppButton(
              label: l10n.common_retry,
              sign: Sign.again,
              tone: HandCutButtonTone.quiet,
              size: HandCutButtonSize.small,
              onPressed: _askServer,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isManager = ref.watch(canManageProjectProvider(widget.projectId));
    final projects = ref.watch(projectNotifierProvider);
    final shown = _project ?? _heldIn(projects.projects);
    final noInternet =
        shown == null &&
        (projects.cacheRead || projects.lastFetched != null) &&
        ref.watch(
          syncNotifierProvider.select(
            (s) => s.connectivityKnown && !s.isOnline,
          ),
        );
    final loadingTeam = ref.watch(
      memberNotifierProvider.select((s) => s.isLoading),
    );

    ref.listen(syncNotifierProvider.select((s) => s.isOnline), (prev, next) {
      if (next && prev == false) _fetchAll();
    });

    return UpdatingLine(
      checking: _asking || loadingTeam,
      child: Scaffold(
        body: SafeArea(
          child: noInternet
              ? _noInternet(context)
              : ListView(
                  padding: const EdgeInsets.fromLTRB(
                    16,
                    6,
                    16,
                    SpacingScale.s48,
                  ),
                  children: [
                    _backRow(context),
                    const SizedBox(height: 18),
                    if (shown == null && _failed)
                      HomeNotLoaded(onRetry: _askServer)
                    else ...[
                      if (shown == null) ...const [
                        ProjectStillHead(),
                        SizedBox(height: 18),
                        ProjectStillNumbers(),
                      ] else
                        ..._held(context, l10n, shown, isManager),
                      const SizedBox(height: SpacingScale.s28),
                      MemberList(
                        projectId: widget.projectId,
                        canManage: isManager,
                        onInvite: _showInviteDialog,
                      ),
                    ],
                  ],
                ),
        ),
      ),
    );
  }

  List<Widget> _held(
    BuildContext context,
    AppLocalizations l10n,
    Project project,
    bool isManager,
  ) {
    return [
      ProjectPageHead(project: project),
      if (isManager) ...[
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
              onPressed: () => _edit(project),
            ),
          ),
        ),
      ],
      const SizedBox(height: 18),
      ProjectNumbers(
        project: project,
        withoutRecord: _stats?.recordingsWithReviewFlags,
        waiting: _asking,
        unknown: _numbersUnknown,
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
        storytellerCount: _numbersUnknown ? null : project.storytellerCount,
        onStorytellers: () => openScreen<void>(
          context,
          ref,
          '/project/${widget.projectId}/storytellers',
        ),
      ),
    ];
  }
}
