import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../core/router/navigation.dart';
import '../../../core/theme/tokens.dart';
import '../../../shared/preview_helpers.dart';
import '../../../shared/widgets/app_shell.dart';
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

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  _Section _selected = _Section.overview;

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
    if (!ref.read(syncNotifierProvider).isOnline) return;
    await ref.read(adminNotifierProvider.notifier).fetchAll();
  }

  Future<void> _sayFailed(Set<AdminPart> parts) async {
    if (parts.isEmpty) return;
    final reachable = await ref.read(connectivityServiceProvider).isOnline;
    if (!mounted || !reachable || !ref.read(syncNotifierProvider).isOnline) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    for (final part in parts) {
      showQuickNotice(
        context,
        switch (part) {
          AdminPart.stats => l10n.admin_statsNotLoaded,
          AdminPart.projects => l10n.admin_projectsNotLoaded,
          AdminPart.cleaningQueue => l10n.admin_cleaningNotLoaded,
        },
        tone: QuickNoticeTone.failed,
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
      if (next && prev == false) {
        ref.read(adminNotifierProvider.notifier).fetchAll();
      }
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
    final projectsUnknown = _notKnown(
      adminState,
      AdminPart.projects,
      isOffline,
    );
    final body = switch (shown) {
      _Section.cleaning when firstLoad && isWeb => const AppTile(
        padding: EdgeInsets.all(18),
        child: StillRows(),
      ),
      _Section.overview => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: wide ? adminWidePartGap : 0,
        children: [
          if (isOffline)
            StatusBanner(
              sign: Sign.offline,
              text: l10n.admin_offline,
              margin: wide
                  ? EdgeInsets.zero
                  : const EdgeInsets.only(bottom: SpacingScale.s12),
            ),
          OverviewSection(
            wide: wide,
            stats: adminState.stats,
            unknown: _notKnown(adminState, AdminPart.stats, isOffline),
          ),
          if (wide)
            ProjectsSection(
              wide: true,
              unknown: projectsUnknown,
              projects: adminState.projects,
              waiting: adminState.isLoading && adminState.projects.isEmpty,
            ),
        ],
      ),
      _Section.projects => ProjectsSection(
        projects: adminState.projects,
        unknown: projectsUnknown,
        waiting: adminState.isLoading && adminState.projects.isEmpty,
      ),
      _Section.cleaning => CleaningSection(
        recordings: adminState.cleaningQueue,
        waiting: firstLoad,
      ),
    };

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
