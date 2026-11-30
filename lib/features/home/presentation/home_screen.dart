import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_notifier.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/l10n/locale_provider.dart';
import '../../../core/router/navigation.dart';
import '../../../core/router/tab_visits.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens.dart';
import '../../../shared/preview_helpers.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../../../shared/widgets/app_shell.dart';
import '../../../shared/widgets/arrive.dart';
import '../../../shared/widgets/clay_bar.dart';
import '../../../shared/widgets/locale_picker_sheet.dart';
import '../../../shared/widgets/updating_line.dart';
import '../../genre/presentation/notifiers/genre_notifier.dart';
import '../../invite/presentation/notifiers/invite_notifier.dart';
import '../../project/presentation/create_project_dialog.dart';
import '../../project/presentation/notifiers/project_notifier.dart';
import '../../project/presentation/notifiers/project_state.dart';
import '../../project/presentation/notifiers/stats_notifier.dart';
import '../../recording/data/services/recovery_coordinator.dart';
import '../../recording/presentation/notifiers/recording_session_notifier.dart';
import '../../recording/presentation/notifiers/recordings_list_notifier.dart';
import '../../recording/presentation/widgets/unsaved_recordings_sheet.dart';
import '../../sync/presentation/notifiers/sync_notifier.dart';
import 'notifiers/home_notifier.dart';
import 'notifiers/home_state.dart';
import 'notifiers/latest_recordings_provider.dart';
import 'widgets/expandable_record_fab.dart';
import 'widgets/falta_fazer.dart';
import 'widgets/genres_hours_card.dart';
import 'widgets/home_not_loaded.dart';
import 'widgets/home_still_shapes.dart';
import 'widgets/home_top.dart';
import 'widgets/internet_line.dart';
import 'widgets/invitation_card.dart';
import 'widgets/latest_recordings.dart';
import 'widgets/no_project_home.dart';
import 'widgets/project_switcher_sheet.dart';

const double _sectionGap = 18;
typedef _Load = ({bool waiting, bool failed, bool noProject});

_Load _loadOf(ProjectState project, {required bool knownOffline}) {
  final held = project.activeProject != null;
  final answered = project.lastFetched != null;
  final failed =
      !held &&
      !answered &&
      !project.isLoading &&
      project.cacheRead &&
      (project.error != null || knownOffline);
  return (
    waiting: !held && !answered && !failed,
    failed: failed,
    noProject: !held && answered && project.projects.isEmpty,
  );
}

const _sectionPadding = EdgeInsets.fromLTRB(
  SpacingScale.s20,
  _sectionGap,
  SpacingScale.s20,
  0,
);
const _wideSection = EdgeInsetsDirectional.fromSTEB(28, 22, 12, 0);
const double _wideGap = 22;

