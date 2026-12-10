/// A boosted recording replaces its audio on the server it already lives on
/// (ENG-402).
///
/// Raising the volume of an uploaded story used to go up as a *new* recording
/// while a best-effort DELETE tried to retire the old one. Offline that DELETE
/// never happened, so the server kept both and the project counted the story
/// twice.
///
/// These run the real engine and the real boost persister against the real
/// repository over an in-memory database, and the MockClient stands in for the
/// server by holding the set of recordings it knows about — so the question
/// "how many recordings does the server have now" is answered by state, not by
/// which methods a fake saw.
library;

import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/network/authenticated_client.dart';
import 'package:oral_collector/features/recording/data/local_recording_to_entity.dart';
import 'package:oral_collector/features/recording/data/repositories/local_recording_repository.dart';
import 'package:oral_collector/features/recording/data/services/recording_boost_persister.dart';
import 'package:oral_collector/features/recording/domain/entities/pending_metadata_field.dart';
import 'package:oral_collector/features/storyteller/data/repositories/local_storyteller_repository.dart';
import 'package:oral_collector/features/sync/data/repositories/sync_engine.dart';
import 'package:oral_collector/features/sync/data/services/upload_downloader.dart';
import 'package:oral_collector/features/sync/domain/repositories/connectivity_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../support/sync_engine_api.dart';

class _MockConnectivity extends Mock implements ConnectivityService {}

class _MockSecureStorage extends Mock implements FlutterSecureStorage {}

/// One recording as the server holds it.
class _ServerRecording {
  _ServerRecording({
    required this.durationSeconds,
    required this.fileSizeBytes,
    this.format = 'm4a',
  });

  double durationSeconds;
  int fileSizeBytes;
  final String format;
  String? uploadedAs;
  String? title;
}

/// The transfer itself is not what these tests are about; the device's
/// background uploader needs a platform channel, so the bytes always land.
class _AlwaysOkDownloader implements UploadDownloader {
  const _AlwaysOkDownloader();

  @override
  Future<UploadResult> putChunk({
    required String taskId,
    required String url,
    required String filePath,
    required int offset,
    required int end,
    required Map<String, String> headers,
  }) async => const UploadResult(statusCode: 200);

  @override
  Future<void> cancel(String taskId) async {}

  @override
  Future<void> cancelAll() async {}

  @override
  Future<void> resumeAfterCancel() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const boostedSize = 4096;
  const boostedDuration = 59.5;

