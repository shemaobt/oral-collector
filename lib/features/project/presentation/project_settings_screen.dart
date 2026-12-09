import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../core/router/navigation.dart';
import '../../../core/router/screen_title.dart';
import '../../../core/theme/tokens.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_shell.dart';
import '../../../shared/widgets/brush_sign.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_notice.dart';
import '../../../shared/widgets/quick_notice.dart';
import '../../../shared/widgets/round_button.dart';
import '../../../shared/widgets/updating_line.dart';
import '../../../shared/widgets/wide_page_sides.dart';
import '../../auth/data/providers/role_provider.dart';
import '../../home/presentation/widgets/home_not_loaded.dart';
import '../../recording/presentation/notifiers/recordings_list_notifier.dart';
import '../../recording/presentation/notifiers/recordings_list_state.dart';
import '../../storyteller/presentation/notifiers/project_storytellers_notifier.dart';
import '../../sync/presentation/notifiers/sync_notifier.dart';
import '../data/providers.dart';
import '../domain/entities/project.dart';
import '../domain/entities/project_stats.dart';
import 'notifiers/member_notifier.dart';
import 'notifiers/project_notifier.dart';
import 'notifiers/stats_notifier.dart';
import 'open_with_project_active.dart';
import 'widgets/edit_project_sheet.dart';
import 'widgets/invite_sheet.dart';
import 'widgets/member_list.dart';
import 'widgets/project_doors.dart';
import 'widgets/project_numbers.dart';
import 'widgets/project_page_head.dart';
import 'widgets/project_still_shapes.dart';
import 'widgets/project_wide_columns.dart';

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

  Future<void> _invite() async {
    final result = await showInviteSheet(context, projectId: widget.projectId);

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

  Widget _backRow(BuildContext context, {bool wide = false}) => Padding(
    padding: EdgeInsets.symmetric(horizontal: 4, vertical: wide ? 0 : 4),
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

  Widget _noInternet(BuildContext context, bool wide) {
    final l10n = AppLocalizations.of(context);
    final empty = EmptyState.sign(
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
    );
    if (wide) {
      return WidePageSides(
        builder: (context, start, end) => ListView(
          padding: projectWidePadding(start, end),
          children: [
            _backRow(context, wide: true),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 560),
              child: empty,
            ),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
          child: _backRow(context),
        ),
        Expanded(child: empty),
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

    final wide = MediaQuery.sizeOf(context).width >= AppShell.wideBreakpoint;
    final loadingColumns =
        wide &&
        (ref.watch(
              projectStorytellersNotifierProvider.select((s) => s.isLoading),
            ) ||
            ref.watch(statsNotifierProvider.select((s) => s.isLoading)));
    final failed = shown == null && _failed;
    final parts = [
      _backRow(context, wide: wide),
      SizedBox(height: wide ? 10 : 18),
      if (failed)
        HomeNotLoaded(onRetry: _askServer)
      else ...[
        if (shown == null) ...[
          const ProjectStillHead(),
          SizedBox(height: wide ? 22 : 18),
          ProjectStillNumbers(wide: wide),
        ] else
          ..._held(context, l10n, shown, isManager, wide),
        SizedBox(height: wide ? 22 : SpacingScale.s28),
        MemberList(
          projectId: widget.projectId,
          canManage: isManager,
          onInvite: _invite,
        ),
      ],
    ];

    ref.listen(syncNotifierProvider.select((s) => s.isOnline), (prev, next) {
      if (next && prev == false) _fetchAll();
    });

    return PageName(
      location: '/project/${widget.projectId}/settings',
      name: shown?.name,
      child: UpdatingLine(
        checking: _asking || loadingTeam || loadingColumns,
        child: Scaffold(
          body: SafeArea(
            child: noInternet
                ? _noInternet(context, wide)
                : wide && !failed
                ? ProjectWideColumns(projectId: widget.projectId, parts: parts)
                : WidePageSides(
                    builder: (context, start, end) => ListView(
                      padding: wide
                          ? projectWidePadding(start, end)
                          : const EdgeInsets.fromLTRB(
                              16,
                              6,
                              16,
                              SpacingScale.s48,
                            ),
                      children: parts,
                    ),
                  ),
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
    bool wide,
  ) {
    return [
      ProjectPageHead(project: project, wide: wide),
      if (isManager) ...[
        SizedBox(height: wide ? SpacingScale.s12 : SpacingScale.s4),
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
      SizedBox(height: wide ? 22 : 18),
      ProjectNumbers(
        wide: wide,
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
            backTo: ['/project/${project.id}/settings'],
            beforeOpen: _showEveryMissing,
          ),
        ),
      ),
      if (!wide) ...[
        const SizedBox(height: 18),
        ProjectDoors(
          storytellerCount: _numbersUnknown ? null : project.storytellerCount,
          onStorytellers: () => openScreen<void>(
            context,
            ref,
            '/project/${widget.projectId}/storytellers',
          ),
          onHours: () => openScreen<void>(
            context,
            ref,
            '/project/${widget.projectId}/hours',
          ),
        ),
      ],
    ];
  }
}
