import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/auth/auth_notifier.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/error_boundary.dart' show guard;
import '../../../project/presentation/notifiers/project_notifier.dart';
import '../../../recording/data/local_recording_to_entity.dart';
import '../../../recording/data/providers.dart';
import '../../../recording/data/server_to_local_recording.dart';
import '../../../recording/data/shown_to.dart';
import '../../../recording/domain/entities/local_recording_entity.dart';
import '../../../recording/domain/entities/pending_metadata_field.dart';
import '../../../recording/domain/entities/server_recording.dart';
import '../../../storyteller/data/providers.dart';
import '../../../sync/presentation/notifiers/sync_notifier.dart';

const _shown = 5;

typedef LatestRecording = ({
  LocalRecordingEntity recording,
  String? storytellerName,
});

final latestRecordingsProvider =
    Provider.autoDispose<AsyncValue<List<LatestRecording>>>((ref) {
      final projectId = ref.watch(
        projectNotifierProvider.select((s) => s.activeProject?.id),
      );
      if (projectId == null) return const AsyncData([]);
      return ref.watch(latestRecordingsOfProvider(projectId));
    });

final latestRecordingsOfProvider = StreamProvider.autoDispose
    .family<List<LatestRecording>, String>((ref, projectId) async* {
      final online = ref.watch(syncNotifierProvider.select((s) => s.isOnline));
      ref.watch(syncNotifierProvider.select((s) => s.lastSyncAt));
      final userId = ref.watch(
        authNotifierProvider.select((s) => s.currentUser?.id),
      );
      final owedOriginals = ref.watch(owedOriginalsProvider.future);
      final server = online ? _onServer(ref, projectId) : null;
      final names = await ref
          .read(localStorytellerRepositoryProvider)
          .namesByProject(projectId, userId);
      final device = await _onDevice(ref, projectId, userId, names);
      if (server == null || !ref.state.hasValue) {
        yield _merged(device, const [], names);
      }
      if (server == null) return;
      final answered = await server;
      if (answered == null && device.isEmpty) {
        throw const LatestRecordingsNotRead();
      }
      final owed = await owedOriginals;
      yield _merged(device, [
        for (final s in answered ?? const <ServerRecording>[])
          if (!owed.contains(s.id)) s,
      ], names);
    });

class LatestRecordingsNotRead implements Exception {
  const LatestRecordingsNotRead();
}

const _settled = {'uploaded', 'verified'};

List<LatestRecording> _merged(
  List<LatestRecording> device,
  List<ServerRecording> server,
  Map<String, String> names,
) {
  final resending = {
    for (final d in device)
      if (!_settled.contains(d.recording.uploadStatus) ||
          d.recording.metadataSyncStatus == MetadataSyncStatus.pending &&
              d.recording.hasPendingMetadata)
        d.recording.serverId,
  };
  final onServer = {for (final s in server) s.id};
  return ([
        for (final d in device)
          if (!onServer.contains(d.recording.serverId) ||
              resending.contains(d.recording.serverId))
            d,
        for (final s in server)
          if (!resending.contains(s.id))
            (
              recording: localRecordingToEntity(
                serverRecordingToLocal(s),
              ).copyWith(serverUploadStatus: s.uploadStatus),
              storytellerName: s.storytellerName ?? names[s.storytellerId],
            ),
      ]..sort(
        (a, b) => b.recording.recordedAt.compareTo(a.recording.recordedAt),
      ))
      .take(_shown)
      .toList();
}

Future<List<LatestRecording>> _onDevice(
  Ref ref,
  String projectId,
  String? userId,
  Map<String, String> names,
) async {
  final rows = ref.read(localRecordingRepositoryProvider);
  return [
    for (final row in await rows.getAllRecordings(projectId))
      if (entityShownTo(row, userId) case final recording?)
        (recording: recording, storytellerName: names[row.storytellerId]),
  ];
}

Future<List<ServerRecording>?> _onServer(Ref ref, String projectId) async {
  try {
    return await guard(
      () => ref
          .read(recordingApiRepositoryProvider)
          .listRecordings(projectId, limit: _shown),
    );
  } on AppException {
    return null;
  } on FormatException {
    return null;
  }
}
