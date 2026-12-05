// ignore_for_file: only_kit_pieces
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../core/router/navigation.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens.dart';
import '../../../shared/preview_helpers.dart';
import '../../../shared/widgets/brush_sign.dart';
import '../../../shared/widgets/error_notice.dart';
import '../../../shared/widgets/quick_notice.dart';
import '../../../shared/widgets/status_banner.dart';
import '../../../shared/widgets/updating_line.dart';
import '../../auth/data/providers/role_provider.dart';
import '../../recording/presentation/notifiers/recording_session_notifier.dart';
import '../../sync/data/providers.dart';
import '../../sync/presentation/notifiers/sync_notifier.dart';
import 'notifiers/admin_notifier.dart';
import 'notifiers/admin_state.dart';
import 'widgets/admin_phone_frame.dart';
import 'widgets/cleaning_section.dart';
import 'widgets/genres_section.dart';
import 'widgets/overview_section.dart';
import 'widgets/projects_section.dart';

@Preview(name: 'Admin Dashboard', wrapper: previewWrapper)
Widget adminDashboardPreview() => const AdminDashboardScreen();

enum _Section { overview, projects, genres, cleaning }

const _phoneSections = [
  _Section.overview,
  _Section.projects,
  _Section.cleaning,
];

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
    final colors = AppColors.of(context);
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final adminState = ref.watch(adminNotifierProvider);
    final isWide = MediaQuery.of(context).size.width >= 700;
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

    final sections = {
      _Section.overview: (
        icon: LucideIcons.layoutDashboard,
        label: l10n.admin_overview,
      ),
      _Section.projects: (
        icon: LucideIcons.folderOpen,
        label: l10n.admin_projects,
      ),
      _Section.genres: (icon: LucideIcons.bookOpen, label: l10n.admin_genres),
      _Section.cleaning: (
        icon: LucideIcons.sparkles,
        label: l10n.admin_cleaning,
      ),
    };

    final firstLoad = adminState.isLoading && adminState.stats == null;
    final spins =
        _selected == _Section.genres || _selected == _Section.cleaning;
    final body = spins && firstLoad
        ? const Center(child: CircularProgressIndicator())
        : switch (_selected) {
            _Section.overview => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (isOffline)
                  StatusBanner(
                    sign: Sign.offline,
                    text: l10n.admin_offline,
                    margin: const EdgeInsets.only(bottom: SpacingScale.s12),
                  ),
                OverviewSection(
                  stats: adminState.stats,
                  unknown:
                      !adminState.isLoading &&
                      (isOffline ||
                          adminState.failedParts.contains(AdminPart.stats)),
                ),
              ],
            ),
            _Section.projects => ProjectsSection(
              projects: adminState.projects,
              waiting: firstLoad && adminState.projects.isEmpty,
            ),
            _Section.genres => GenresSection(
              genres: adminState.genres,
              onRefresh: () =>
                  ref.read(adminNotifierProvider.notifier).fetchAll(),
            ),
            _Section.cleaning => CleaningSection(
              recordings: adminState.cleaningQueue,
            ),
          };

    if (!ref.watch(isWebPlatformProvider)) {
      return UpdatingLine(
        checking: adminState.isLoading && adminState.stats != null,
        child: AdminPhoneFrame(
          tabs: [for (final s in _phoneSections) sections[s]!.label],
          onTab: (i) => setState(() => _selected = _phoneSections[i]),
          onRefresh: _refresh,
          child: body,
        ),
      );
    }

    if (isWide) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(LucideIcons.arrowLeft),
            onPressed: () => popOrGo(context, '/profile'),
          ),
          title: Text(l10n.admin_title),
        ),
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _selected.index,
              onDestinationSelected: (index) {
                setState(() => _selected = _Section.values[index]);
              },
              labelType: NavigationRailLabelType.all,
              destinations: sections.values
                  .map(
                    (s) => NavigationRailDestination(
                      icon: Icon(s.icon),
                      label: Text(s.label),
                    ),
                  )
                  .toList(),
            ),
            const VerticalDivider(thickness: 1, width: 1),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refresh,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(SpacingScale.s24),
                  child: body,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              SpacingScale.s24,
              MediaQuery.of(context).padding.top + 16,
              SpacingScale.s24,
              0,
            ),
            child: Text(
              l10n.admin_title,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: SpacingScale.s16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: SpacingScale.s24),
            child: Row(
              children: List.generate(sections.length, (i) {
                final section = sections[_Section.values[i]]!;
                final isSelected = i == _selected.index;
                return Padding(
                  padding: const EdgeInsets.only(right: SpacingScale.s8),
                  child: FilterChip(
                    selected: isSelected,
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          section.icon,
                          size: 16,
                          color: isSelected ? colors.accent : colors.secondary,
                        ),
                        const SizedBox(width: SpacingScale.s8),
                        Text(section.label),
                      ],
                    ),
                    onSelected: (_) =>
                        setState(() => _selected = _Section.values[i]),
                    selectedColor: colors.accent.withValues(alpha: 0.12),
                    labelStyle: theme.textTheme.bodyMedium?.copyWith(
                      color: isSelected ? colors.accent : colors.secondary,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                    showCheckmark: false,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(RadiusScale.r8),
                      side: BorderSide(
                        color: isSelected
                            ? colors.accent.withValues(alpha: 0.3)
                            : colors.border.withValues(alpha: 0.2),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: SpacingScale.s8),

          Expanded(
            child: RefreshIndicator(
              onRefresh: _refresh,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(SpacingScale.s24),
                child: body,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
