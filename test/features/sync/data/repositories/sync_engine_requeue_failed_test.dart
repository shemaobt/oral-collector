/// Requeueing a failed upload actually gets it attempted again (ENG-404).
///
/// The recordings list used to answer a failed upload by deleting it, which
/// destroyed the only copy of audio the server never received. It now hands the
/// row back to the queue instead — and "back in the queue" is only worth
/// anything if the drain then picks it up, so these run the real engine against
/// the real repository rather than asserting on the three columns in isolation.
///
/// Both cases are blocked for a different reason before the requeue:
/// `failed_exhausted` is not selected by `getPendingUploadsOf` at all, and a
/// `failed` row that just failed is selected but skipped by the backoff window.
/// The upload is answered with a 400 on purpose — proving the attempt happened
/// is the point; a happy path would only add plumbing.
library;

import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mocktail/mocktail.dart';

import 'package:oral_collector/core/config/upload_retry_policy.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/network/authenticated_client.dart';
import 'package:oral_collector/features/recording/data/repositories/local_recording_repository.dart';
import 'package:oral_collector/features/storyteller/data/repositories/local_storyteller_repository.dart';
import 'package:oral_collector/features/sync/data/repositories/sync_engine.dart';
import 'package:oral_collector/features/sync/domain/repositories/connectivity_service.dart';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../support/sync_engine_api.dart';

class _MockConnectivity extends Mock implements ConnectivityService {}

