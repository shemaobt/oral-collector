import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/platform/file_ops.dart' as file_ops;
import '../../core/router/navigation.dart';
import '../../core/router/tab_visits.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/tokens.dart';
import '../../features/auth/data/providers/role_provider.dart';
import '../../features/project/presentation/notifiers/project_notifier.dart';
import '../../features/recording/presentation/notifiers/interrupted_sessions_notifier.dart';
import '../../features/recording/presentation/notifiers/recording_session_notifier.dart';
import '../../features/recording/presentation/notifiers/recording_session_state.dart';
import '../../features/recording/presentation/save_recording/save_recording_notifier.dart';
import '../../features/recording/presentation/widgets/leave_recording_dialog.dart';
import '../../features/recording/presentation/widgets/reduced_quality_notice.dart';
import '../../features/screen_tips/presentation/screen_tip_for.dart';
import '../../features/screen_tips/presentation/seen_tips_notifier.dart';
import '../../features/sync/presentation/notifiers/sync_notifier.dart';
import '../../l10n/app_localizations.dart';
import 'app_shell/floating_nav_bar.dart';
import 'app_shell/recording_band.dart';
import 'app_shell/tab_item.dart';
import 'app_shell/web_sidebar.dart';
import 'brush_sign.dart';
import 'hand_cut_button_style.dart';
import 'pinned_foot.dart';
import 'quick_notice.dart';

final recordTabActionProvider = StateProvider<Future<void> Function()?>(
  (_) => null,
);

final recordingsSearchFocusProvider = Provider<FocusNode>((ref) {
  final node = FocusNode();
  ref.onDispose(node.dispose);
  return node;
});

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const double scrollBottomPadding = 124;
  static const double wideBreakpoint = 1024;

  static double scrollPaddingFor(BuildContext context) {
    if (MediaQuery.of(context).size.width >= wideBreakpoint) return 40.0;
    final pill = context.dependOnInheritedWidgetOfExactType<_PillGap>();
    if (pill == null) return scrollBottomPadding;
    final gap = pill.gap;
    return gap == null ? 40.0 : 100 + gap;
  }

  static double fabBottomOffset(BuildContext context) {
    if (MediaQuery.of(context).size.width >= wideBreakpoint) return 70.0;
    final safePadding = MediaQuery.of(context).padding.bottom;
    return 68.0 + 6 + (safePadding > 0 ? safePadding - 16 : 2) + 16;
  }

  static List<TabItem> _allTabs(AppLocalizations l10n) => [
    TabItem(path: '/home', label: l10n.nav_home, sign: Sign.home),
    _recordTab(l10n),
    TabItem(path: '/recordings', label: l10n.nav_recordings, sign: Sign.layers),
    _profileTab(l10n),
  ];

  static TabItem _recordTab(AppLocalizations l10n) =>
      TabItem(path: '/record', label: l10n.nav_record, sign: Sign.mic);

  static TabItem _profileTab(AppLocalizations l10n) =>
      TabItem(path: '/profile', label: l10n.nav_profile, sign: Sign.person);

  static const _phonePaths = {'/home', '/record', '/recordings'};

  static List<TabItem> _mobileTabs(AppLocalizations l10n) =>
      _allTabs(l10n).where((tab) => _phonePaths.contains(tab.path)).toList();

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

bool _onRecordingScreen(BuildContext context) =>
    GoRouterState.of(context).uri.path == '/record';

int _indexOfSection(List<TabItem> tabs, ShellTab? section, int fallback) {
  final index = tabs.indexWhere((tab) => tab.tab == section);
  return index < 0 ? fallback : index;
}

class _AppShellState extends ConsumerState<AppShell> {
  late Map<ShellTab, int> _visits = {_tabInUse: 1};
  Map<ShellTab, int> _arrivals = const {};
  bool _tapping = false;
  ShellTab? _section;
  final _sections = <ShellTab, ShellTab>{};
  bool _enteredBranch = false;
  bool _enteredByTap = false;
  final _pinned = PinnedFootRegistry();

  void _onPinnedFoot() => setState(() {});

  @override
  void dispose() {
    _pinned.dispose();
    super.dispose();
  }

  ShellTab get _tabInUse =>
      ShellTab.values[widget.navigationShell.currentIndex];

