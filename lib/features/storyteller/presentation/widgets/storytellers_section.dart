import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/router/navigation.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_tile.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../../shared/widgets/still_rows.dart';
import '../../../auth/data/providers/role_provider.dart';
import '../storyteller_form_location.dart';
import 'project_storytellers.dart';
import 'storyteller_card.dart';

class StorytellersSection extends ConsumerWidget {
  const StorytellersSection({super.key, required this.projectId});

  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final canManage = ref.watch(canManageProjectProvider(projectId));
    return ProjectStorytellers(
      projectId: projectId,
      builder: (context, view) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          SectionHeader(
            title: l10n.storyteller_title,
            trailing: canManage
                ? AppButton(
                    label: l10n.storyteller_createTitle,
                    sign: Sign.plus,
                    tone: HandCutButtonTone.quiet,
                    size: HandCutButtonSize.small,
                    onPressed: () => openScreen<void>(
                      context,
                      ref,
                      storytellerFormLocation(projectId, fromProjectPage: true),
                    ),
                  )
                : null,
          ),
          if (view.waiting)
            const AppTile(padding: EdgeInsets.all(18), child: StillRows())
          else if (view.held.isEmpty)
            EmptyState.sign(
              sign: Sign.people,
              title: l10n.storyteller_empty,
              description: l10n.storyteller_emptyDescription,
              padding: const EdgeInsets.all(26),
            )
          else
            StorytellerCard(
              projectId: projectId,
              storytellers: view.held,
              arriving: view.arriving,
              onProjectPage: true,
            ),
        ],
      ),
    );
  }
}
