// ignore_for_file: only_kit_pieces
import 'dart:async';

import 'package:cross_file/cross_file.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../core/auth/auth_notifier.dart';
import '../../../core/observability/error_reporter.dart';
import '../../../core/router/navigation.dart';
import '../../../core/router/tab_visits.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/tokens.dart';
import '../../../features/auth/data/providers/role_provider.dart';
import '../../../shared/preview_helpers.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_field.dart';
import '../../../shared/widgets/app_link.dart';
import '../../../shared/widgets/app_rule.dart';
import '../../../shared/widgets/app_selector.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../../../shared/widgets/app_shell.dart';
import '../../../shared/widgets/app_shell/sliver_tab_fade.dart';
import '../../../shared/widgets/arrive.dart';
import '../../../shared/widgets/brush_sign.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_notice.dart';
import '../../../shared/widgets/leaving_row.dart';
import '../../../shared/widgets/pressable.dart';
import '../../../shared/widgets/quick_notice.dart';
import '../../../shared/widgets/round_button.dart';
import '../../../shared/widgets/screen_header.dart';
import '../../../shared/widgets/sliver_wide_page.dart';
import '../../../shared/widgets/status_banner.dart';
import '../../../shared/widgets/still_rows.dart';
import '../../../shared/widgets/updating_line.dart';
import '../../genre/presentation/notifiers/genre_notifier.dart';
import '../../home/presentation/widgets/home_not_loaded.dart';
import '../../home/presentation/widgets/project_switcher_sheet.dart';
import '../../project/presentation/notifiers/project_load.dart';
import '../../project/presentation/notifiers/project_notifier.dart';
import '../../screen_tips/presentation/screen_tip_for.dart';
import '../../screen_tips/presentation/seen_tips_notifier.dart';
import '../../sync/presentation/notifiers/sync_notifier.dart';
import '../domain/entities/local_recording_entity.dart';
import '../domain/entities/review_pendency.dart';
import '../domain/recording_edit_policy.dart';
import '../domain/recording_row_state.dart';
import 'notifiers/recording_session_notifier.dart';
import 'notifiers/recordings_list_notifier.dart';
import 'notifiers/recordings_list_state.dart';
import 'recording_need_actions.dart';
import 'widgets/active_filter_line.dart';
import 'widgets/empty_project_card.dart';
import 'widgets/filter_sheet.dart';
import 'widgets/finish_recording_first.dart';
import 'widgets/import_drop_zone.dart';
import 'widgets/needs_you_block.dart';
import 'widgets/pending_web_uploads_banner.dart';
import 'widgets/recording_row.dart';
import 'widgets/recordings_table.dart';

@Preview(name: 'Recordings List', wrapper: previewWrapper)
Widget recordingsListPreview() => const RecordingsListScreen();

class RecordingsListScreen extends ConsumerStatefulWidget {
  const RecordingsListScreen({
    super.key,
    this.initialGenreId,
    this.initialSubcategoryId,
    this.initialStorytellerId,
    this.initialReviewFlag,
    this.initialMissing = false,
  });

  final String? initialGenreId;
  final String? initialSubcategoryId;
  final String? initialStorytellerId;
  final PendencyKind? initialReviewFlag;
  final bool initialMissing;

  @override
  ConsumerState<RecordingsListScreen> createState() =>
      _RecordingsListScreenState();
}

