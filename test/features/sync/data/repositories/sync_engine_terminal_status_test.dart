/// The engine writes the terminal upload statuses, end to end (ENG-377).
///
/// Two failures used to end in a row that the counters call pending and the
/// engine refuses forever: one that spent its retries, and one whose audio file
/// cannot be found. Both left the sync chip lit over a queue that does nothing
/// when tapped, because the badge and the drain disagreed about what "pending"
/// means. Each now ends in a status of its own, outside the queue, where the
/// screen can say what happened and offer the way out.
///
/// These run the real engine against the real repository, so the status one
/// persists and the query the other reads are the same two ends of one wire.
/// The statuses' own query semantics live in
/// `local_recording_repository_conflict_status_test.dart`, and the retry-budget
/// arithmetic in `local_recording_repository_retry_budget_test.dart`.
library;

import 'dart:async';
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
import 'package:oral_collector/features/recording/domain/upload_stop_cause.dart';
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

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = LocalRecordingRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('the engine writes them, end to end', () {
    late Directory tempDir;
    late _MockConnectivity connectivity;
    late _MockSecureStorage storage;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('sync_engine_terminal');
      connectivity = _MockConnectivity();
      storage = _MockSecureStorage();
      when(() => connectivity.isOnline).thenAnswer((_) async => true);
      when(
        () => storage.read(key: any(named: 'key')),
      ).thenAnswer((_) async => 'test-token');
    });

    tearDown(() {
      tempDir.deleteSync(recursive: true);
    });

    Future<void> insertUploadable(
      String id,
      String localFilePath, {
      String uploadStatus = 'local',
      int retryCount = 0,
      String? serverId,
      int fileSizeBytes = 0,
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
              serverId: Value(serverId),
              fileSizeBytes: Value(fileSizeBytes),
              recordedAt: DateTime.utc(2026, 5, 1),
            ),
          );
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

    test('a permanent refusal leaves the queue for good', () async {
      final file = File('${tempDir.path}/present.m4a')..writeAsBytesSync([0]);
      await insertUploadable('rec-1', file.path);

      var createCalls = 0;
      final httpClient = MockClient((request) async {
        if (request.method == 'POST' &&
            request.url.path == '/api/oc/recordings') {
          createCalls++;
          return http.Response('bad request', 400);
        }
        return http.Response('Not Found', 404);
      });
      final engine = buildEngine(httpClient);

      await engine.processQueue();
      await engine.processQueue();

      expect(
        (await repo.getRecordingById('rec-1'))!.uploadStatus,
        'failed_exhausted',
      );
      expect(await repo.getPendingUploadsOf('user-a'), isEmpty);
      expect(createCalls, 1, reason: 'the second pass must not try again');
      httpClient.close();
    });

    group('a recording whose audio is gone', () {
      late int creates;
      late MockClient httpClient;

      setUp(() {
        final docsDir = Directory('${tempDir.path}/docs')..createSync();
        const channel = MethodChannel('plugins.flutter.io/path_provider');
        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(channel, (_) async => docsDir.path);
        addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

        creates = 0;
        httpClient = MockClient((request) async {
          if (request.method == 'POST' &&
              request.url.path == '/api/oc/recordings') {
            creates++;
            return http.Response('bad request', 400);
          }
          return http.Response('Not Found', 404);
        });
        addTearDown(httpClient.close);
      });

      test('leaves the queue while its file stays gone', () async {
        await insertUploadable(
          'rec-1',
          '${tempDir.path}/never_written.m4a',
          uploadStatus: 'failed_missing_file',
          retryCount: kMaxUploadRetries,
        );
        final parked = await repo.getRecordingById('rec-1');

        await buildEngine(httpClient).processQueue();

        expect(await repo.getRecordingById('rec-1'), parked);
        expect(creates, 0);
      });

      test('is uploaded on the next pass once its file is back', () async {
        final path = '${tempDir.path}/restored.m4a';
        await insertUploadable('rec-1', path);
        final engine = buildEngine(httpClient);

        await engine.processQueue();
        expect(
          (await repo.getRecordingById('rec-1'))!.uploadStatus,
          'failed_missing_file',
        );
        expect(creates, 0);

        File(path).writeAsBytesSync([0]);
        await engine.processQueue();

        expect(creates, 1);
      });

      test('of another person stays parked when its file is back', () async {
        final file = File('${tempDir.path}/back.m4a')..writeAsBytesSync([0]);
        for (final (id, owner) in [('rec-a', 'user-a'), ('rec-b', 'user-b')]) {
          await insertUploadable(
            id,
            file.path,
            uploadStatus: 'failed_missing_file',
            retryCount: kMaxUploadRetries,
            userId: owner,
          );
        }

        await buildEngine(httpClient).processQueue();
        await repo.requeueFailedUploads('proj-1', 'user-a');

        expect(creates, 1, reason: 'only the signed-in person\'s row is sent');
        expect(
          (await repo.getRecordingById('rec-b'))!.uploadStatus,
          'failed_missing_file',
        );
      });
    });

    test(
      'a failure raised before the row is read still ends the budget',
      () async {
        // Nothing mocks path_provider here, so the documents-directory lookup
        // inside _resolveFilePath throws — a failure raised before the upload has
        // read the row it is retrying. The retry decision must not depend on
        // having got that far, or the last attempt lands on ('failed', ceiling):
        // queued by the counters, refused by the drain, forever.
        await insertUploadable(
          'rec-1',
          '${tempDir.path}/never_written.m4a',
          uploadStatus: 'failed',
          retryCount: kMaxUploadRetries - 1,
        );

        final httpClient = MockClient(
          (request) async => http.Response('Not Found', 404),
        );
        final engine = buildEngine(httpClient);

        await engine.processQueue();

        final row = (await repo.getRecordingById('rec-1'))!;
        expect((
          row.uploadStatus,
          row.retryCount,
        ), isNot(('failed', kMaxUploadRetries)));
        expect(await repo.getPendingUploadsOf('user-a'), isEmpty);
        httpClient.close();
      },
    );

    group('the cause of the stop', () {
      Future<(String, int, UploadStopCause?)> stateOf(String id) async {
        final entity = (await repo.getRecordingEntityById(id))!;
        return (entity.uploadStatus, entity.retryCount, entity.uploadStopCause);
      }

      MockClient answering(Map<String, Object> routes) =>
          MockClient((request) async {
            final route = request.method == 'PUT'
                ? 'storage'
                : request.url.path.split('/').last;
            return switch (routes[route]) {
              final http.Response response => response,
              final Exception failure => throw failure,
              _ => http.Response('Not Found', 404),
            };
          });

      final address = http.Response(
        '{"upload_url": "https://storage.googleapis.com/b/put"}',
        200,
      );
      final session = http.Response(
        '{"session_uri": "https://storage.googleapis.com/b/session"}',
        200,
      );
      const large = 5 * 1024 * 1024 + 1;

      Future<(String, int, UploadStopCause?)> attempt(
        Map<String, Object> routes, {
        String? serverId = 'srv-1',
        int fileBytes = 1,
        int retryCount = kMaxUploadRetries - 1,
      }) async {
        SharedPreferences.setMockInitialValues({});
        final file = File('${tempDir.path}/rec.m4a')
          ..writeAsBytesSync(List.filled(fileBytes, 0));
        await insertUploadable(
          'rec-1',
          file.path,
          uploadStatus: 'failed',
          retryCount: retryCount,
          serverId: serverId,
          fileSizeBytes: fileBytes,
        );
        final httpClient = answering(routes);
        await buildEngine(httpClient).processQueue();
        httpClient.close();
        return stateOf('rec-1');
      }

      const stopped = 'failed_exhausted';
      final lostConnections = <String, Exception>{
        'no connection': const SocketException('Network is unreachable'),
        'a dropped connection': http.ClientException('Connection closed'),
        'a timeout': TimeoutException('no answer'),
        'a captive portal': const HandshakeException('bad certificate'),
      };

      lostConnections.forEach((name, lost) {
        test('creating it with $name stops it for lack of network', () async {
          expect(await attempt({'recordings': lost}, serverId: null), (
            stopped,
            kMaxUploadRetries,
            UploadStopCause.noNetwork,
          ));
        });

        test('carrying the audio with $name is tried again, for lack of '
            'network', () async {
          expect(
            await attempt({
              'upload-url': address,
              'storage': lost,
            }, retryCount: 0),
            ('failed', 1, UploadStopCause.noNetwork),
          );
        });

        test('opening the session of a large audio with $name stops it for '
            'lack of network', () async {
          expect(
            await attempt({'resumable-upload-url': lost}, fileBytes: large),
            (stopped, kMaxUploadRetries, UploadStopCause.noNetwork),
          );
        });
      });

      test('a chunk of a large audio losing the connection stops it for lack '
          'of network', () async {
        expect(
          await attempt({
            'resumable-upload-url': session,
            'storage': const SocketException('Network is unreachable'),
          }, fileBytes: large),
          (stopped, kMaxUploadRetries, UploadStopCause.noNetwork),
        );
      });

      final forbidden = http.Response('{"detail": "forbidden"}', 403);

      test('the server forbidding the creation stops it at once, refused by '
          'the project', () async {
        expect(
          await attempt(
            {'recordings': forbidden},
            serverId: null,
            retryCount: 0,
          ),
          (stopped, kMaxUploadRetries, UploadStopCause.projectRefused),
        );
      });

      test('the server forbidding the confirmation stops it at once, refused '
          'by the project', () async {
        expect(
          await attempt({
            'upload-url': address,
            'storage': http.Response('', 200),
            'confirm-upload': forbidden,
          }, retryCount: 0),
          (stopped, kMaxUploadRetries, UploadStopCause.projectRefused),
        );
      });

      for (final (name, route, fileBytes) in [
        ('address', 'upload-url', 1),
        ('session', 'resumable-upload-url', large),
      ]) {
        test('the server forbidding the $name is tried again as today, '
            'refused by the project', () async {
          expect(
            await attempt(
              {route: forbidden},
              fileBytes: fileBytes,
              retryCount: 0,
            ),
            ('failed', 1, UploadStopCause.projectRefused),
          );
        });
      }

      test('the storage forbidding a chunk is tried again with no named '
          'cause', () async {
        expect(
          await attempt(
            {
              'resumable-upload-url': session,
              'storage': http.Response('expired', 403),
            },
            fileBytes: large,
            retryCount: 0,
          ),
          ('failed', 1, UploadStopCause.other),
        );
      });

      test('any other failure stops it with no named cause', () async {
        expect(
          await attempt({
            'recordings': http.Response('{"detail": "boom"}', 500),
          }, serverId: null),
          (stopped, kMaxUploadRetries, UploadStopCause.other),
        );
      });
    });
  });
}