@Preview(name: 'Home Screen', wrapper: previewWrapper)
Widget homeScreenPreview() => const HomeScreen();

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> with RefreshOnReturn {
  @override
  ShellTab get tab => ShellTab.home;

  bool _pulling = false;
  bool _genresWaited = false;
  bool _latestWaited = false;

  @override
  void refreshOnReturn() {
    ref.read(homeNotifierProvider.notifier).refreshAll();
    ref.invalidate(latestRecordingsOfProvider);
    _fetchRemoteData();
  }

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(homeNotifierProvider.notifier).refreshAll();
      _fetchAndAskLocale();
    });
  }

  void _fetchAndAskLocale() => _fetchRemoteData().then((fetched) {
    if (fetched) _checkFirstLoginLocale();
  });

  Future<bool> _fetchRemoteData() {
    if (!ref.read(syncNotifierProvider).isOnline) return Future.value(false);
    return _askServer();
  }

  Future<bool> _askServer() {
    ref.read(inviteNotifierProvider.notifier).fetchInvites();
    return ref.read(projectNotifierProvider.notifier).fetchProjects().then((_) {
      if (!mounted) return false;
      ref.read(genreNotifierProvider.notifier).fetchGenres();
      _fetchStatsIfNeeded();
      return true;
    });
  }

  void _checkFirstLoginLocale() {
    if (!mounted) return;
    final hasPreference = ref.read(localeProvider) != null;
    if (!hasPreference) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showAppSheet(
          context: context,
          isDismissible: false,
          isScrollControlled: true,
          useRootNavigator: true,
          scrollable: false,
          constraints: const BoxConstraints(maxWidth: 600),
          builder: (_) => const LocalePickerSheet(closable: false),
        );
      });
    }
  }

  void _fetchStatsIfNeeded() {
    if (!ref.read(syncNotifierProvider).isOnline) return;
    final activeProject = ref.read(projectNotifierProvider).activeProject;
    if (activeProject != null) {
      ref
          .read(statsNotifierProvider.notifier)
          .fetchGenreStats(activeProject.id);
    }
  }

  Future<void> _pull() async {
    setState(() => _pulling = true);
    await _refresh();
    if (mounted) setState(() => _pulling = false);
  }

  Future<void> _refresh() async {
    ref.invalidate(latestRecordingsOfProvider);
    await ref.read(homeNotifierProvider.notifier).refreshAll();
    if (!ref.read(syncNotifierProvider).isOnline) return;
    ref.read(genreNotifierProvider.notifier).invalidate();
    try {
      await Future.wait([
        ref.read(inviteNotifierProvider.notifier).fetchInvites(),
        ref.read(projectNotifierProvider.notifier).fetchProjects(),
        ref.read(genreNotifierProvider.notifier).fetchGenres(),
      ]);
    } on AppException {
      return;
    }
    _fetchStatsIfNeeded();
  }

  Future<void> _createProject(BuildContext context) async {
    final created = await showCreateProjectSheet(context);
    if (created == true && mounted) {
      unawaited(ref.read(projectNotifierProvider.notifier).fetchProjects());
    }
  }

  void _showProjectSwitcher(BuildContext context) {
    showAppSheet(
      context: context,
      scrollable: false,
      constraints: const BoxConstraints(maxWidth: 600),
      builder: (_) =>
          ProjectSwitcherSheet(onNewProject: () => _createProject(context)),
    );
  }

  FaltaFazer _falta(
    BuildContext context,
    WidgetRef ref,
    HomeState homeState,
    EdgeInsetsGeometry padding,
  ) => FaltaFazer(
    padding: padding,
    unsavedCount: ref.watch(interruptedSessionsProvider).length,
    notSentCount: homeState.notSentCount,
    notFinishedCount: homeState.notFinishedCount,
    incompleteCount: homeState.incompleteCount,
    onSave: () => UnsavedRecordingsSheet.show(
      context,
      onSessionResumed: () => context.go('/quick-record'),
    ),
    onResolve: () async {
      if (homeState.notSentCount > 1) {
        return _openRecordings();
      }
      await openScreen<void>(
        context,
        ref,
        '/recording/${homeState.notSentIds.single}',
      );
      await ref.read(homeNotifierProvider.notifier).refreshAll();
    },
    onComplete: _openRecordings,
    onContinue: _openRecordings,
  );

  static Widget _wideGenresRow(
    FaltaFazer falta,
    Widget genres, {
    required bool waiting,
  }) {
    const still = HomeStillCard(padding: EdgeInsets.zero);
    return _wideRow(
      falta.isEmpty ? (waiting ? still : null) : falta,
      waiting ? still : genres,
    );
  }

  static Widget _wideRow(Widget? start, Widget end) => Padding(
    padding: _wideSection,
    child: IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _wideGap,
        children: [
          if (start != null) Expanded(flex: 11, child: start),
          Expanded(flex: 10, child: end),
        ],
      ),
    ),
  );

  void _openRecordings() {
    unawaited(
      ref
          .read(recordingsListNotifierProvider.notifier)
          .clearAllFilters(clearSearch: true),
    );
    context.go('/recordings');
  }

  @override
  Widget build(BuildContext context) {
    final projectState = ref.watch(projectNotifierProvider);
    final load = _loadOf(
      projectState,
      knownOffline: ref.watch(
        syncNotifierProvider.select((s) => s.connectivityKnown && !s.isOnline),
      ),
    );
    return UpdatingLine(
      checking:
          !load.waiting &&
          (_pulling ||
              projectState.isLoading ||
              ref.watch(statsNotifierProvider.select((s) => s.isLoading))),
      child: _scaffold(context, load),
    );
  }

  bool _genresWaiting(bool waiting) {
    final activeId = ref.watch(projectNotifierProvider).activeProject?.id;
    final genreState = ref.watch(genreNotifierProvider);
    final statsState = ref.watch(statsNotifierProvider);
    return waiting ||
        (activeId != null &&
            ((genreState.genres.isEmpty && genreState.isLoading) ||
                (statsState.answeredFor != activeId && statsState.isLoading)));
  }

  void _listen() {
    ref.listen(syncNotifierProvider.select((s) => s.isOnline), (prev, next) {
      if (next && prev == false) {
        _fetchAndAskLocale();
      }
    });

    ref.listen(projectNotifierProvider.select((s) => s.activeProject?.id), (
      prev,
      next,
    ) {
      if (next != null && next != prev) {
        if (ref.read(syncNotifierProvider).isOnline) {
          ref.read(statsNotifierProvider.notifier).fetchGenreStats(next);
        }
        ref.read(homeNotifierProvider.notifier).refreshAll();
      }
    });

    ref.listen(statsNotifierProvider.select((s) => s.genreStats), (_, _) {
      ref.read(homeNotifierProvider.notifier).computeTotals();
    });
  }

  Widget _scaffold(BuildContext context, _Load load) {
    final projectState = ref.watch(projectNotifierProvider);
    final genreState = ref.watch(genreNotifierProvider);
    final statsState = ref.watch(statsNotifierProvider);
    final authState = ref.watch(authNotifierProvider);
    final homeState = ref.watch(homeNotifierProvider);
    final activeProject = projectState.activeProject;
    final (:waiting, :failed, :noProject) = load;
    final genresWaiting = _genresWaiting(waiting);
    _genresWaited |= genresWaiting;
    final colors = AppColors.of(context);
    _listen();

    final user = authState.currentUser;

    final fabOffset = AppShell.fabBottomOffset(context);
    final wide = MediaQuery.sizeOf(context).width >= AppShell.wideBreakpoint;
    final section = wide ? _wideSection : _sectionPadding;
    final wideHeld = wide && activeProject != null;

    return Scaffold(
      floatingActionButton: activeProject != null
          ? Padding(
              padding: EdgeInsets.only(bottom: fabOffset - 70),
              child: ExpandableRecordFab(
                onQuickRecord: () => context.go('/quick-record'),
                onNormalRecord: () => context.go('/record'),
                colors: colors,
              ),
            )
          : null,
      body: RefreshIndicator.noSpinner(
        onRefresh: _pull,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  wide ? 28 : SpacingScale.s20,
                  MediaQuery.of(context).padding.top + (wide ? 20 : 6),
                  wide ? 12 : SpacingScale.s20,
                  0,
                ),
                child: HomeTop(
                  showPerson: !wide,
                  projectName: activeProject?.name,
                  displayName: user?.displayName,
                  email: user?.email,
                  avatarUrl: user?.avatarUrl,
                  onSwitchProject: () => _showProjectSwitcher(context),
                  onOpenProfile: () => context.go('/profile'),
                  standIn: waiting
                      ? const Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: ClayBar(width: 190, height: 26),
                        )
                      : failed
                      ? const SizedBox.shrink()
                      : null,
                ),
              ),
            ),

            SliverPadding(
              padding: wide
                  ? const EdgeInsetsDirectional.only(start: 28, end: 12)
                  : const EdgeInsets.symmetric(horizontal: SpacingScale.s20),
              sliver: const SliverToBoxAdapter(child: InvitationCards()),
            ),

            if (activeProject != null && !wide)
              SliverToBoxAdapter(
                child: Consumer(
                  builder: (context, ref, _) {
                    final falta = _falta(
                      context,
                      ref,
                      homeState,
                      const EdgeInsets.fromLTRB(
                        SpacingScale.s20,
                        _sectionGap,
                        SpacingScale.s20,
                        0,
                      ),
                    );
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        falta,
                        if (!ref.watch(isWebPlatformProvider))
                          InternetLine(
                            padding: EdgeInsets.fromLTRB(
                              SpacingScale.s20,
                              falta.isEmpty ? _sectionGap : 2,
                              SpacingScale.s20,
                              0,
                            ),
                            onOpen: _openRecordings,
                          ),
                      ],
                    );
                  },
                ),
              ),

            if (noProject)
              SliverFillRemaining(
                child: Padding(
                  padding: EdgeInsets.only(
                    bottom: AppShell.scrollPaddingFor(context),
                  ),
                  child: NoProjectHome(
                    onNewProject: () => _createProject(context),
                  ),
                ),
              ),

            if (failed)
              SliverToBoxAdapter(
                child: Padding(
                  padding: section,
                  child: HomeNotLoaded(onRetry: () => unawaited(_askServer())),
                ),
              ),
            SliverToBoxAdapter(
              key: const ValueKey('genres-shapes'),
              child: ArriveSwap(
                waiting: genresWaiting && !wideHeld,
                shapes: wide
                    ? _wideRow(
                        const HomeStillCard(padding: EdgeInsets.zero),
                        const HomeStillCard(padding: EdgeInsets.zero),
                      )
                    : const HomeStillCard(padding: _sectionPadding),
              ),
            ),
            if (activeProject != null && (wide || !genresWaiting))
              SliverToBoxAdapter(
                child: Consumer(
                  builder: (context, ref, _) {
                    final genres = GenresHoursCard(
                      genres: genreState.genres,
                      stats: statsState.genreStats,
                      totalSeconds: homeState.totalDuration,
                      padding: wide ? EdgeInsets.zero : _sectionPadding,
                      fill: wide,
                    );
                    final arrived = Arrive(
                      turn: _genresWaited ? 0 : null,
                      child: genres,
                    );
                    if (!wide) return arrived;
                    final falta = _falta(
                      context,
                      ref,
                      homeState,
                      EdgeInsets.zero,
                    );
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _wideGenresRow(falta, arrived, waiting: genresWaiting),
                        if (!ref.watch(isWebPlatformProvider))
                          InternetLine(
                            padding: _wideSection,
                            onOpen: _openRecordings,
                          ),
                      ],
                    );
                  },
                ),
              ),
            SliverToBoxAdapter(
              key: const ValueKey('latest'),
              child: Consumer(
                builder: (context, ref, _) {
                  final latest = ref.watch(latestRecordingsProvider);
                  final latestWaiting =
                      waiting || (latest.isLoading && !latest.hasValue);
                  _latestWaited |= latestWaiting;
                  final shown = latest.valueOrNull ?? const [];
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ArriveSwap(
                        waiting: latestWaiting,
                        shapes: HomeStillList(padding: section),
                      ),
                      if (!latestWaiting && shown.isNotEmpty)
                        Arrive(
                          turn: _latestWaited ? 1 : null,
                          child: LatestRecordings(
                            recordings: shown,
                            genres: genreState.genres,
                            padding: section,
                            onSeeAll: _openRecordings,
                            onOpen: (id) async {
                              await openScreen<void>(
                                context,
                                ref,
                                '/recording/$id',
                              );
                              if (!context.mounted) return;
                              ref.invalidate(latestRecordingsOfProvider);
                            },
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
            if (!noProject)
              SliverToBoxAdapter(
                child: SizedBox(height: AppShell.scrollPaddingFor(context)),
              ),
          ],
        ),
      ),
    );
  }
}
