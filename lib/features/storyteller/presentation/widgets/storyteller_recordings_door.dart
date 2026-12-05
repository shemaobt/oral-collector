import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_row.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/pressable.dart';
import '../../../../shared/widgets/row_group.dart';
import '../../../project/presentation/notifiers/project_notifier.dart';
import '../../../project/presentation/open_with_project_active.dart';
import '../../../recording/presentation/notifiers/recordings_list_notifier.dart';
import '../../domain/entities/storyteller.dart';
import '../notifiers/project_storytellers_notifier.dart';

class StorytellerRecordingsDoor extends ConsumerWidget {
  const StorytellerRecordingsDoor({
    super.key,
    required this.projectId,
    required this.storytellerId,
  });

  final String projectId;
  final String storytellerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storyteller = ref.watch(
      projectStorytellersNotifierProvider.select(
        (s) => s.storytellers.where((x) => x.id == storytellerId).firstOrNull,
      ),
    );
    final project = ref.watch(
      projectNotifierProvider.select(
        (s) => s.projects.where((p) => p.id == projectId).firstOrNull,
      ),
    );
    if (storyteller == null ||
        project == null ||
        storytellerId.startsWith(localStorytellerIdPrefix)) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final count = storyteller.recordingCount;
    final storytellers = '/project/$projectId/storytellers';
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Pressable(
        onTap: () => unawaited(
          openWithProjectActive(
            context,
            ref,
            project,
            Uri(
              path: '/recordings',
              queryParameters: {'storytellerId': storytellerId},
            ).toString(),
            backTo: [
              '/project/$projectId/settings',
              storytellers,
              '$storytellers/$storytellerId/edit',
            ],
            beforeOpen: () => unawaited(
              ref
                  .read(recordingsListNotifierProvider.notifier)
                  .showOnlyStoryteller(storytellerId),
            ),
          ),
        ),
        child: RowGroup(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          children: [
            AppRow(
              kind: AppRowKind.door,
              title: l10n.storyteller_recordingsDoor(storyteller.name),
              detail: count == null
                  ? null
                  : l10n.storyteller_recordingCount(count),
              lead: const BrushSign(Sign.layers, size: 24),
              state: BrushSign(
                Sign.next,
                size: 14,
                color: AppColors.of(context).secondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
