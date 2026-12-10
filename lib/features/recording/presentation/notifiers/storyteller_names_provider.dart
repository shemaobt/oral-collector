import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/auth/auth_notifier.dart';
import '../../../project/presentation/notifiers/project_notifier.dart';
import '../../../storyteller/data/providers.dart';
import '../../../storyteller/domain/entities/storyteller.dart';
import '../../domain/entities/local_recording_entity.dart';
import 'recordings_list_notifier.dart';

final storytellerNamesProvider =
    FutureProvider.autoDispose<Map<String, String>>((ref) async {
      final projectId = ref.watch(
        projectNotifierProvider.select((s) => s.activeProject?.id),
      );
      ref.watch(recordingsListNotifierProvider.select((s) => s.recordings));
      final userId = ref.watch(
        authNotifierProvider.select((s) => s.currentUser?.id),
      );
      if (projectId == null) return const {};
      return ref
          .read(localStorytellerRepositoryProvider)
          .namesByProject(projectId, userId);
    });

final storytellerByIdProvider = FutureProvider.autoDispose
    .family<Storyteller?, String>(
      (ref, id) async =>
          await ref.read(localStorytellerRepositoryProvider).getById(id) ??
          await ref.read(storytellerApiRepositoryProvider).get(id),
    );

String? storytellerNameOf(
  LocalRecordingEntity recording, {
  required Storyteller? resolved,
  required Map<String, String>? names,
}) =>
    resolved?.name ??
    recording.storytellerName ??
    names?[recording.storytellerId];
