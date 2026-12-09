import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/auth/auth_notifier.dart';
import '../../../../core/database/app_database.dart';
import '../../../project/presentation/notifiers/project_notifier.dart';
import '../../data/local_recording_to_entity.dart';
import '../../data/providers.dart';
import '../../domain/entities/local_recording_entity.dart';
import 'recording_session_notifier.dart';

final webSendRowsProvider = StreamProvider<List<LocalRecording>>(
  (ref) => ref.watch(localRecordingRepositoryProvider).watchPendingWebUploads(),
);

final stoppedWebSendsProvider = Provider<List<LocalRecordingEntity>>((ref) {
  if (!ref.watch(isWebPlatformProvider)) return const [];
  final userId = ref.watch(
    authNotifierProvider.select((s) => s.currentUser?.id),
  );
  final projectId = ref.watch(
    projectNotifierProvider.select((s) => s.activeProject?.id),
  );
  final busy = ref.watch(webSendsBusyProvider);
  final rows = ref.watch(webSendRowsProvider).valueOrNull ?? const [];
  return [
    for (final row in rows)
      if (userId != null &&
          row.userId == userId &&
          row.projectId == projectId &&
          !busy.contains(row.id))
        localRecordingToEntity(row),
  ];
});

final stoppedSendServerIdsProvider = Provider<Set<String>>(
  (ref) => {
    for (final send in ref.watch(stoppedWebSendsProvider))
      if (send.serverId != null) send.serverId!,
  },
);
