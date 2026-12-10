import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../project/presentation/notifiers/project_notifier.dart';
import '../../../recording/data/providers.dart';
import '../../domain/entities/storyteller.dart';
import 'project_storytellers_notifier.dart';

const recentStorytellerCount = 3;

final recentStorytellersProvider =
    FutureProvider.autoDispose<List<Storyteller>>((ref) async {
      final projectId = ref.watch(
        projectNotifierProvider.select((s) => s.activeProject?.id),
      );
      if (projectId == null) return const [];
      final inProject = {
        for (final s in ref.watch(
          projectStorytellersNotifierProvider.select((s) => s.storytellers),
        ))
          s.id: s,
      };
      final ids = await ref
          .watch(localRecordingRepositoryProvider)
          .latestStorytellerIds(projectId);
      return [
        for (final id in ids) ?inProject[id],
      ].take(recentStorytellerCount).toList();
    });
