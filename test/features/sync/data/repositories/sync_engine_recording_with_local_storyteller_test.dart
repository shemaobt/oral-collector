import 'dart:async';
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
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/network/authenticated_client.dart';
import 'package:oral_collector/features/recording/data/repositories/local_recording_repository.dart';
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
  late LocalStorytellerRepository storytellerRepo;
  late LocalRecordingRepository recordingRepo;
  late MockConnectivity mockConnectivity;
  late MockSecureStorage mockStorage;
  late Directory tempDir;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    storytellerRepo = LocalStorytellerRepository(db);
    recordingRepo = LocalRecordingRepository(db);
    mockConnectivity = MockConnectivity();
    mockStorage = MockSecureStorage();
    tempDir = Directory.systemTemp.createTempSync('storyteller_recon_test');

    when(() => mockConnectivity.isOnline).thenAnswer((_) async => true);
    when(() => mockConnectivity.isOnWifi).thenAnswer((_) async => true);
    when(
      () => mockStorage.read(key: any(named: 'key')),
    ).thenAnswer((_) async => 'test-token');
  });

  tearDown(() async {
    tempDir.deleteSync(recursive: true);
    await db.close();
  });

  Future<void> seedLocalStoryteller(String id) async {
    await storytellerRepo.insertLocal(
      Storyteller(
        id: id,
        projectId: 'proj-1',
        name: 'Pendente $id',
        sex: StorytellerSex.male,
        externalAcceptanceConfirmed: true,
        createdAt: DateTime(2026, 1, 1),
        createdByUserId: 'user-a',
      ),
      syncStatus: 'local',
    );
  }

  Future<File> seedRecordingWithStoryteller({
    required String recordingId,
    required String storytellerLocalId,
  }) async {
    final f = File('${tempDir.path}/$recordingId.m4a');
    f.writeAsBytesSync(Uint8List(1024));

    await recordingRepo.insertRecording(
      LocalRecordingsCompanion(
        id: Value(recordingId),
        projectId: const Value('proj-1'),
        userId: const Value('user-a'),
        genreId: const Value('g-1'),
        title: const Value('Rec'),
        // Long enough for the create-time description rule (ENG-354), which
        // would otherwise stop this recording before the storyteller logic runs.
        description: const Value('A description with enough substance'),
        durationSeconds: const Value(10.0),
        fileSizeBytes: const Value(1024),
        format: const Value('m4a'),
        localFilePath: Value(f.path),
        uploadStatus: const Value('local'),
        storytellerId: Value(storytellerLocalId),
        recordedAt: Value(DateTime(2026, 1, 1)),
      ),
    );
    return f;
  }

  SyncEngineImpl buildEngine(
    MockClient httpClient, {
    DateTime Function() now = DateTime.now,
  }) {
    final authClient = AuthenticatedClient(
      client: httpClient,
      storage: mockStorage,
    );
    return SyncEngineImpl(
      recordingRepo: recordingRepo,
      storytellerRepo: storytellerRepo,
      connectivity: mockConnectivity,
      client: authClient,
      recordingApi: apiRepoFor(authClient),
      signedInUserId: () => 'user-a',
      now: now,
    );
  }

  test(
    'recording payload uses server id when storyteller syncs first',
    () async {
      const localId = 'stl_pending_1';
      await seedLocalStoryteller(localId);
      await seedRecordingWithStoryteller(
        recordingId: 'rec_with_local',
        storytellerLocalId: localId,
      );

      String? storytellerIdInPayload;

      final httpClient = MockClient((request) async {
        final path = request.url.path;

        if (request.method == 'POST' &&
            path == '/api/oc/projects/proj-1/storytellers') {
          return http.Response(
            jsonEncode({
              'id': 'srv-RECONCILED',
              'project_id': 'proj-1',
              'name': 'Pendente $localId',
              'sex': 'male',
              'external_acceptance_confirmed': true,
              'created_at': DateTime(2026, 1, 1).toIso8601String(),
            }),
            201,
          );
        }

        if (request.method == 'POST' && path == '/api/oc/recordings') {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          storytellerIdInPayload = body['storyteller_id'] as String?;
          return http.Response(jsonEncode({'id': 'srv-rec-1'}), 201);
        }

        if (request.method == 'POST' &&
            path == '/api/oc/recordings/upload-url') {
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

        if (request.method == 'POST' && path.contains('/confirm-upload')) {
          return http.Response(
            jsonEncode({'gcs_url': 'https://example/file'}),
            200,
          );
        }

        return http.Response('Not Found', 404);
      });

      final engine = buildEngine(httpClient);
      await engine.processQueue();

      expect(
        storytellerIdInPayload,
        'srv-RECONCILED',
        reason:
            'recording must reference the server-assigned id, not the local id',
      );

      httpClient.close();
    },
  );

  test(
    'recording.storytellerId is rewritten in local DB after storyteller sync',
    () async {
      const localId = 'stl_to_be_rewritten';
      await seedLocalStoryteller(localId);
      await seedRecordingWithStoryteller(
        recordingId: 'rec_rewrite',
        storytellerLocalId: localId,
      );

      final httpClient = MockClient((request) async {
        final path = request.url.path;

        if (request.method == 'POST' &&
            path == '/api/oc/projects/proj-1/storytellers') {
          return http.Response(
            jsonEncode({
              'id': 'srv-REWRITTEN',
              'project_id': 'proj-1',
              'name': 'Pendente $localId',
              'sex': 'male',
              'external_acceptance_confirmed': true,
              'created_at': DateTime(2026, 1, 1).toIso8601String(),
            }),
            201,
          );
        }
        if (request.method == 'POST' && path == '/api/oc/recordings') {
          return http.Response(jsonEncode({'id': 'srv-rec'}), 201);
        }
        if (request.method == 'POST' &&
            path == '/api/oc/recordings/upload-url') {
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
        if (request.method == 'POST' && path.contains('/confirm-upload')) {
          return http.Response(
            jsonEncode({'gcs_url': 'https://example/file'}),
            200,
          );
        }
        return http.Response('Not Found', 404);
      });

      final engine = buildEngine(httpClient);
      await engine.processQueue();

      final updatedRec = await recordingRepo.getRecordingById('rec_rewrite');
      expect(
        updatedRec?.storytellerId,
        'srv-REWRITTEN',
        reason:
            'after storyteller sync, recordings pointing to the local id must '
            'be rewritten so future fetches of the recording dont reference '
            'a stale local id',
      );

      httpClient.close();
    },
  );

  test(
    'recording is skipped when its storyteller failed to sync this round',
    () async {
      const localId = 'stl_will_fail';
      await seedLocalStoryteller(localId);
      await seedRecordingWithStoryteller(
        recordingId: 'rec_blocked',
        storytellerLocalId: localId,
      );

      var recordingCreateCalls = 0;

      final httpClient = MockClient((request) async {
        final path = request.url.path;

        if (request.method == 'POST' &&
            path == '/api/oc/projects/proj-1/storytellers') {
          return http.Response('boom', 500);
        }

        if (request.method == 'POST' && path == '/api/oc/recordings') {
          recordingCreateCalls++;
          return http.Response(jsonEncode({'id': 'srv-rec-x'}), 201);
        }

        if (request.method == 'POST' &&
            path == '/api/oc/recordings/upload-url') {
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

        if (request.method == 'POST' && path.contains('/confirm-upload')) {
          return http.Response(
            jsonEncode({'gcs_url': 'https://example/file'}),
            200,
          );
        }

        return http.Response('Not Found', 404);
      });

      final engine = buildEngine(httpClient);
      await engine.processQueue();

      expect(
        recordingCreateCalls,
        0,
        reason:
            'recording referencing an unsynced local storyteller must NOT call recording-create',
      );

      final blocked = await recordingRepo.getRecordingById('rec_blocked');
      expect(
        blocked!.uploadStatus,
        'local',
        reason:
            'a recording blocked on an unsynced storyteller must revert to '
            'local (re-enqueueable), not stay stranded in uploading',
      );
      expect(blocked.storytellerId, localId);

      httpClient.close();
    },
  );

  group('with two storytellers created offline', () {
    late List<String> tellersPosted;
    late Map<String, String?> tellerOf;
    late int tellerStatus;
    Completer<void>? holdTeller;
    late DateTime clock;

    setUp(() async {
      tellersPosted = [];
      tellerOf = {};
      tellerStatus = 201;
      holdTeller = null;
      clock = DateTime(2026, 12, 29, 9);
      await seedLocalStoryteller('stl_a');
      await seedLocalStoryteller('stl_b');
    });

    MockClient server() => MockClient((request) async {
      final path = request.url.path;
      if (path.endsWith('/storytellers')) {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        final key = body['client_key'] as String;
        tellersPosted.add(key);
        await holdTeller?.future;
        return http.Response(jsonEncode({'id': 'srv-$key'}), tellerStatus);
      }
      if (path == '/api/oc/recordings') {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        final key = body['client_key'] as String;
        tellerOf[key] = body['storyteller_id'] as String?;
        return http.Response(jsonEncode({'id': 'srv-$key'}), 201);
      }
      return http.Response(
        jsonEncode({'upload_url': 'https://s.test', 'content_type': 'a/b'}),
        200,
      );
    });

    Storyteller listed(String id) => Storyteller(
      id: id,
      projectId: 'proj-1',
      name: id,
      sex: StorytellerSex.male,
      externalAcceptanceConfirmed: true,
      createdAt: DateTime(2026, 1, 1),
      createdByUserId: 'user-a',
    );

    test(
      'a recording saved from a draft written before they were sent, and '
      'after the list was refreshed, goes up with its own storyteller',
      () async {
        final engine = buildEngine(server(), now: () => clock);
        await engine.processQueue();
        await storytellerRepo.upsertAll([
          listed('srv-stl_a'),
          listed('srv-stl_b'),
        ], 'proj-1');

        await seedRecordingWithStoryteller(
          recordingId: 'rec_b',
          storytellerLocalId: 'stl_b',
        );
        await engine.processQueue();

        expect(tellerOf, {'rec_b': 'srv-stl_b'});
        expect(tellersPosted, ['stl_a', 'stl_b']);
      },
    );

    test('one asked for while the pass is sending it is posted once', () async {
      holdTeller = Completer<void>();
      final engine = buildEngine(server(), now: () => clock);
      final pass = engine.processQueue();
      await pumpEventQueue();
      final asked = engine.sendStoryteller('stl_a');
      await pumpEventQueue();

      holdTeller!.complete();

      expect(await asked, 'srv-stl_a');
      await pass;
      expect(tellersPosted, ['stl_a', 'stl_b']);
    });

    test('one sent on request after the pass had listed it is not posted '
        'again', () async {
      final first = holdTeller = Completer<void>();
      final engine = buildEngine(server(), now: () => clock);
      final pass = engine.processQueue();
      await pumpEventQueue();
      holdTeller = null;
      expect(await engine.sendStoryteller('stl_b'), 'srv-stl_b');

      first.complete();
      await pass;

      expect(tellersPosted, ['stl_a', 'stl_b']);
      expect((await storytellerRepo.getRowById('stl_b'))!.syncStatus, 'synced');
    });

    group('refused by the server', () {
      Future<void> passTheUsualWait() => db
          .update(db.localStorytellers)
          .write(
            LocalStorytellersCompanion(lastRetryAt: Value(DateTime(2000))),
          );

      late SyncEngineImpl engine;
      setUp(() async {
        await storytellerRepo.delete('stl_b');
        await seedRecordingWithStoryteller(
          recordingId: 'rec_a',
          storytellerLocalId: 'stl_a',
        );
        tellerStatus = 422;
        engine = buildEngine(server(), now: () => clock);
        await engine.processQueue();
        await passTheUsualWait();
      });

      test('starts no pass by itself for a quarter of an hour, and the '
          'recording stays with its storyteller', () async {
        expect(await engine.hasSomethingToSend(), isFalse);
        clock = clock.add(const Duration(minutes: 14));
        expect(await engine.hasSomethingToSend(), isFalse);
        clock = clock.add(const Duration(minutes: 1));
        expect(await engine.hasSomethingToSend(), isTrue);

        final waiting = await recordingRepo.getRecordingById('rec_a');
        expect(waiting!.uploadStatus, 'local');
        expect(waiting.storytellerId, 'stl_a');
        expect(waiting.retryCount, 0);
        expect(tellerOf, isEmpty);
      });

      test('corrected, goes in the next pass with its recording', () async {
        await storytellerRepo.updateUnsent('stl_a', name: 'Rosa');
        expect(await engine.hasSomethingToSend(), isTrue);

        tellerStatus = 201;
        await engine.processQueue();

        expect(tellerOf, {'rec_a': 'srv-stl_a'});
      });

      test('is tried again by a pass someone asks for', () async {
        await engine.processQueue();
        expect(tellersPosted, ['stl_a', 'stl_a']);
      });
    });

    test('a server out of reach is no refusal', () async {
      tellerStatus = 503;
      final engine = buildEngine(server(), now: () => clock);
      await engine.processQueue();
      await db
          .update(db.localStorytellers)
          .write(
            LocalStorytellersCompanion(lastRetryAt: Value(DateTime(2000))),
          );
      expect(await engine.hasSomethingToSend(), isTrue);
    });
  });
}