class _RecordingsListScreenState extends ConsumerState<RecordingsListScreen>
    with WidgetsBindingObserver, RefreshOnReturn {
  @override
  ShellTab get tab => ShellTab.recordings;

  @override
  void refreshOnReturn() => _refreshAll();

  @override
  void onArrival() => _applyGenreFromAddress();

  final _scrollController = ScrollController();
  bool _arriving = false;
  bool _opened = false;
  bool _answeredEmpty = false;
  final _searchController = TextEditingController();

  static bool _opensMissing(RecordingsListScreen screen) =>
      screen.initialMissing || screen.initialReviewFlag != null;

  int? _otherVisits;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final others = ShellTab.values
        .where((tab) => tab != ShellTab.recordings)
        .fold(0, (sum, tab) => sum + TabVisits.of(context, tab));
    if (_otherVisits != null && others != _otherVisits) {
      Future.microtask(
        () => ref.read(recordingsBackToProvider.notifier).state = null,
      );
    }
    _otherVisits = others;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scrollController.addListener(_onScroll);
    final missing = _opensMissing(widget);
    Future.microtask(() {
      if (!mounted) return;
      final notifier = ref.read(recordingsListNotifierProvider.notifier);
      _applyGenreFromAddress();
      // refresh: false — _refreshAll fetches on the next line, and the pendency
      // filter is a server-side one, so letting it fetch too would ask twice.
      if (missing) {
        unawaited(notifier.setView(RecordingsView.missing, refresh: false));
      }
      _refreshAll();
      WidgetsBinding.instance.addPostFrameCallback((_) => _opened = true);
    });
  }

  @override
  void didUpdateWidget(RecordingsListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The comparison is against the old widget, never against the notifier: a
    // filter the user picked from the sheet or a chip is not in the URL, and
    // keying this on the route alone would wipe it on any rebuild.
    if (widget.initialGenreId != oldWidget.initialGenreId ||
        widget.initialSubcategoryId != oldWidget.initialSubcategoryId ||
        widget.initialStorytellerId != oldWidget.initialStorytellerId) {
      Future.microtask(() {
        if (mounted) _applyGenreFromAddress(refresh: true);
      });
    }
    if (_opensMissing(widget) == _opensMissing(oldWidget)) return;
    final missing = _opensMissing(widget);
    Future.microtask(() {
      if (!mounted) return;
      unawaited(
        ref
            .read(recordingsListNotifierProvider.notifier)
            .setView(missing ? RecordingsView.missing : RecordingsView.all),
      );
    });
  }

  void _applyGenreFromAddress({bool refresh = false}) {
    final notifier = ref.read(recordingsListNotifierProvider.notifier);
    final gid = widget.initialGenreId;
    final sid = widget.initialSubcategoryId;
    final hasGenre = gid != null && gid.isNotEmpty;
    final hasSubcategory = sid != null && sid.isNotEmpty;
    final tid = widget.initialStorytellerId;
    final hasStoryteller = tid != null && tid.isNotEmpty;
    if (hasGenre) unawaited(notifier.setGenreFilter(gid, refresh: false));
    if (hasSubcategory) {
      unawaited(notifier.setSubcategoryFilter(sid, refresh: false));
    }
    if (hasStoryteller) {
      unawaited(notifier.setStorytellerFilter(tid, refresh: false));
    }
    if (refresh && (hasGenre || hasSubcategory || hasStoryteller)) {
      unawaited(notifier.fetchRecordings());
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    if (currentScroll >= maxScroll - 300) {
      ref.read(recordingsListNotifierProvider.notifier).loadMore();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshAll();
    }
  }

  Future<void> _deleteRecording(LocalRecordingEntity recording) {
    ref.read(recordingsSearchFocusProvider).unfocus();
    return deleteRecording(context, ref, recording);
  }

  Future<void> _runNeed(
    LocalRecordingEntity recording,
    RecordingNeedAction action,
  ) async {
    ref.read(recordingsSearchFocusProvider).unfocus();
    await runNeedAction(
      context,
      ref,
      recording.id,
      recording,
      action,
      delete: () => _deleteRecording(recording),
    );
    if (!mounted) return;
    unawaited(
      ref.read(recordingsListNotifierProvider.notifier).fetchRecordings(),
    );
  }

  bool _canEdit(LocalRecordingEntity recording) => canEditRecording(
    user: ref.read(authNotifierProvider).currentUser,
    canManageProject: ref
        .read(roleNotifierProvider.notifier)
        .canManageProject(recording.projectId),
    recordingUserId: recording.userId,
  );

  Future<void> _open(LocalRecordingEntity recording) async {
    ref.read(recordingsSearchFocusProvider).unfocus();
    await openScreen<void>(context, ref, '/recording/${recording.id}');
    unawaited(
      ref.read(recordingsListNotifierProvider.notifier).fetchRecordings(),
    );
  }

  void _importDropped(List<XFile> files) {
    ref.read(recordingsSearchFocusProvider).unfocus();
    if (!mounted || refusedWhileRecording(context, ref)) return;
    context.push<void>('/import-file', extra: files);
  }

  void _record() {
    ref.read(recordingsSearchFocusProvider).unfocus();
    unawaited(
      ref.read(recordTabActionProvider)?.call() ?? Future<void>.value(),
    );
  }

  void _clearSearch() {
    _searchController.clear();
    ref.read(recordingsListNotifierProvider.notifier).setSearchQuery('');
  }

  void _clearFilters() {
    _searchController.clear();
    ref
        .read(recordingsListNotifierProvider.notifier)
        .clearAllFilters(clearSearch: true);
  }

  void _refreshAll() {
    final isOnline = ref.read(syncNotifierProvider).isOnline;
    ref.read(recordingsListNotifierProvider.notifier).fetchRecordings();
    if (!isOnline) return;
    ref.read(genreNotifierProvider.notifier).fetchGenres();
    ref.read(syncNotifierProvider.notifier).processQueue();
  }

  /// No confirmation dialog and no online pre-check, both dropped with the
  /// delete this replaced (ENG-404). A confirmation buys the user a chance to
  /// back out of something irreversible; requeueing destroys nothing and is
  /// idempotent, so the prompt would only charge a second tap and keep
  /// signalling danger where there is none. The write is local, and useful
  /// offline at that — the rows drain on their own once reachability returns.
  Future<void> _retryFailedUploads() async {
    final l10n = AppLocalizations.of(context);

    try {
      final requeued = await ref
          .read(recordingsListNotifierProvider.notifier)
          .retryFailedUploads();
      if (!mounted) return;
      showQuickNotice(
        context,
        l10n.recordings_retryQueuedCount(requeued),
        sign: requeued == 0 ? Sign.info : null,
      );
    } on Exception catch (e, st) {
      ref.read(errorReporterProvider).reportError(e, st);
      if (!mounted) return;
      // A fixed message rather than the mapped one: what can fail here is a
      // local write, and `friendlyErrorFor` would dress it as something the
      // user could act on. The real error goes to telemetry above.
      showErrorNotice(
        context,
        '',
        template: (_) => l10n.recordings_retryFailed,
      );
    }
  }

  Widget _noActiveProject(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final load = projectLoadOf(
      ref.watch(projectNotifierProvider),
      knownOffline: ref.watch(
        syncNotifierProvider.select((s) => s.connectivityKnown && !s.isOnline),
      ),
    );
    if (load.failed) {
      return Center(
        child: SingleChildScrollView(
          padding: _emptyPadding(context),
          child: HomeNotLoaded(
            onRetry: () => unawaited(
              ref.read(projectNotifierProvider.notifier).fetchProjects(),
            ),
          ),
        ),
      );
    }
    if (load.waiting) {
      return const Padding(
        padding: EdgeInsets.all(SpacingScale.s16),
        child: StillRows(),
      );
    }
    return EmptyState.sign(
      sign: Sign.folder,
      padding: _emptyPadding(context),
      textGap: 6,
      title: l10n.recordings_selectProject,
      description: l10n.recordings_selectProjectSubtitle,
      action: AppButton(
        label: l10n.recordings_chooseProject,
        onPressed: () => showProjectSwitcher(context, ref),
      ),
    );
  }

  Widget _emptyList(
    BuildContext context, {
    required bool narrowed,
    required bool projectIsEmpty,
  }) {
    final l10n = AppLocalizations.of(context);
    return ImportDropZone(
      onFilesDropped: _importDropped,
      hoverLabel: l10n.import_dropHint,
      child: EmptyState.sign(
        sign: Sign.mic,
        signColor: projectIsEmpty ? AppColors.of(context).mic : null,
        padding: _emptyPadding(context),
        textGap: 6,
        title: narrowed
            ? l10n.recordings_count(0)
            : l10n.recordings_noRecordings,
        description: narrowed ? null : l10n.recordings_noRecordingsSubtitle,
        action: !projectIsEmpty
            ? null
            : AppButton(
                label: l10n.nav_record,
                sign: Sign.mic,
                onPressed: _record,
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Re-fetch when connectivity is restored
    ref.listen(syncNotifierProvider.select((s) => s.isOnline), (prev, next) {
      if (next && prev == false) {
        _refreshAll();
      }
    });

    // Refresh list when sync completes (lastSyncAt changes)
    ref.listen(syncNotifierProvider.select((s) => s.lastSyncAt), (_, _) {
      ref.read(recordingsListNotifierProvider.notifier).fetchRecordings();
    });

    ref.listen(recordingsListNotifierProvider.select((s) => s.searchQuery), (
      _,
      query,
    ) {
      if (_searchController.text != query) _searchController.text = query;
    });

    ref.listen(recordingsListNotifierProvider.select((s) => s.isLoading), (
      wasLoading,
      loading,
    ) {
      if (wasLoading != true || loading) return;
      _arriving = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _arriving = false);
    });

    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final listState = ref.watch(recordingsListNotifierProvider);
    final filtered = listState.filteredRecordings;
    final listed = listState.listed;
    final filterOn = listState.activeFilterCount > 0;
    final isOffline = !ref.watch(
      syncNotifierProvider.select((s) => s.isOnline),
    );

    // An empty «Falta algo» or «Tudo» is only an answer when the server
    // gave one. Offline, or after a fetch that failed, it is the absence of an
    // answer — and "no recordings yet" would tell the user the work is done
    // seconds after the project screen said three recordings still need
    // details. Read from `recordings`, not `filtered`: a genre, status or
    // search sieve emptying the list is this device's doing, and blaming the
    // connection for it sends the user looking for a signal they do not need.
    final missingView = listState.view == RecordingsView.missing;
    final unanswered = _unanswered(listState, offline: isOffline);
    final waiting = listState.view == RecordingsView.waiting;
    final waitingLine = waiting && listState.waitingCount > 0;
    if (!listState.loading) _answeredEmpty = listState.projectIsEmpty;
    final projectIsEmpty =
        listState.projectIsEmpty && _answeredEmpty && !isOffline;
    final activeProject = ref.watch(
      projectNotifierProvider.select((s) => s.activeProject),
    );

    return UpdatingLine(
      checking: listState.checking,
      child: Scaffold(
        appBar: activeProject == null
            ? ScreenHeader(title: l10n.recordings_title)
            : null,
        body: activeProject == null
            ? _noActiveProject(context)
            : ref.watch(isWebPlatformProvider) &&
                  MediaQuery.sizeOf(context).width >= AppShell.wideBreakpoint
            ? _wideList(
                context,
                listState,
                activeProject.id,
                offline: isOffline,
                unanswered: unanswered,
                projectIsEmpty: projectIsEmpty,
              )
            : CustomScrollView(
                controller: _scrollController,
                slivers: [
                  _Header(
                    projectId: activeProject.id,
                    filterCount: listState.activeFilterCount,
                  ),

                  if (isOffline)
                    SliverToBoxAdapter(child: StatusBanner.offline(l10n)),

                  if (!projectIsEmpty)
                    SliverToBoxAdapter(
                      child: _SearchField(
                        controller: _searchController,
                        focusNode: ref.watch(recordingsSearchFocusProvider),
                        hasQuery: listState.searchQuery.isNotEmpty,
                        onChanged: (value) => ref
                            .read(recordingsListNotifierProvider.notifier)
                            .setSearchQuery(value),
                        onClear: _clearSearch,
                      ),
                    ),

                  if (!projectIsEmpty)
                    SliverToBoxAdapter(child: _ViewSelector(state: listState)),

                  if (filterOn)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          SpacingScale.s16,
                          SpacingScale.s12,
                          SpacingScale.s16,
                          0,
                        ),
                        child: ActiveFilterLine(
                          onOpen: () =>
                              _openFilters(context, ref, activeProject.id),
                          onClear: _clearFilters,
                        ),
                      ),
                    ),

                  if (waitingLine)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          SpacingScale.s16,
                          SpacingScale.s12,
                          SpacingScale.s16,
                          0,
                        ),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 44),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: SpacingScale.s4,
                            ),
                            child: Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              runAlignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  l10n.recordings_waitingLine(
                                    listState.waitingCount,
                                  ),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.secondary,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                                if (ref
                                    .watch(roleNotifierProvider.notifier)
                                    .canManageProject(activeProject.id))
                                  AppLink(
                                    label: l10n.recordings_retryAll,
                                    sign: Sign.again,
                                    onPressed: _retryFailedUploads,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                  const SliverToBoxAdapter(
                    child: PendingWebUploadsBanner(
                      padding: EdgeInsets.fromLTRB(
                        SpacingScale.s16,
                        SpacingScale.s16,
                        SpacingScale.s16,
                        0,
                      ),
                    ),
                  ),

                  if (!listState.loading && listState.needsYou.isNotEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          SpacingScale.s16,
                          SpacingScale.s16,
                          SpacingScale.s16,
                          0,
                        ),
                        child: RecordingsNeedsYouBlock(
                          recordings: listState.needsYou,
                          canEdit: _canEdit,
                          onOpen: _open,
                          onAction: _runNeed,
                        ),
                      ),
                    ),

                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: filterOn || waitingLine
                          ? SpacingScale.s12
                          : SpacingScale.s16,
                    ),
                  ),

                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: SpacingScale.s16,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: ArriveSwap(
                        waiting: listState.loading,
                        shapes: const StillRows(),
                      ),
                    ),
                  ),
                  SliverTabFade(
                    tab: listState.view,
                    fade: _opened,
                    sliver:
                        listState.loading ||
                            (listed.isEmpty && filtered.isNotEmpty)
                        ? const SliverToBoxAdapter(child: SizedBox.shrink())
                        : filtered.isEmpty
                        ? SliverFillRemaining(
                            child: unanswered
                                ? _Unanswered(
                                    offline: isOffline,
                                    missing: missingView,
                                  )
                                : _emptyList(
                                    context,
                                    narrowed: listState.narrowed,
                                    projectIsEmpty: projectIsEmpty,
                                  ),
                          )
                        : SliverPadding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: SpacingScale.s16,
                            ),
                            sliver: DecoratedSliver(
                              decoration: BoxDecoration(
                                color: colors.card,
                                borderRadius: BorderRadius.circular(22),
                                boxShadow: ShadowTints.of(context).edge,
                              ),
                              sliver: SliverPadding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 2,
                                ),
                                sliver: SliverList.builder(
                                  itemCount: listed.length,
                                  itemBuilder: (context, index) {
                                    final recording = listed[index];
                                    final row = Arrive(
                                      turn: _arriving ? index : null,
                                      child: Dismissible(
                                        key: ValueKey(recording.id),
                                        direction: DismissDirection.endToStart,
                                        confirmDismiss: (_) async {
                                          await _deleteRecording(recording);
                                          return false;
                                        },
                                        background: const _SwipeToDelete(),
                                        child: RecordingRow(
                                          recording: recording,
                                          showsMissing: missingView,
                                          onTap: () => _open(recording),
                                        ),
                                      ),
                                    );
                                    return LeavingRow(
                                      key: ValueKey(recording.id),
                                      gone: listState.isLeaving(recording),
                                      child: Column(
                                        children: [
                                          row,
                                          if (index < listed.length - 1)
                                            const AppRule(),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                  ),

                  if (!listState.loading && listState.isLoadingMore)
                    const _LoadingMore(),

                  if (!listState.loading && filtered.isNotEmpty)
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        SpacingScale.s16,
                        SpacingScale.s16,
                        SpacingScale.s16,
                        AppShell.scrollPaddingFor(context),
                      ),
                      sliver: SliverToBoxAdapter(
                        child: Text(
                          listState.checking
                              ? ''
                              : _endLine(l10n, listState, offline: isOffline),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 13,
                            color: colors.secondary,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }

  Widget _wideList(
    BuildContext context,
    RecordingsListState state,
    String projectId, {
    required bool offline,
    required bool unanswered,
    required bool projectIsEmpty,
  }) {
    final l10n = AppLocalizations.of(context);
    final notifier = ref.read(recordingsListNotifierProvider.notifier);
    final shown = state.shownRecordings;
    final filtered = state.activeFilterCount > 0;
    const sides = EdgeInsetsDirectional.only(
      start: SpacingScale.s28,
      end: SpacingScale.s12,
    );
    return ImportDropZone(
      enabled: projectIsEmpty,
      onFilesDropped: _importDropped,
      hoverLabel: l10n.import_dropHint,
      child: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverWidePage(
            slivers: [
              SliverPadding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  SpacingScale.s28,
                  MediaQuery.paddingOf(context).top + SpacingScale.s20,
                  SpacingScale.s12,
                  18,
                ),
                sliver: SliverList.list(
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.recordings_title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.displayMedium
                                  ?.copyWith(
                                    color: AppColors.of(context).foreground,
                                  ),
                            ),
                          ),
                          AppButton(
                            label: l10n.recordings_import,
                            sign: Sign.import,
                            tone: HandCutButtonTone.quiet,
                            size: HandCutButtonSize.small,
                            onPressed: () => _import(context, ref),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    Row(
                      spacing: 14,
                      children: [
                        Expanded(
                          child: _SearchField(
                            controller: _searchController,
                            focusNode: ref.watch(recordingsSearchFocusProvider),
                            hasQuery: state.searchQuery.isNotEmpty,
                            onChanged: notifier.setSearchQuery,
                            onClear: _clearSearch,
                            padding: EdgeInsets.zero,
                          ),
                        ),
                        SizedBox(
                          width: 320,
                          child: _ViewSelector(
                            state: state,
                            padding: EdgeInsets.zero,
                          ),
                        ),
                        AppButton(
                          label: l10n.filters_sheetTitle,
                          sign: Sign.filter,
                          tone: filtered
                              ? HandCutButtonTone.ink
                              : HandCutButtonTone.quiet,
                          size: HandCutButtonSize.small,
                          onPressed: () =>
                              _openFilters(context, ref, projectId),
                        ),
                      ],
                    ),
                    if (filtered)
                      Padding(
                        padding: const EdgeInsets.only(top: SpacingScale.s12),
                        child: ActiveFilterLine(
                          onOpen: () => _openFilters(context, ref, projectId),
                          onClear: _clearFilters,
                        ),
                      ),
                    if (offline) StatusBanner.offline(l10n),
                    const PendingWebUploadsBanner(
                      padding: EdgeInsets.only(top: SpacingScale.s16),
                    ),
                  ],
                ),
              ),
              SliverTabFade(
                tab: state.view,
                fade: _opened,
                sliver: SliverPadding(
                  padding: sides,
                  sliver: state.loading
                      ? const SliverToBoxAdapter(child: StillRows())
                      : shown.isEmpty
                      ? SliverFillRemaining(
                          child: unanswered
                              ? _Unanswered(
                                  offline: offline,
                                  missing: state.view == RecordingsView.missing,
                                )
                              : projectIsEmpty
                              ? Align(
                                  alignment: Alignment.topCenter,
                                  child: EmptyProjectCard(onRecord: _record),
                                )
                              : EmptyState.sign(
                                  sign: Sign.mic,
                                  title: state.narrowed
                                      ? l10n.recordings_count(0)
                                      : l10n.recordings_noRecordings,
                                ),
                        )
                      : SliverToBoxAdapter(
                          child: RecordingsTable(
                            recordings: shown,
                            onOpen: _open,
                          ),
                        ),
                ),
              ),
              if (!state.loading && shown.isNotEmpty)
                SliverPadding(
                  padding: sides.add(
                    const EdgeInsets.only(
                      top: SpacingScale.s16,
                      bottom: SpacingScale.s40,
                    ),
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Text(
                      state.checking
                          ? ''
                          : _endLine(l10n, state, offline: offline),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 13,
                        color: AppColors.of(context).secondary,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

String _endLine(
  AppLocalizations l10n,
  RecordingsListState state, {
  required bool offline,
}) {
  final answered = state.recordings.any((r) => r.serverUploadStatus != null);
  if (state.view != RecordingsView.missing || answered) {
    return _tally(l10n, state);
  }
  if (offline) return l10n.recordings_missingRest;
  if (state.fetchFailed) return l10n.recordings_missingFailedRest;
  return _tally(l10n, state);
}

String _tally(AppLocalizations l10n, RecordingsListState state) {
  final shown = state.shownRecordings.length;
  final more = state.hasMore && state.view != RecordingsView.waiting;
  final loaded = more ? '$shown+' : '$shown';
  final narrowed = state.activeFilterCount > 0 || state.searchQuery.isNotEmpty;
  return switch (state.viewTotal) {
    null => more ? loaded : l10n.recordings_count(shown),
    final total when narrowed => l10n.recordings_shownOfTotal(loaded, total),
    final total => l10n.recordings_count(more ? total : shown),
  };
}

void _import(BuildContext context, WidgetRef ref) {
  ref.read(recordingsSearchFocusProvider).unfocus();
  if (refusedWhileRecording(context, ref)) return;
  openScreen<void>(context, ref, '/import-file');
}

Future<void> _openFilters(
  BuildContext context,
  WidgetRef ref,
  String projectId,
) {
  ref.read(recordingsSearchFocusProvider).unfocus();
  return showAppSheet<void>(
    context: context,
    isScrollControlled: true,
    scrollable: false,
    useSafeArea: true,
    builder: (_) => RecordingsFilterSheet(projectId: projectId),
  );
}

class _SwipeToDelete extends StatelessWidget {
  const _SwipeToDelete();

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: SpacingScale.s24),
      decoration: BoxDecoration(
        color: colors.error.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(RadiusScale.r16),
      ),
      child: BrushSign(Sign.trash, color: colors.error),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.projectId, required this.filterCount});

  final String projectId;
  final int filterCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final filtered = filterCount > 0;
    return ScreenHeaderSliver(
      title: l10n.recordings_title,
      actions: [
        RoundButton.sign(
          sign: Sign.import,
          semanticLabel: l10n.recordings_importAudio,
          size: RoundButtonSize.small,
          tone: RoundButtonTone.resting,
          onPressed: () => _import(context, ref),
        ),
        RoundButton.sign(
          sign: Sign.filter,
          semanticLabel: filtered
              ? l10n.recordings_filterOn(filterCount)
              : l10n.recordings_filterIdle,
          size: RoundButtonSize.small,
          tone: filtered ? RoundButtonTone.action : RoundButtonTone.resting,
          onPressed: () => _openFilters(context, ref, projectId),
        ),
      ],
    );
  }
}

const _phoneLine = EdgeInsets.fromLTRB(
  SpacingScale.s16,
  SpacingScale.s16,
  SpacingScale.s16,
  0,
);

class _ViewSelector extends ConsumerWidget {
  const _ViewSelector({required this.state, this.padding = _phoneLine});

  final RecordingsListState state;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final missing = state.missingCount ?? 0;
    final waiting = state.waitingCount;
    final views = ref.watch(isWebPlatformProvider)
        ? const [RecordingsView.all, RecordingsView.missing]
        : RecordingsView.values;
    return Padding(
      padding: padding,
      child: ScreenTipFor(
        tip: TipPlace.recordings,
        sign: Sign.tag,
        title: l10n.tips_recordingsTitle,
        message: l10n.tips_recordingsMessage,
        child: AppSelector(
          labels: [
            l10n.recordings_viewAll,
            missing == 0
                ? l10n.recordings_viewMissing
                : l10n.recordings_viewMissingCount(missing),
            if (views.contains(RecordingsView.waiting))
              waiting == 0
                  ? l10n.recordings_viewWaiting
                  : l10n.recordings_viewWaitingCount(waiting),
          ],
          selectedIndex: views.indexOf(state.view),
          onChanged: (index) => ref
              .read(recordingsListNotifierProvider.notifier)
              .setView(views[index]),
        ),
      ),
    );
  }
}

class _LoadingMore extends StatelessWidget {
  const _LoadingMore();

  @override
  Widget build(BuildContext context) => const SliverToBoxAdapter(
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: SpacingScale.s24),
      child: Center(
        child: SizedBox(
          width: SpacingScale.s24,
          height: SpacingScale.s24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    ),
  );
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.focusNode,
    required this.hasQuery,
    required this.onChanged,
    required this.onClear,
    this.padding = _phoneLine,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool hasQuery;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    return Padding(
      padding: padding,
      child: AppField(
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        hint: l10n.recordings_searchHint,
        prefixIcon: Center(
          widthFactor: 1,
          child: BrushSign(Sign.search, size: 18, color: colors.secondary),
        ),
        suffixIcon: hasQuery
            ? Semantics(
                button: true,
                label: l10n.common_clear,
                excludeSemantics: true,
                onTap: onClear,
                child: SizedBox.square(
                  dimension: 44,
                  child: Pressable(
                    onTap: onClear,
                    customBorder: const CircleBorder(),
                    child: Center(
                      child: BrushSign(
                        Sign.plus,
                        size: 18,
                        turns: 0.125,
                        color: colors.secondary,
                      ),
                    ),
                  ),
                ),
              )
            : null,
      ),
    );
  }
}

bool _unanswered(RecordingsListState state, {required bool offline}) =>
    (offline || state.fetchFailed) &&
    (state.view == RecordingsView.missing
        ? state.viewIsEmpty
        : state.view == RecordingsView.all && state.recordings.isEmpty);

EdgeInsets _emptyPadding(BuildContext context) =>
    EdgeInsets.fromLTRB(26, 0, 26, 60 + AppShell.scrollPaddingFor(context));

class _Unanswered extends ConsumerWidget {
  const _Unanswered({required this.offline, required this.missing});

  final bool offline;
  final bool missing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final notifier = ref.read(recordingsListNotifierProvider.notifier);
    if (!missing) {
      return Center(
        child: SingleChildScrollView(
          padding: _emptyPadding(context),
          child: HomeNotLoaded(
            message: offline ? l10n.home_offline : null,
            onRetry: notifier.fetchRecordings,
          ),
        ),
      );
    }
    return EmptyState.sign(
      sign: offline ? Sign.offline : Sign.info,
      tone: EmptyTone.failed,
      padding: _emptyPadding(context),
      title: offline
          ? l10n.recordings_missingOffline
          : l10n.recordings_missingFailed,
      action: offline
          ? AppButton(
              label: l10n.recordings_seeAll,
              tone: HandCutButtonTone.quiet,
              onPressed: () => notifier.setView(RecordingsView.all),
            )
          : AppButton(
              label: l10n.common_retry,
              sign: Sign.again,
              tone: HandCutButtonTone.quiet,
              onPressed: notifier.fetchRecordings,
            ),
    );
  }
}
