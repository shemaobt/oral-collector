import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/navigation.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/arrive.dart';
import '../../../shared/widgets/brush_sign.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/pinned_foot.dart';
import '../../../shared/widgets/screen_foot.dart';
import '../../../shared/widgets/screen_header.dart';
import '../../../shared/widgets/still_rows.dart';
import '../../../shared/widgets/updating_line.dart';
import 'widgets/project_storytellers.dart';
import 'widgets/storyteller_card.dart';

class StorytellersListScreen extends ConsumerWidget {
  const StorytellersListScreen({super.key, required this.projectId});

  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ProjectStorytellers(
      projectId: projectId,
      builder: (context, view) => UpdatingLine(
        checking: view.checking,
        child: PinnedFoot(
          child: Scaffold(
            appBar: ScreenHeader(
              title: l10n.storyteller_title,
              onBack: () => popOrGo(context, '/project/$projectId/settings'),
            ),
            body: Column(
              children: [
                Expanded(child: _body(view, l10n)),
                ScreenFoot(
                  children: [
                    AppButton(
                      label: l10n.storyteller_createTitle,
                      sign: Sign.plus,
                      onPressed: () => openScreen<void>(
                        context,
                        ref,
                        '/project/$projectId/storytellers/new',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(StorytellersView view, AppLocalizations l10n) {
    if (view.held.isEmpty && !view.waiting) {
      return EmptyState.sign(
        sign: Sign.people,
        title: l10n.storyteller_empty,
        description: l10n.storyteller_emptyDescription,
        padding: const EdgeInsets.fromLTRB(26, 0, 26, 60),
      );
    }
    return RefreshIndicator.noSpinner(
      onRefresh: view.refetch,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
        children: [
          ArriveSwap(waiting: view.waiting, shapes: const StillRows()),
          if (view.held.isNotEmpty)
            StorytellerCard(
              projectId: projectId,
              storytellers: view.held,
              arriving: view.arriving,
            ),
        ],
      ),
    );
  }
}