  @override
  void initState() {
    super.initState();
    _pinned.addListener(_onPinnedFoot);
    Future.microtask(_loadProjects);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(recordTabActionProvider.notifier).state = _recordFromTab;
    });
  }

  void _loadProjects() {
    if (!mounted || !ref.read(syncNotifierProvider).isOnline) return;
    unawaited(ref.read(projectNotifierProvider.notifier).fetchProjects());
  }

  Future<void> _recordFromTab() async {
    if (!mounted) return;
    await _navigateToTab(AppShell._recordTab(AppLocalizations.of(context)));
  }

  @override
  void didUpdateWidget(AppShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.navigationShell.currentIndex !=
        oldWidget.navigationShell.currentIndex) {
      _visits = _bump(_visits);
      _enteredBranch = true;
      _enteredByTap = _tapping;
      if (!_tapping) _arrivals = _bump(_arrivals);
      _tapping = false;
    }
  }

  ShellTab? _sectionAt(String path) {
    final branch = _tabInUse;
    final root = rootSectionAt(path);
    final entered = _enteredBranch;
    _enteredBranch = false;
    if (root != null) return _sections[branch] = root;
    if (entered && !_enteredByTap) {
      return _sections[branch] = _section ?? defaultSectionAt(path);
    }
    return _sections[branch] ??= defaultSectionAt(path);
  }

  Map<ShellTab, int> _bump(Map<ShellTab, int> counts) => {
    ...counts,
    _tabInUse: (counts[_tabInUse] ?? 0) + 1,
  };

  Future<void> _navigateToTab(TabItem tab) async {
    ref.read(recordingsSearchFocusProvider).unfocus();
    final state = ref.read(recordingSessionNotifierProvider);
    final l10n = AppLocalizations.of(context);
    final web = ref.read(isWebPlatformProvider);
    final form = _waitingForm;
    if (form?.discarding ?? false) return;
    final sending = form?.sending ?? false;
    if (state.isFinalizing || sending) {
      showQuickNotice(
        context,
        l10n.recording_savingPleaseWait,
        sign: Sign.info,
      );
      return;
    }
    if (state.hasFinalizationError && !web) {
      unawaited(context.push('/record'));
      return;
    }
    if (state.hasFinalizationError && _onRecordingScreen(context)) {
      ref
          .read(recordingSessionNotifierProvider.notifier)
          .dismissFinalizationError();
    }

    final pendingResult = ref.read(pendingRecordingDecisionProvider);
    if (pendingResult != null) {
      final sessionId = pendingResult.sessionId;
      if (sessionId != null) {
        await ref
            .read(interruptedSessionsNotifierProvider.notifier)
            .keepForLater(sessionId);
      } else {
        if (!await showLeaveRecordingDialog(context)) return;
        try {
          await file_ops.deleteFile(pendingResult.filePath);
        } catch (_) {}
      }
      if (!mounted) return;
      ref.read(pendingRecordingDecisionProvider.notifier).state = null;
    }

    if (!mounted) return;
    if (tab.tab == ShellTab.record && !ref.read(isWebPlatformProvider)) {
      unawaited(context.push('/record'));
      return;
    }
    final shell = widget.navigationShell;
    final branch = tab.tab.index;
    if (branch >= shell.route.branches.length) return context.go(tab.path);
    _tapping = branch != shell.currentIndex;
    if (tab.tab == ShellTab.record) {
      ref.read(takeAskedProvider.notifier).state = true;
      ref.read(recordOriginProvider.notifier).state = GoRouter.of(
        context,
      ).routerDelegate.currentConfiguration.uri.toString();
    }
    shell.goBranch(
      branch,
      initialLocation:
          branch == shell.currentIndex || tab.tab == ShellTab.record,
    );
  }

  void _openFormOfStopFromOutside(
    RecordingResult? _,
    RecordingResult? stopped,
  ) {
    final router = GoRouter.of(context);
    final path =
        router.routerDelegate.currentConfiguration.last.matchedLocation;
    if (stopped == null || ref.read(isWebPlatformProvider)) return;
    if (path == '/record') return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(recordingSessionNotifierProvider.notifier).acknowledgeAutoStop();
      noticeReducedQuality(context, stopped);
      unawaited(router.push('/record', extra: stopped));
    });
  }

  SaveRecordingState? get _waitingForm {
    final waiting = ref.read(pendingRecordingDecisionProvider);
    if (waiting == null || !ref.exists(saveRecordingProvider(waiting))) {
      return null;
    }
    return ref.read(saveRecordingProvider(waiting));
  }

  List<TabItem> _buildWebTabs(AppLocalizations l10n) {
    final tabs = AppShell._mobileTabs(
      l10n,
    ).where((tab) => tab.path != '/record').toList();
    if (ref.read(isPlatformAdminProvider)) {
      tabs.add(
        TabItem(
          path: '/admin',
          label: l10n.profile_administration,
          sign: Sign.shield,
        ),
      );
    }
    return tabs;
  }

  Widget _shellWithVisits() => TabVisits(
    counts: _visits,
    arrivals: _arrivals,
    child: widget.navigationShell,
  );

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final l10n = AppLocalizations.of(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final isWide = screenWidth >= AppShell.wideBreakpoint;

    ref.watch(roleNotifierProvider);
    ref.listen(syncNotifierProvider.select((s) => s.isOnline), (was, now) {
      if (now && was == false) _loadProjects();
    });
    ref.listen<RecordingResult?>(
      recordingSessionNotifierProvider.select((s) => s.autoStoppedResult),
      _openFormOfStopFromOutside,
    );

    final recordOff = ref.watch(
      projectNotifierProvider.select((s) => s.activeProject == null),
    );
    final formUp =
        ref.watch(pendingRecordingDecisionProvider) != null &&
        !ref.watch(isWebPlatformProvider);
    final mobileTabs = AppShell._mobileTabs(l10n);
    final tabs = isWide ? _buildWebTabs(l10n) : mobileTabs;
    _section = _sectionAt(GoRouterState.of(context).uri.path);
    final selectedIndex = _indexOfSection(tabs, _section, isWide ? -1 : 0);

    final elapsed = ref.watch(
      recordingSessionNotifierProvider.select(
        (s) => s.isInProgress ? s.elapsed : null,
      ),
    );

    final covered = ref.watch(countCoverProvider);

    if (isWide) {
      return _hosted(
        Scaffold(
          body: QuickNoticeFloor(
            menuWidth: WebSidebar.width,
            child: Row(
              children: [
                Stack(
                  children: [
                    ExcludeFocus(
                      excluding: covered,
                      child: ExcludeSemantics(
                        excluding: covered,
                        child: WebSidebar(
                          tabs: tabs,
                          selectedIndex: selectedIndex,
                          onTabTapped: (index) => _navigateToTab(tabs[index]),
                          onRecord: () =>
                              _navigateToTab(AppShell._recordTab(l10n)),
                          recordOff: recordOff,
                          elapsed: elapsed,
                          onOpenProfile: () =>
                              _navigateToTab(AppShell._profileTab(l10n)),
                          profileSelected: _section == ShellTab.profile,
                        ),
                      ),
                    ),
                    if (covered)
                      Positioned.fill(
                        child: ColoredBox(color: colors.background),
                      ),
                  ],
                ),
                Expanded(
                  child: Semantics(container: true, child: _shellWithVisits()),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final barless =
        ref.watch(isWebPlatformProvider) &&
        !barPlaceAt(GoRouterState.of(context).uri.path);
    final barShown =
        !barless && !formUp && !_onRecordingScreen(context) && !_pinned.any;

    return _hosted(
      Scaffold(
        extendBody: true,
        body: _PillGap(
          gap: barless
              ? null
              : FloatingNavBar.bottomGap(MediaQuery.of(context)),
          child: QuickNoticeFloor(
            child: Builder(
              builder: (context) => _underBand(
                MediaQuery.of(context),
                barShown ? elapsed : null,
                () => _navigateToTab(mobileTabs[1]),
              ),
            ),
          ),
        ),
        bottomNavigationBar: barShown
            ? FloatingNavBar(
                wrapRecord: (disc) => ScreenTipFor(
                  tip: TipPlace.home,
                  sign: Sign.mic,
                  title: l10n.tips_homeTitle,
                  message: l10n.tips_homeMessage,
                  enabled: _section == ShellTab.home && !recordOff,
                  child: disc,
                ),
                tabs: mobileTabs,
                selectedIndex: _indexOfSection(mobileTabs, _section, 0),
                onTabTapped: (index) => _navigateToTab(mobileTabs[index]),
                colors: colors,
                recordOff: recordOff,
                recording: elapsed != null,
              )
            : null,
      ),
    );
  }

  Widget _hosted(Widget child) =>
      PinnedFootHost(registry: _pinned, child: child);

  Widget _underBand(
    MediaQueryData media,
    Duration? elapsed,
    VoidCallback onBand,
  ) {
    final screenTop = elapsed == null ? media.padding.top : SpacingScale.s8;
    return Column(
      children: [
        if (elapsed == null)
          const SizedBox.shrink()
        else
          Padding(
            padding: EdgeInsets.fromLTRB(
              SpacingScale.s20,
              media.padding.top + 6,
              SpacingScale.s20,
              HandCutButtonSize.band.shadowOffset.dy,
            ),
            child: RecordingBand(elapsed: elapsed, onTap: onBand),
          ),
        Expanded(
          child: MediaQuery(
            data: media.copyWith(
              padding: media.padding.copyWith(top: screenTop),
              viewPadding: media.viewPadding.copyWith(top: screenTop),
            ),
            child: Semantics(container: true, child: _shellWithVisits()),
          ),
        ),
      ],
    );
  }
}

class _PillGap extends InheritedWidget {
  const _PillGap({required this.gap, required super.child});

  final double? gap;

  @override
  bool updateShouldNotify(_PillGap oldWidget) => oldWidget.gap != gap;
}
