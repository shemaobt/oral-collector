import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../core/router/navigation.dart';
import '../../../core/router/tab_visits.dart';
import '../../../core/theme/tokens.dart';
import '../../../shared/preview_helpers.dart';
import '../../../shared/widgets/app_shell.dart';
import '../../../shared/widgets/app_shell/tab_fade.dart';
import '../../../shared/widgets/app_tile.dart';
import '../../../shared/widgets/brush_sign.dart';
import '../../../shared/widgets/error_notice.dart';
import '../../../shared/widgets/quick_notice.dart';
import '../../../shared/widgets/status_banner.dart';
import '../../../shared/widgets/still_rows.dart';
import '../../../shared/widgets/updating_line.dart';
import '../../auth/data/providers/role_provider.dart';
import '../../recording/presentation/notifiers/recording_session_notifier.dart';
import '../../sync/data/providers.dart';
import '../../sync/presentation/notifiers/sync_notifier.dart';
import 'notifiers/admin_notifier.dart';
import 'notifiers/admin_state.dart';
import 'widgets/admin_phone_frame.dart';
import 'widgets/admin_wide_page.dart';
import 'widgets/cleaning_section.dart';
import 'widgets/overview_section.dart';
import 'widgets/projects_section.dart';

@Preview(name: 'Admin Dashboard', wrapper: previewWrapper)
Widget adminDashboardPreview() => const AdminDashboardScreen();

enum _Section { overview, projects, cleaning }

bool _notKnown(AdminState state, AdminPart part, bool offline) =>
    !state.isLoading && (offline || state.failedParts.contains(part));

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen>
    with RefreshOnReturn {
  _Section _selected = _Section.overview;

  @override
  ShellTab get tab => ShellTab.admin;

  @override
  void refreshOnReturn() => unawaited(_refresh());

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final isAdmin = ref.read(isPlatformAdminProvider);
      if (!isAdmin) {
        if (mounted) {
          showErrorNotice(
            context,
            AppLocalizations.of(context).admin_accessRequired,
          );
          popOrGo(context, '/profile');
        }
        return;
      }
      _refresh();
    });
  }

  Future<void> _refresh() async {
    if (!ref.read(isPlatformAdminProvider) ||
        !ref.read(syncNotifierProvider).isOnline) {
      return;
    }
    AdminPart.values.forEach(quickNoticeOf(context).drop);
    await ref.read(adminNotifierProvider.notifier).fetchAll();
  }

  Future<void> _sayFailed(Set<AdminPart> parts) async {
    if (parts.isEmpty) return;
    final reachable = await ref.read(connectivityServiceProvider).isOnline;
    if (!mounted || !reachable || !ref.read(syncNotifierProvider).isOnline) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final onWeb = ref.read(isWebPlatformProvider);
    final retry = QuickNoticeAction(l10n.common_retry, () {
      if (mounted) unawaited(_refresh());
    });
    for (final part in parts) {
      showQuickNotice(
        context,
        switch (part) {
          AdminPart.stats when onWeb => l10n.admin_statsNotLoadedWeb,
          AdminPart.stats => l10n.admin_statsNotLoaded,
          AdminPart.projects when onWeb => l10n.admin_projectsNotLoadedWeb,
          AdminPart.projects => l10n.admin_projectsNotLoaded,
          AdminPart.cleaningQueue when onWeb => l10n.admin_cleaningNotLoadedWeb,
          AdminPart.cleaningQueue => l10n.admin_cleaningNotLoaded,
        },
        tone: QuickNoticeTone.failed,
        action: onWeb ? retry : null,
        key: part,
        uncut: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final adminState = ref.watch(adminNotifierProvider);
    final isWeb = ref.watch(isWebPlatformProvider);
    final wide =
        isWeb && MediaQuery.sizeOf(context).width >= AppShell.wideBreakpoint;
    final isOffline = ref.watch(
      syncNotifierProvider.select((s) => s.connectivityKnown && !s.isOnline),
    );

    ref.listen(
      adminNotifierProvider.select((s) => s.failedParts),
      (_, parts) => _sayFailed(parts),
    );

    ref.listen(syncNotifierProvider.select((s) => s.isOnline), (prev, next) {
      if (next && prev == false) _refresh();
    });

    ref.listen<Object?>(adminNotifierProvider.select((s) => s.error), (
      prev,
      next,
    ) {
      if (next != null && next != prev) {
        showErrorNotice(context, next);
      }
    });

    final labels = {
      _Section.overview: l10n.admin_overview,
      _Section.projects: l10n.admin_projects,
      _Section.cleaning: l10n.admin_cleaning,
    };
    final shown = wide && _selected == _Section.projects
        ? _Section.overview
        : _selected;

    final firstLoad = adminState.isLoading && adminState.stats == null;
    final projectsFailed = adminState.failedParts.contains(AdminPart.projects);
    final offlineBand = StatusBanner(
      sign: Sign.offline,
      text: l10n.admin_offline,
      margin: wide
          ? EdgeInsets.zero
          : const EdgeInsets.only(bottom: SpacingScale.s12),
    );
    final projects = ProjectsSection(
      wide: wide,
      projects: adminState.projects,
      unknown: _notKnown(adminState, AdminPart.projects, isOffline),
      failed: !adminState.isLoading && !isOffline && projectsFailed,
      waiting: adminState.isLoading && adminState.projects.isEmpty,
      onRetry: isWeb ? _refresh : null,
    );
    Widget bodyOf(_Section section) => switch (section) {
      _Section.cleaning when firstLoad && isWeb => const AppTile(
        padding: EdgeInsets.all(18),
        child: StillRows(),
      ),
      _Section.overview => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: wide ? adminWidePartGap : 0,
        children: [
          if (isOffline) offlineBand,
          OverviewSection(
            wide: wide,
            stats: adminState.stats,
            unknown: _notKnown(adminState, AdminPart.stats, isOffline),
          ),
          if (wide) projects,
        ],
      ),
      _Section.projects => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [if (isOffline) offlineBand, projects],
      ),
      _Section.cleaning => CleaningSection(
        recordings: adminState.cleaningQueue,
        waiting: firstLoad,
      ),
    };
    final body = TabFade(
      currentIndex: shown.index,
      children: [
        for (final section in _Section.values)
          wide && section == _Section.projects
              ? const SizedBox.shrink()
              : bodyOf(section),
      ],
    );

    if (wide) {
      return UpdatingLine(
        checking: adminState.isLoading && adminState.stats != null,
        child: AdminWidePage(
          tabs: [labels[_Section.overview]!, labels[_Section.cleaning]!],
          selected: shown == _Section.cleaning ? 1 : 0,
          onTab: (i) => setState(
            () => _selected = i == 0 ? _Section.overview : _Section.cleaning,
          ),
          onRefresh: _refresh,
          child: body,
        ),
      );
    }

    return UpdatingLine(
      checking: adminState.isLoading && adminState.stats != null,
      child: AdminPhoneFrame(
        tabs: [for (final s in _Section.values) labels[s]!],
        selected: _selected.index,
        onTab: (i) => setState(() => _selected = _Section.values[i]),
        onRefresh: _refresh,
        child: body,
      ),
    );
  }
}
