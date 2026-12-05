import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/config/upload_retry_policy.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/network/authenticated_client.dart';
import 'package:oral_collector/features/recording/data/local_recording_to_entity.dart';
import 'package:oral_collector/features/recording/data/repositories/local_recording_repository.dart';
import 'package:oral_collector/features/recording/domain/entities/review_pendency.dart';
import 'package:oral_collector/features/storyteller/data/repositories/local_storyteller_repository.dart';
import 'package:oral_collector/features/storyteller/domain/entities/storyteller.dart';
import 'package:oral_collector/features/sync/data/repositories/sync_engine.dart';
import 'package:oral_collector/features/sync/domain/repositories/connectivity_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../support/sync_engine_api.dart';

class MockConnectivity extends Mock implements ConnectivityService {}

class MockSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late LocalRecordingRepository recordingRepo;
  late MockConnectivity connectivity;
  late MockSecureStorage storage;
  late Directory tempDir;
  late List<Map<String, dynamic>> creates;
  late List<String> storytellersOnServer;
  late List<Map<String, dynamic>> changes;
  late Future<void> Function() beforeListAnswers;
  http.Response? listAnswer;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    recordingRepo = LocalRecordingRepository(db);
    connectivity = MockConnectivity();
    storage = MockSecureStorage();
    tempDir = Directory.systemTemp.createTempSync('deleted_storyteller_test');
    creates = [];
    changes = [];
    storytellersOnServer = ['srv-other'];
    beforeListAnswers = () async {};
    listAnswer = null;

    when(() => connectivity.isOnline).thenAnswer((_) async => true);
    when(() => connectivity.isOnWifi).thenAnswer((_) async => true);
    when(
      () => storage.read(key: any(named: 'key')),
    ).thenAnswer((_) async => 'test-token');
  });

  tearDown(() async {
    tempDir.deleteSync(recursive: true);
    await db.close();
  });

  Future<void> seedRecording({
    String uploadStatus = 'local',
    int retryCount = 0,
    String storytellerId = 'srv-teller',
  }) async {
    final file = File('${tempDir.path}/rec.m4a')
      ..writeAsBytesSync(Uint8List(1024));
    await recordingRepo.insertRecording(
      LocalRecordingsCompanion(
        id: const Value('rec'),
        projectId: const Value('proj-1'),
        userId: const Value('user-a'),
        genreId: const Value('g-1'),
        title: const Value('Rec'),
        description: const Value('A description with enough substance'),
        durationSeconds: const Value(10.0),
        fileSizeBytes: const Value(1024),
        format: const Value('m4a'),
        localFilePath: Value(file.path),
        uploadStatus: Value(uploadStatus),
        retryCount: Value(retryCount),
        storytellerId: Value(storytellerId),
        recordedAt: Value(DateTime(2026, 1, 1)),
      ),
    );
  }

  Future<http.Response> server(http.Request request) async {
    final path = request.url.path;
    if (request.method == 'GET' &&
        path == '/api/oc/projects/proj-1/storytellers') {
      await beforeListAnswers();
      return listAnswer ??
          http.Response(
            jsonEncode([
              for (final id in storytellersOnServer) {'id': id},
            ]),
            200,
          );
    }
    if (request.method == 'POST' && path == '/api/oc/recordings') {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      creates.add(body);
      final named = body['storyteller_id'];
      if (named == 'srv-teller') {
        return http.Response(
          '{"code":"NOT_FOUND","detail":"Storyteller not found"}',
          404,
        );
      }
      return http.Response(
        jsonEncode({
          'id': 'srv-rec',
          'review_flags': [
            if (named == null)
              {'code': 'missing_storyteller', 'origin': 'system'},
          ],
        }),
        201,
      );
    }
    if (request.method == 'PATCH' && path == '/api/oc/recordings/srv-rec') {
      changes.add(jsonDecode(request.body) as Map<String, dynamic>);
      return http.Response(jsonEncode({'id': 'srv-rec'}), 200);
    }
    if (path == '/api/oc/recordings/upload-url') {
      return http.Response(
        jsonEncode({
          'upload_url': 'https://storage.googleapis.com/test',
          'content_type': 'audio/mp4',
        }),
        200,
      );
    }
    if (request.url.host == 'storage.googleapis.com') {
      return http.Response('', 200);
    }
    if (path.endsWith('/confirm-upload')) {
      return http.Response(jsonEncode({'gcs_url': 'https://f'}), 200);
    }
    return http.Response('Not Found', 404);
  }

  SyncEngineImpl engine() {
    final client = AuthenticatedClient(
      client: MockClient(server),
      storage: storage,
    );
    return SyncEngineImpl(
      recordingRepo: recordingRepo,
      storytellerRepo: LocalStorytellerRepository(db),
      connectivity: connectivity,
      client: client,
      recordingApi: apiRepoFor(client),
      signedInUserId: () => 'user-a',
    );
  }

  Future<LocalRecording> send() async {
    await engine().processQueue();
    return (await recordingRepo.getRecordingById('rec'))!;
  }

  void expectSentWithNoStoryteller(LocalRecording sent) {
    expect(sent.uploadStatus, 'uploaded');
    expect(sent.storytellerId, isNull);
    expect(creates.first['storyteller_id'], 'srv-teller');
    expect(creates.last, {...creates.first}..remove('storyteller_id'));
    expect(recordingPendencies(localRecordingToEntity(sent)), [
      PendencyKind.storyteller,
    ]);
    expect(changes, isEmpty);
  }

  test('a storyteller the server no longer has is dropped, the '
      'recording is sent and misses only its storyteller', () async {
    await seedRecording();

    expectSentWithNoStoryteller(await send());
  });

  test(
    'a storyteller the server still lists stays, and the send stops',
    () async {
      storytellersOnServer = ['srv-other', 'srv-teller'];
      await seedRecording();

      final stopped = await send();

      expect(stopped.uploadStatus, 'failed_exhausted');
      expect(stopped.storytellerId, 'srv-teller');
      expect(creates, hasLength(1));
    },
  );

  test('a recording already stopped is sent with no storyteller after '
      '«Tentar de novo»', () async {
    await seedRecording(
      uploadStatus: 'failed_exhausted',
      retryCount: kMaxUploadRetries,
    );
    await recordingRepo.resetRetryCount('rec');
    await engine().uploadSingle('rec');

    expectSentWithNoStoryteller((await recordingRepo.getRecordingById('rec'))!);
  });

  test(
    'a storyteller picked while the list is read is kept and sent',
    () async {
      await seedRecording();
      beforeListAnswers = () =>
          recordingRepo.setStoryteller('rec', storytellerId: 'srv-other');

      final sent = await send();

      expect(sent.storytellerId, 'srv-other');
      expect(changes, [
        {'storyteller_id': 'srv-other'},
      ]);
    },
  );

  for (final refreshed in [false, true]) {
    test(
      'a storyteller named by its local id is dropped '
      '(storytellers refreshed while the list is read: $refreshed)',
      () async {
        final storytellers = LocalStorytellerRepository(db);
        await storytellers.insertLocal(
          Storyteller(
            id: 'stl-local',
            projectId: 'proj-1',
            name: 'Ana',
            sex: StorytellerSex.female,
            externalAcceptanceConfirmed: true,
            createdAt: DateTime(2026, 1, 1),
            createdByUserId: 'user-a',
          ),
        );
        await storytellers.markUploaded('stl-local', 'srv-teller');
        await seedRecording(storytellerId: 'stl-local');
        if (refreshed) {
          beforeListAnswers = () => storytellers.upsertAll([], 'proj-1');
        }

        expectSentWithNoStoryteller(await send());
      },
    );
  }

  group('a list that cannot be read', () {
    void expectWaitingWithStoryteller(LocalRecording waiting) {
      expect(waiting.uploadStatus, 'failed');
      expect(waiting.retryCount, 1);
      expect(waiting.storytellerId, 'srv-teller');
      expect(creates, hasLength(1));
    }

    final unreadable = {
      'an error from the server': http.Response('boom', 500),
      'a project the server refuses': http.Response(
        '{"code":"NOT_FOUND"}',
        404,
      ),
      'an answer that is not JSON': http.Response('<html>', 200),
      'an answer without ids': http.Response('[{"name":"Ana"}]', 200),
    };
    for (final MapEntry(key: name, value: answer) in unreadable.entries) {
      test('$name keeps the storyteller and spends one try', () async {
        listAnswer = answer;
        await seedRecording();

        expectWaitingWithStoryteller(await send());
      });
    }

    test('no connection keeps the storyteller and spends one try', () async {
      beforeListAnswers = () async => throw http.ClientException('offline');
      await seedRecording();

      expectWaitingWithStoryteller(await send());
    });

    test('the next pass sends the recording with no storyteller', () async {
      listAnswer = http.Response('boom', 500);
      await seedRecording();
      await send();
      listAnswer = null;
      await recordingRepo.updateRecording(
        'rec',
        LocalRecordingsCompanion(lastRetryAt: Value(DateTime(2000))),
      );

      expectSentWithNoStoryteller(await send());
    });

    test('the last try stops the send for good with its storyteller', () async {
      listAnswer = http.Response('<html>', 200);
      await seedRecording(
        uploadStatus: 'failed',
        retryCount: kMaxUploadRetries - 1,
      );

      final stopped = await send();

      expect(stopped.uploadStatus, 'failed_exhausted');
      expect(stopped.storytellerId, 'srv-teller');
    });

    test('a session that ended waits for a session', () async {
      listAnswer = http.Response('', 401);
      await seedRecording();

      final waiting = await send();

      expect(waiting.uploadStatus, 'local');
      expect(waiting.retryCount, 0);
      expect(waiting.storytellerId, 'srv-teller');
    });
  });
}