  late Directory tempDir;
  late File audioFile;
  late AppDatabase db;
  late LocalRecordingRepository repo;
  late _MockConnectivity connectivity;
  late _MockSecureStorage storage;
  late Map<String, _ServerRecording> server;
  int? confirmAnswer;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    tempDir = Directory.systemTemp.createTempSync('eng402');
    audioFile = File('${tempDir.path}/boosted.m4a')
      ..writeAsBytesSync(Uint8List(boostedSize));
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = LocalRecordingRepository(db);
    connectivity = _MockConnectivity();
    storage = _MockSecureStorage();
    when(
      () => storage.read(key: any(named: 'key')),
    ).thenAnswer((_) async => 'test-token');
    server = {
      'srv-1': _ServerRecording(durationSeconds: 60, fileSizeBytes: 100000),
    };
    confirmAnswer = null;
  });

  tearDown(() async {
    await db.close();
    tempDir.deleteSync(recursive: true);
  });

  void setOnline({required bool online}) {
    when(() => connectivity.isOnline).thenAnswer((_) async => online);
    when(() => connectivity.isOnWifi).thenAnswer((_) async => online);
  }

  /// The server: it creates a recording on POST, retires one on DELETE, takes
  /// the audio facts on PATCH, and refuses to confirm an upload whose bytes do
  /// not match the size it holds — which is what the real endpoint verifies the
  /// blob against.
  MockClient serverClient() {
    var created = 0;
    return MockClient((request) async {
      final path = request.url.path;
      final method = request.method;

      if (request.url.host == 'storage.googleapis.com') {
        return http.Response('', 200);
      }
      if (method == 'POST' && path == '/api/oc/recordings') {
        created++;
        final id = 'srv-new-$created';
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        server[id] = _ServerRecording(
          durationSeconds: (body['duration_seconds'] as num).toDouble(),
          fileSizeBytes: body['file_size_bytes'] as int,
        );
        return http.Response(jsonEncode({'id': id}), 201);
      }
      if (method == 'POST' && path.endsWith('upload-url')) {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        server[body['recording_id']]?.uploadedAs = body['format'] as String;
        return http.Response(
          jsonEncode({
            'upload_url': 'https://storage.googleapis.com/test',
            'content_type': 'audio/mp4',
          }),
          200,
        );
      }
      if (method == 'POST' && path.endsWith('/confirm-upload')) {
        final id = path.split('/')[4];
        final record = server[id];
        if (record == null) return http.Response('Not Found', 404);
        if (confirmAnswer != null) return http.Response('no', confirmAnswer!);
        // What the real endpoint verifies the blob against, and the reason the
        // new size has to reach the server before the bytes do.
        if (record.fileSizeBytes != audioFile.lengthSync()) {
          return http.Response('size mismatch', 400);
        }
        if (record.uploadedAs != record.format) {
          return http.Response('blob not found', 400);
        }
        return http.Response(
          jsonEncode({'gcs_url': 'https://storage.googleapis.com/b/$id.m4a'}),
          200,
        );
      }
      if (method == 'PATCH' && path.startsWith('/api/oc/recordings/')) {
        final id = path.split('/').last;
        final record = server[id];
        if (record == null) return http.Response('Not Found', 404);
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        if (body['duration_seconds'] != null) {
          record.durationSeconds = (body['duration_seconds'] as num).toDouble();
        }
        if (body['file_size_bytes'] != null) {
          record.fileSizeBytes = body['file_size_bytes'] as int;
        }
        record.title = body['title'] as String? ?? record.title;
        return http.Response(jsonEncode({'id': id}), 200);
      }
      if (method == 'DELETE' && path.startsWith('/api/oc/recordings/')) {
        server.remove(path.split('/').last);
        return http.Response('', 204);
      }
      return http.Response('Not Found', 404);
    });
  }

  SyncEngineImpl buildEngine(
    MockClient httpClient, {
    String signedInAs = 'user-a',
  }) {
    final authClient = AuthenticatedClient(
      client: httpClient,
      storage: storage,
    );
    return SyncEngineImpl(
      recordingRepo: repo,
      storytellerRepo: LocalStorytellerRepository(db),
      connectivity: connectivity,
      client: authClient,
      recordingApi: apiRepoFor(authClient),
      signedInUserId: () => signedInAs,
      uploadDownloader: const _AlwaysOkDownloader(),
    );
  }

  /// A story already uploaded and verified, sitting on the device.
  Future<void> seedUploaded({String format = 'm4a'}) async {
    await repo.insertRecording(
      LocalRecordingsCompanion(
        id: const Value('rec-1'),
        projectId: const Value('proj'),
        userId: const Value('user-a'),
        genreId: const Value('genre-1'),
        subcategoryId: const Value('sub-1'),
        serverId: const Value('srv-1'),
        title: const Value('Story'),
        description: const Value('a description with enough substance'),
        durationSeconds: const Value(60),
        fileSizeBytes: const Value(100000),
        format: Value(format),
        localFilePath: Value('${tempDir.path}/original.$format'),
        uploadStatus: const Value('verified'),
        cleaningStatus: const Value('none'),
        recordedAt: Value(DateTime.utc(2026, 5, 1)),
      ),
    );
  }

  /// Applies the boost the way the trim editor does on the device.
  Future<void> applyBoostOffline({String? newFormat}) async {
    final recording = localRecordingToEntity(
      (await repo.getRecordingById('rec-1'))!,
    );
    await RecordingBoostPersister(
      localRepo: repo,
      triggerUpload: () async {},
    ).persist(
      recording: recording,
      newFilePath: audioFile.path,
      newDurationSeconds: boostedDuration,
      newFileSizeBytes: boostedSize,
      newFormat: newFormat,
      editedBy: 'user-a',
    );
  }

  test('a boost applied offline reaches the server on reconnect, and the '
      'server still knows one recording', () async {
    await seedUploaded();
    setOnline(online: false);
    await applyBoostOffline();

    final client = serverClient();
    // Offline: the pass must not lose the edit.
    await buildEngine(client).processQueue();
    expect(server['srv-1']!.fileSizeBytes, 100000);

    setOnline(online: true);
    await buildEngine(client).processQueue();

    expect(server.keys, ['srv-1']);
    expect(server['srv-1']!.fileSizeBytes, boostedSize);
    expect(server['srv-1']!.durationSeconds, boostedDuration);

    final row = (await repo.getRecordingById('rec-1'))!;
    expect(row.uploadStatus, 'uploaded');
    expect(row.serverId, 'srv-1');
    client.close();
  });

  test('a boost whose pending edit a manager took over goes up only with the '
      'manager: audio, size and title together', () async {
    await seedUploaded();
    await applyBoostOffline();
    await repo.updateRecording(
      'rec-1',
      const LocalRecordingsCompanion(title: Value('New title')),
    );
    await repo.markMetadataPending('rec-1', {
      PendingMetadataField.title,
    }, editedBy: 'manager-b');
    setOnline(online: true);
    final client = serverClient();

    await buildEngine(client, signedInAs: 'user-a').processQueue();

    expect(server['srv-1']!.fileSizeBytes, 100000);
    expect(server['srv-1']!.uploadedAs, isNull);
    expect((await repo.getRecordingById('rec-1'))!.uploadStatus, 'local');

    await buildEngine(client, signedInAs: 'manager-b').processQueue();

    expect(server['srv-1']!.fileSizeBytes, boostedSize);
    expect(server['srv-1']!.durationSeconds, boostedDuration);
    expect(server['srv-1']!.title, 'New title');
    final row = (await repo.getRecordingById('rec-1'))!;
    expect(row.uploadStatus, 'uploaded');
    expect(row.metadataSyncStatus, MetadataSyncStatus.synced);
    client.close();
  });

  test('Wi-Fi-only off Wi-Fi holds the new size back with the audio', () async {
    await seedUploaded();
    await applyBoostOffline();
    when(() => connectivity.isOnline).thenAnswer((_) async => true);
    when(() => connectivity.isOnWifi).thenAnswer((_) async => false);
    final client = serverClient();

    await buildEngine(client).processQueue(wifiOnly: true);

    expect(server['srv-1']!.fileSizeBytes, 100000);
    final row = (await repo.getRecordingById('rec-1'))!;
    expect(row.metadataSyncStatus, MetadataSyncStatus.pending);
    expect(row.metadataRetryCount, 0);
    client.close();
  });

  group('a transfer of the owed audio that fails is the edit\'s alone', () {
    Future<LocalRecording> failOnce() async {
      await seedUploaded();
      await applyBoostOffline();
      setOnline(online: true);
      final client = serverClient();
      await buildEngine(client).processQueue();
      client.close();
      return (await repo.getRecordingById('rec-1'))!;
    }

    void expectUploadUntouched(LocalRecording row) {
      expect(row.uploadStatus, 'local');
      expect(row.retryCount, 0);
      expect(row.lastRetryAt, isNull);
      expect(
        decodePendingMetadataFields(row.pendingMetadataJson),
        contains(PendingMetadataField.audio),
      );
    }

    test('one that may pass spends one edit retry', () async {
      confirmAnswer = 503;

      final row = await failOnce();

      expectUploadUntouched(row);
      expect(row.metadataSyncStatus, MetadataSyncStatus.pending);
      expect(row.metadataRetryCount, 1);
    });

    test('a refused confirm parks the edit, and a new edit sends the audio '
        'again', () async {
      confirmAnswer = 400;

      final row = await failOnce();

      expectUploadUntouched(row);
      expect(row.metadataSyncStatus, MetadataSyncStatus.failedExhausted);

      confirmAnswer = null;
      await repo.markMetadataPending('rec-1', {
        PendingMetadataField.title,
      }, editedBy: 'user-a');
      final client = serverClient();
      await buildEngine(client).processQueue();
      client.close();
      final after = (await repo.getRecordingById('rec-1'))!;
      expect(after.uploadStatus, 'uploaded');
      expect(after.metadataSyncStatus, MetadataSyncStatus.synced);
    });

    test('a missing file parks the edit', () async {
      final docsDir = Directory('${tempDir.path}/docs')..createSync();
      const channel = MethodChannel('plugins.flutter.io/path_provider');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (_) async => docsDir.path);
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      audioFile.deleteSync();

      final row = await failOnce();

      expectUploadUntouched(row);
      expect(row.metadataSyncStatus, MetadataSyncStatus.failedExhausted);
    });
  });

  test('new m4a audio for an uploaded mp3 recording goes up as mp3, the '
      'format its server blob is kept under', () async {
    server['srv-1'] = _ServerRecording(
      durationSeconds: 60,
      fileSizeBytes: 100000,
      format: 'mp3',
    );
    await seedUploaded(format: 'mp3');
    await applyBoostOffline(newFormat: 'm4a');

    setOnline(online: true);
    final client = serverClient();
    await buildEngine(client).processQueue();

    expect(server['srv-1']!.uploadedAs, 'mp3');
    final row = (await repo.getRecordingById('rec-1'))!;
    expect(row.uploadStatus, 'uploaded');
    client.close();
  });
}
