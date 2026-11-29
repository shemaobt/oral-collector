// ignore_for_file: only_kit_pieces
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../core/auth/auth_notifier.dart';
import '../../../core/l10n/locale_provider.dart';
import '../../../core/router/navigation.dart';
import '../../../core/router/tab_visits.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens.dart';
import '../../../shared/preview_helpers.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../../../shared/widgets/app_shell.dart';
import '../../../shared/widgets/locale_picker_sheet.dart';
import '../../../shared/widgets/status_banner.dart';
import '../../genre/presentation/notifiers/genre_notifier.dart';
import '../../project/presentation/create_project_dialog.dart';
import '../../project/presentation/notifiers/project_notifier.dart';
import '../../project/presentation/notifiers/stats_notifier.dart';
import '../../recording/data/services/recovery_coordinator.dart';
import '../../recording/presentation/notifiers/recording_session_notifier.dart';
import '../../recording/presentation/notifiers/recordings_list_notifier.dart';
import '../../recording/presentation/widgets/unsaved_recordings_sheet.dart';
import '../../sync/presentation/notifiers/sync_notifier.dart';
import 'notifiers/home_notifier.dart';
import 'widgets/expandable_record_fab.dart';
import 'widgets/falta_fazer.dart';
import 'widgets/genre_card.dart';
import 'widgets/hero_genre_card.dart';
import 'widgets/home_top.dart';
import 'widgets/internet_line.dart';
import 'widgets/no_project_card.dart';
import 'widgets/project_switcher_sheet.dart';

const double _sectionGap = 18;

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

  @override
  void refreshOnReturn() {
    ref.read(homeNotifierProvider.notifier).refreshAll();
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
          constraints: const BoxConstraints(maxWidth: 600),
          builder: (_) => const LocalePickerSheet(),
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

  Future<void> _refresh() async {
    await ref.read(homeNotifierProvider.notifier).refreshAll();
    if (!ref.read(syncNotifierProvider).isOnline) return;
    ref.read(genreNotifierProvider.notifier).invalidate();
    await Future.wait([
      ref.read(projectNotifierProvider.notifier).fetchProjects(),
      ref.read(genreNotifierProvider.notifier).fetchGenres(),
    ]);
    _fetchStatsIfNeeded();
  }

  void _showProjectSwitcher(BuildContext context) {
    showAppSheet(
      context: context,
      constraints: const BoxConstraints(maxWidth: 600),
      builder: (_) => ProjectSwitcherSheet(
        onNewProject: () async {
          final created = await showCreateProjectSheet(context);
          if (created == true && mounted) {
            unawaited(
              ref.read(projectNotifierProvider.notifier).fetchProjects(),
            );
          }
        },
      ),
    );
  }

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
    final l10n = AppLocalizations.of(context);
    final projectState = ref.watch(projectNotifierProvider);
    final genreState = ref.watch(genreNotifierProvider);
    final statsState = ref.watch(statsNotifierProvider);
    final authState = ref.watch(authNotifierProvider);
    final homeState = ref.watch(homeNotifierProvider);
    final activeProject = projectState.activeProject;
    final hasNoProjects =
        !projectState.isLoading && projectState.projects.isEmpty;
    final theme = Theme.of(context);
    final colors = AppColors.of(context);

    // Re-fetch remote data when connectivity is restored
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

    final user = authState.currentUser;

    final fabOffset = AppShell.fabBottomOffset(context);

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
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  SpacingScale.s20,
                  MediaQuery.of(context).padding.top + 6,
                  SpacingScale.s20,
                  0,
                ),
                child: HomeTop(
                  projectName: activeProject?.name,
                  displayName: user?.displayName,
                  email: user?.email,
                  avatarUrl: user?.avatarUrl,
                  onSwitchProject: () => _showProjectSwitcher(context),
                  onOpenProfile: () => context.go('/profile'),
                ),
              ),
            ),

            if (hasNoProjects)
              SliverToBoxAdapter(child: StatusBanner.noProject(l10n)),

            if (activeProject != null)
              SliverToBoxAdapter(
                child: Consumer(
                  builder: (context, ref, _) {
                    final falta = FaltaFazer(
                      padding: const EdgeInsets.fromLTRB(
                        SpacingScale.s20,
                        _sectionGap,
                        SpacingScale.s20,
                        0,
                      ),
                      unsavedCount: ref
                          .watch(interruptedSessionsProvider)
                          .length,
                      notSentCount: homeState.notSentCount,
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
                        await ref
                            .read(homeNotifierProvider.notifier)
                            .refreshAll();
                      },
                      onComplete: _openRecordings,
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
              )
            else if (!projectState.isLoading)
              SliverToBoxAdapter(
                child: NoProjectCard(onBrowse: () => context.go('/projects')),
              ),

            if (projectState.isLoading && activeProject == null)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: SpacingScale.s16),
                      Text(l10n.home_loadingProjects),
                    ],
                  ),
                ),
              )
            else if (activeProject != null && genreState.genres.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: _GenresHeader(genreCount: genreState.genres.length),
              ),

              SliverToBoxAdapter(
                child: HeroGenreCard(
                  genre: genreState.genres.first,
                  genreStat: statsState.genreStats[genreState.genres.first.id],
                  onTap: () => openScreen<void>(
                    context,
                    ref,
                    '/genre/${genreState.genres.first.id}',
                  ),
                ),
              ),

              if (genreState.genres.length > 1)
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    SpacingScale.s16,
                    0,
                    SpacingScale.s16,
                    AppShell.scrollPaddingFor(context),
                  ),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 220,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.88,
                        ),
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final realIndex = index + 1;
                      final genre = genreState.genres[realIndex];
                      final stat = statsState.genreStats[genre.id];
                      return GenreCard(
                        genre: genre,
                        genreStat: stat,
                        colorIndex: realIndex,
                        onTap: () => openScreen<void>(
                          context,
                          ref,
                          '/genre/${genre.id}',
                        ),
                      );
                    }, childCount: genreState.genres.length - 1),
                  ),
                ),
            ] else if (activeProject != null &&
                genreState.genres.isEmpty &&
                !genreState.isLoading)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        LucideIcons.layoutGrid,
                        size: 56,
                        color: colors.secondary.withValues(alpha: 0.5),
                      ),
                      const SizedBox(height: SpacingScale.s16),
                      Text(
                        l10n.home_noGenres,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: colors.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else if (genreState.isLoading)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: SpacingScale.s16),
                      Text(l10n.home_loadingGenres),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _GenresHeader extends StatelessWidget {
  const _GenresHeader({required this.genreCount});

  final int genreCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        SpacingScale.s20,
        _sectionGap,
        SpacingScale.s20,
        0,
      ),
      child: Row(
        children: [
          Text(
            l10n.home_genres,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: SpacingScale.s8,
              vertical: SpacingScale.s4,
            ),
            decoration: BoxDecoration(
              color: colors.foreground.withValues(alpha: isDark ? 0.12 : 0.08),
              borderRadius: BorderRadius.circular(RadiusScale.r8),
            ),
            child: Text(
              '$genreCount',
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