class _MockSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late LocalRecordingRepository repo;
  late Directory tempDir;
  late _MockConnectivity connectivity;
  late _MockSecureStorage storage;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = LocalRecordingRepository(db);
    tempDir = Directory.systemTemp.createTempSync('sync_engine_requeue');
    connectivity = _MockConnectivity();
    storage = _MockSecureStorage();
    when(() => connectivity.isOnline).thenAnswer((_) async => true);
    when(
      () => storage.read(key: any(named: 'key')),
    ).thenAnswer((_) async => 'test-token');
  });

  tearDown(() async {
    await db.close();
    tempDir.deleteSync(recursive: true);
  });

  Future<void> insertUploadable(
    String id,
    String localFilePath, {
    required String uploadStatus,
    required int retryCount,
    DateTime? lastRetryAt,
    String userId = 'user-a',
  }) async {
    await db
        .into(db.localRecordings)
        .insert(
          LocalRecordingsCompanion.insert(
            id: id,
            projectId: 'proj-1',
            userId: Value(userId),
            genreId: 'genre-1',
            localFilePath: localFilePath,
            title: const Value('A recording'),
            // Long enough for the create-time description rule (ENG-354), so
            // the pre-flight is not what stops this upload.
            description: const Value(
              'A description with enough substance to be accepted',
            ),
            uploadStatus: Value(uploadStatus),
            retryCount: Value(retryCount),
            lastRetryAt: Value(lastRetryAt),
            recordedAt: DateTime.utc(2026, 5, 1),
          ),
        );
  }

  /// Counts create attempts and refuses them, so an attempt is observable
  /// without standing up the upload/confirm legs.
  ({MockClient client, int Function() creates}) countingClient() {
    var creates = 0;
    final client = MockClient((request) async {
      if (request.method == 'POST' &&
          request.url.path == '/api/oc/recordings') {
        creates++;
        return http.Response('bad request', 400);
      }
      return http.Response('Not Found', 404);
    });
    return (client: client, creates: () => creates);
  }

  SyncEngineImpl buildEngine(MockClient httpClient) {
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
      signedInUserId: () => 'user-a',
    );
  }

  test('a spent-budget recording is attempted again once requeued', () async {
    final file = File('${tempDir.path}/exhausted.m4a')..writeAsBytesSync([0]);
    await insertUploadable(
      'rec-1',
      file.path,
      uploadStatus: 'failed_exhausted',
      retryCount: kMaxUploadRetries,
    );
    final probe = countingClient();
    final engine = buildEngine(probe.client);

    await engine.processQueue();
    expect(
      probe.creates(),
      0,
      reason: 'failed_exhausted is out of the queue on its own',
    );

    await repo.requeueFailedUploads('proj-1', 'user-a');
    await engine.processQueue();

    expect(probe.creates(), 1);
    expect(
      await repo.getRecordingById('rec-1'),
      isNotNull,
      reason: 'the row survives the action that used to delete it',
    );
    expect(file.existsSync(), isTrue, reason: 'and so does its audio');
    probe.client.close();
  });

  test('A signing in hands back only A\'s generic final failures', () async {
    final path = '${tempDir.path}/any.m4a';
    for (final (id, status, owner) in [
      ('a-exhausted', 'failed_exhausted', 'user-a'),
      ('a-conflict', 'failed_conflict', 'user-a'),
      ('a-size', 'failed_refused_size_mismatch', 'user-a'),
      ('b-exhausted', 'failed_exhausted', 'user-b'),
    ]) {
      await insertUploadable(
        id,
        path,
        uploadStatus: status,
        retryCount: kMaxUploadRetries,
        userId: owner,
      );
    }

    await repo.requeueExhaustedOf('user-a');

    final rows = {
      for (final r in await db.select(db.localRecordings).get())
        r.id: (r.uploadStatus, r.retryCount),
    };
    expect(rows, {
      'a-exhausted': ('local', 0),
      'a-conflict': ('failed_conflict', kMaxUploadRetries),
      'a-size': ('failed_refused_size_mismatch', kMaxUploadRetries),
      'b-exhausted': ('failed_exhausted', kMaxUploadRetries),
    });
  });

  test('a final failure handed back at sign-in is posted at the next pass, '
      'and not again once its budget is spent again', () async {
    final file = File('${tempDir.path}/parked.m4a')..writeAsBytesSync([0]);
    await insertUploadable(
      'rec-1',
      file.path,
      uploadStatus: 'failed_exhausted',
      retryCount: kMaxUploadRetries,
    );
    final probe = countingClient();
    final engine = buildEngine(probe.client);

    await repo.requeueExhaustedOf('user-a');
    await engine.processQueue();
    expect(probe.creates(), 1);
    expect(
      (await repo.getRecordingById('rec-1'))!.uploadStatus,
      'failed_exhausted',
    );

    await engine.processQueue();
    await engine.processQueue();

    expect(probe.creates(), 1);
    probe.client.close();
  });

  test('a failed recording is unstuck from its backoff window', () async {
    final file = File('${tempDir.path}/backing-off.m4a')..writeAsBytesSync([0]);
    await insertUploadable(
      'rec-1',
      file.path,
      uploadStatus: 'failed',
      retryCount: 1,
      lastRetryAt: DateTime.now(),
    );
    final probe = countingClient();
    final engine = buildEngine(probe.client);

    await engine.processQueue();
    expect(probe.creates(), 0, reason: 'still inside the backoff window');

    await repo.requeueFailedUploads('proj-1', 'user-a');
    await engine.processQueue();

    expect(probe.creates(), 1);
    expect(await repo.getRecordingById('rec-1'), isNotNull);
    expect(file.existsSync(), isTrue);
    probe.client.close();
  });
  test('a failed recording whose last retry was stamped by a clock running '
      'ahead is retried on the next pass', () async {
    final file = File('${tempDir.path}/ahead.m4a')..writeAsBytesSync([0]);
    await insertUploadable(
      'rec-1',
      file.path,
      uploadStatus: 'failed',
      retryCount: 1,
      lastRetryAt: DateTime.now().add(const Duration(days: 1)),
    );
    final probe = countingClient();

    await buildEngine(probe.client).processQueue();

    expect(probe.creates(), 1);
    probe.client.close();
  });

  group('a recording whose audio was gone', () {
    setUp(() {
      final docsDir = Directory('${tempDir.path}/docs')..createSync();
      const channel = MethodChannel('plugins.flutter.io/path_provider');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (_) async => docsDir.path);
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    });

    test('is requeued once its file is back', () async {
      final file = File('${tempDir.path}/restored.m4a')..writeAsBytesSync([0]);
      await insertUploadable(
        'rec-1',
        file.path,
        uploadStatus: 'failed_missing_file',
        retryCount: kMaxUploadRetries,
      );

      await repo.requeueFailedUploads('proj-1', 'user-a');

      expect((await repo.getPendingUploadsOf('user-a')).map((r) => r.id), [
        'rec-1',
      ]);
    });

    test('stays parked while its file is still gone', () async {
      await insertUploadable(
        'rec-1',
        '${tempDir.path}/never_written.m4a',
        uploadStatus: 'failed_missing_file',
        retryCount: kMaxUploadRetries,
      );

      expect(await repo.requeueFailedUploads('proj-1', 'user-a'), 0);

      expect(
        (await repo.getRecordingById('rec-1'))!.uploadStatus,
        'failed_missing_file',
      );
    });
  });
}
