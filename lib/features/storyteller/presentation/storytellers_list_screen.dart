import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_notifier.dart';
import '../../../core/router/navigation.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/arrive.dart';
import '../../../shared/widgets/brush_sign.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/row_group.dart';
import '../../../shared/widgets/screen_foot.dart';
import '../../../shared/widgets/screen_header.dart';
import '../../../shared/widgets/still_rows.dart';
import '../../../shared/widgets/updating_line.dart';
import '../../auth/data/providers/role_provider.dart';
import '../../sync/presentation/notifiers/sync_notifier.dart';
import '../domain/entities/storyteller.dart';
import 'notifiers/project_storytellers_notifier.dart';
import 'notifiers/project_storytellers_state.dart';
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
  bool get _isManager => ref
      .read(roleNotifierProvider.notifier)
      .canManageProject(widget.projectId);

  String? get _currentUserId => ref.read(authNotifierProvider).currentUser?.id;

  bool _canEdit(Storyteller st) {
    if (_isManager) return true;
    final userId = _currentUserId;
    return userId != null && st.createdByUserId == userId;
  }

  bool _arriving = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref
          .read(projectStorytellersNotifierProvider.notifier)
          .fetch(widget.projectId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(projectStorytellersNotifierProvider);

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
      checking: state.isLoading && state.storytellers.isNotEmpty,
      child: Scaffold(
        appBar: ScreenHeader(
          title: l10n.storyteller_title,
          onBack: () =>
              popOrGo(context, '/project/${widget.projectId}/settings'),
        ),
        body: Column(
          children: [
            Expanded(child: _body(context, state, l10n)),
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
    );
  }

  Widget _body(
    BuildContext context,
    ProjectStorytellersState state,
    AppLocalizations l10n,
  ) {
    final held = state.storytellers;
    final waiting =
        held.isEmpty &&
        (state.isLoading || state.projectId != widget.projectId);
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
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 124),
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
