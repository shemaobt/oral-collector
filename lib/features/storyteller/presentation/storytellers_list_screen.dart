import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_notifier.dart';
import '../../../core/router/navigation.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/arrive.dart';
import '../../../shared/widgets/brush_sign.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/pinned_foot.dart';
import '../../../shared/widgets/row_group.dart';
import '../../../shared/widgets/screen_foot.dart';
import '../../../shared/widgets/screen_header.dart';
import '../../../shared/widgets/still_rows.dart';
import '../../../shared/widgets/updating_line.dart';
import '../../auth/data/providers/role_provider.dart';
import '../../sync/presentation/notifiers/sync_notifier.dart';
import '../domain/entities/storyteller.dart';
import 'notifiers/project_storytellers_notifier.dart';
import 'widgets/storyteller_row.dart';

class StorytellersListScreen extends ConsumerStatefulWidget {
  const StorytellersListScreen({super.key, required this.projectId});

  final String projectId;

  @override
  ConsumerState<StorytellersListScreen> createState() =>
      _StorytellersListScreenState();
}

class _StorytellersListScreenState
    extends ConsumerState<StorytellersListScreen> {
  String? get _currentUserId => ref.read(authNotifierProvider).currentUser?.id;

  bool _canEdit(Storyteller st) {
    if (ref.watch(canManageProjectProvider(widget.projectId))) return true;
    final userId = _currentUserId;
    return userId != null && st.createdByUserId == userId;
  }

  bool _arriving = false;
  bool _asking = true;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      unawaited(
        ref
            .read(roleNotifierProvider.notifier)
            .fetchRoleForProject(widget.projectId),
      );
      await ref
          .read(projectStorytellersNotifierProvider.notifier)
          .fetch(widget.projectId);
      if (mounted) setState(() => _asking = false);
    });
  }

  bool _shown = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final shown = TickerMode.valuesOf(context).enabled;
    if (shown && !_shown) Future.microtask(_takeBackProject);
    _shown = shown;
  }

  void _takeBackProject() {
    if (!mounted) return;
    final held = ref.read(projectStorytellersNotifierProvider).projectId;
    if (held == widget.projectId) return;
    ref
        .read(projectStorytellersNotifierProvider.notifier)
        .fetch(widget.projectId);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(projectStorytellersNotifierProvider);
    final own = state.projectId == widget.projectId;
    final held = own ? state.storytellers : const <Storyteller>[];

    ref.listen<String?>(
      projectStorytellersNotifierProvider.select((s) => s.projectId),
      (_, next) {
        if (TickerMode.valuesOf(context).enabled) _takeBackProject();
      },
    );

    ref.listen<bool>(
      projectStorytellersNotifierProvider.select((s) => s.isLoading),
      (wasLoading, loading) {
        if (wasLoading != true || loading) return;
        _arriving = true;
        WidgetsBinding.instance.addPostFrameCallback((_) => _arriving = false);
      },
    );

    ref.listen<bool>(syncNotifierProvider.select((s) => s.isOnline), (
      prev,
      next,
    ) {
      if (next && prev == false) {
        ref
            .read(projectStorytellersNotifierProvider.notifier)
            .fetch(widget.projectId);
      }
    });

    return UpdatingLine(
      checking: state.isLoading && held.isNotEmpty,
      child: PinnedFoot(
        child: Scaffold(
          appBar: ScreenHeader(
            title: l10n.storyteller_title,
            onBack: () =>
                popOrGo(context, '/project/${widget.projectId}/settings'),
          ),
          body: Column(
            children: [
              Expanded(
                child: _body(context, held, state.isLoading || !own, l10n),
              ),
              ScreenFoot(
                children: [
                  AppButton(
                    label: l10n.storyteller_createTitle,
                    sign: Sign.plus,
                    onPressed: () => openScreen<void>(
                      context,
                      ref,
                      '/project/${widget.projectId}/storytellers/new',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    List<Storyteller> held,
    bool loading,
    AppLocalizations l10n,
  ) {
    final waiting = held.isEmpty && (loading || _asking);
    if (held.isEmpty && !waiting) {
      return EmptyState.sign(
        sign: Sign.people,
        title: l10n.storyteller_empty,
        description: l10n.storyteller_emptyDescription,
        padding: const EdgeInsets.fromLTRB(26, 0, 26, 60),
      );
    }
    return RefreshIndicator.noSpinner(
      onRefresh: () => ref
          .read(projectStorytellersNotifierProvider.notifier)
          .fetch(widget.projectId),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
        children: [
          ArriveSwap(waiting: waiting, shapes: const StillRows()),
          if (held.isNotEmpty)
            RowGroup(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              children: [
                for (final (i, st) in held.indexed)
                  Arrive(
                    turn: _arriving ? i : null,
                    child: StorytellerRow(
                      storyteller: st,
                      onTap: _canEdit(st)
                          ? () => openScreen<void>(
                              context,
                              ref,
                              '/project/${widget.projectId}/storytellers/${st.id}/edit',
                            )
                          : null,
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
