import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_notifier.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/network/authenticated_client.dart';
import '../../../core/observability/error_reporter.dart';
import '../../../core/platform/ffmpeg_ops.dart' as ffmpeg_ops;
import '../../../core/platform/file_ops.dart' as file_ops;
import '../../../core/platform/file_source.dart';
import '../../../core/platform/web_file_picker.dart' as web_picker;
import '../../sync/data/services/resumable_upload_service.dart';
import '../domain/entities/local_recording_entity.dart';
import '../domain/entities/pending_metadata_field.dart';
import '../domain/repositories/recording_api_repository.dart';
import 'repositories/local_recording_repository.dart';
import 'repositories/recording_api_repository_impl.dart';
import 'repositories/recording_session_repository.dart';
import 'services/audio_probe.dart';
import 'services/direct_recording_uploader.dart';

final recordingApiRepositoryProvider = Provider<RecordingApiRepository>((ref) {
  return RecordingApiRepositoryImpl(
    client: ref.watch(authenticatedClientProvider),
    reporter: ref.watch(errorReporterProvider),
  );
});

final splitWaitProvider = Provider<({Duration every, int asks})>(
  (_) => (every: const Duration(seconds: 2), asks: 90),
);

final localRecordingRepositoryProvider = Provider<LocalRecordingRepository>((
  ref,
) {
  final db = ref.watch(appDatabaseProvider);
  return LocalRecordingRepository(db);
});

final recordingSessionRepositoryProvider = Provider<RecordingSessionRepository>(
  (ref) {
    final db = ref.watch(appDatabaseProvider);
    return RecordingSessionRepository(db);
  },
);

final resumableUploadServiceProvider = Provider<ResumableUploadService>((ref) {
  return ResumableUploadService(
    client: ref.watch(authenticatedClientProvider),
    recordingRepo: ref.watch(localRecordingRepositoryProvider),
  );
});

final directRecordingUploaderProvider = Provider<DirectRecordingUploader>((
  ref,
) {
  return DirectRecordingUploader(
    client: ref.watch(authenticatedClientProvider),
    recordingApi: ref.watch(recordingApiRepositoryProvider),
    resumableUploadService: ref.watch(resumableUploadServiceProvider),
    recordingRepo: ref.watch(localRecordingRepositoryProvider),
    busy: ref.read(webSendsBusyProvider.notifier),
  );
});

final webSendsBusyProvider = NotifierProvider<WebSendsBusy, Set<String>>(
  WebSendsBusy.new,
);

class WebSendsBusy extends Notifier<Set<String>> implements WebSendsHolder {
  @override
  Set<String> build() => const {};

  void hold(String id) => state = {...state, id};

  void release(String id) => state = {...state}..remove(id);
}

/// Every recording that still owes the server a metadata write, keyed by local
/// id and by server id (ENG-405).
///
/// One stream for the whole list rather than one per card: the answer is
/// almost always an empty map, and a subscription per row would pay a Drift
/// query each for it.
final metadataOutboxProvider = StreamProvider<Map<String, MetadataOutboxEntry>>(
  (ref) => ref
      .watch(localRecordingRepositoryProvider)
      .watchMetadataOutbox(
        ref.watch(authNotifierProvider.select((s) => s.currentUser?.id)),
      ),
);

/// The device's resend of every recording whose new audio the server has not
/// confirmed, keyed by local id and by server id.
final unsettledUploadsProvider = StreamProvider<Map<String, UnsettledUpload>>(
  (ref) => ref
      .watch(localRecordingRepositoryProvider)
      .watchUnsettledUploads(
        ref.watch(authNotifierProvider.select((s) => s.currentUser?.id)),
      ),
);

/// The server ids of the divided originals the signed-in person still owes the
/// removal of. The server lists them until their parts are there.
final owedOriginalsProvider = StreamProvider<Set<String>>(
  (ref) => ref
      .watch(localRecordingRepositoryProvider)
      .watchOwedOriginals(
        ref.watch(authNotifierProvider.select((s) => s.currentUser?.id)),
      ),
);

final localRecordingStreamProvider =
    StreamProvider.family<LocalRecordingEntity?, String>((ref, id) {
      final repo = ref.watch(localRecordingRepositoryProvider);
      return repo.watchRecordingEntityById(
        id,
        ref.watch(authNotifierProvider.select((s) => s.currentUser?.id)),
      );
    });

/// Injectable file-existence probe so the trim editor's load path can be driven
/// in widget tests without touching the real filesystem (real dart:io futures
/// never resolve under the fake-async test zone).
final fileExistsProvider = Provider<Future<bool> Function(String path)>(
  (_) => file_ops.fileExists,
);

/// Injectable file delete, so a delete that *fails* can be driven in tests.
/// The cache clear's behaviour on failure is load-bearing — it decides whether
/// the row survives with its file or the file is orphaned (ENG-407).
final deleteFileProvider = Provider<Future<void> Function(String path)>(
  (_) => file_ops.deleteFile,
);

/// Injectable byte read, the counterpart of [fileExistsProvider] for the paths
/// that go on to *use* the bytes — resuming a browser upload from the audio
/// still in storage (ENG-427).
final readFileBytesProvider = Provider<Future<Uint8List> Function(String path)>(
  (_) => file_ops.readFileBytes,
);

typedef AudioFilePicker =
    Future<FileSource?> Function({required List<String> allowedExtensions});

/// The browser's file chooser, behind a provider because it is a browser
/// boundary: it cannot exist on the Dart VM, so a flow that may or may not open
/// it can only be driven in tests through a seam (ENG-427).
final audioFilePickerProvider = Provider<AudioFilePicker>(
  (_) => web_picker.pickSingleAudioFile,
);

final compressToM4aProvider =
    Provider<Future<bool> Function(String input, String output)>(
      (_) => ffmpeg_ops.compressToM4a,
    );

final audioProbeProvider = Provider<AudioProbe>((_) => const AudioProbe());
