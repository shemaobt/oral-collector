import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/auth/auth_notifier.dart';
import '../../../../core/router/navigation.dart';
import '../../../../shared/widgets/arrive.dart';
import '../../../../shared/widgets/row_group.dart';
import '../../../auth/data/providers/role_provider.dart';
import '../../domain/entities/storyteller.dart';
import '../storyteller_form.dart';
import '../storyteller_form_location.dart';
import 'storyteller_row.dart';

class StorytellerCard extends ConsumerWidget {
  const StorytellerCard({
    super.key,
    required this.projectId,
    required this.storytellers,
    required this.arriving,
    this.onProjectPage = false,
  });

  final String projectId;
  final List<Storyteller> storytellers;
  final bool arriving;
  final bool onProjectPage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final manager = ref.watch(canManageProjectProvider(projectId));
    final userId = ref.watch(
      authNotifierProvider.select((s) => s.currentUser?.id),
    );
    bool canEdit(Storyteller st) =>
        manager || (userId != null && st.createdByUserId == userId);

    return RowGroup(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      children: [
        for (final (i, st) in storytellers.indexed)
          Arrive(
            turn: arriving ? i : null,
            child: StorytellerRow(
              storyteller: st,
              onTap: !canEdit(st)
                  ? null
                  : onProjectPage
                  ? () => showStorytellerWindow(
                      context,
                      projectId: projectId,
                      storytellerId: st.id,
                    )
                  : () => openScreen<void>(
                      context,
                      ref,
                      storytellerFormLocation(projectId, storytellerId: st.id),
                    ),
            ),
          ),
      ],
    );
  }
}
