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

String? _signedInAsA() => 'user-a';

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
    tempDir = Directory.systemTemp.createTempSync('sync_storyteller_test');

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

  Storyteller makeStoryteller({
    String id = 'stl_local_1',
    String projectId = 'proj-1',
    String name = 'João',
    String? createdByUserId = 'user-a',
  }) {
    return Storyteller(
      id: id,
      projectId: projectId,
      name: name,
      sex: StorytellerSex.male,
      externalAcceptanceConfirmed: true,
      createdAt: DateTime(2026, 1, 1),
      createdByUserId: createdByUserId,
    );
  }

  SyncEngineImpl buildEngine(
    MockClient httpClient, {
    String? Function() signedInUserId = _signedInAsA,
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
      signedInUserId: signedInUserId,
    );
  }

  group('storyteller sync', () {
    test(
      'pending storyteller is POSTed and gets serverId on success',
      () async {
        await storytellerRepo.insertLocal(
          makeStoryteller(id: 'stl_pending', name: 'João'),
          syncStatus: 'local',
        );

        final receivedBodies = <Map<String, dynamic>>[];
        final httpClient = MockClient((request) async {
          if (request.method == 'POST' &&
              request.url.path == '/api/oc/projects/proj-1/storytellers') {
            receivedBodies.add(
              jsonDecode(request.body) as Map<String, dynamic>,
            );
            return http.Response(
              jsonEncode({
                'id': 'srv-storyteller-1',
                'project_id': 'proj-1',
                'name': 'João',
                'sex': 'male',
                'external_acceptance_confirmed': true,
                'created_at': DateTime(2026, 1, 1).toIso8601String(),
              }),
              201,
            );
          }
          return http.Response('Not Found', 404);
        });

        final engine = buildEngine(httpClient);
        await engine.processQueue();

        expect(receivedBodies.length, 1);
        expect(receivedBodies.single['name'], 'João');

        final pendingAfter = await storytellerRepo.getPendingSyncs();
        expect(pendingAfter, isEmpty);

        final all = await storytellerRepo.getByProject('proj-1', 'user-a');
        expect(all.length, 1);

        httpClient.close();
      },
    );

    test('a storyteller whose answer was lost is sent again with the same '
        'key, and the list shows one', () async {
      await storytellerRepo.insertLocal(
        makeStoryteller(id: 'stl_lost', name: 'João'),
      );
      final keys = <Object?>[];
      final httpClient = MockClient((request) async {
        keys.add((jsonDecode(request.body) as Map)['client_key']);
        if (keys.length == 1) throw const SocketException('answer lost');
        return http.Response(jsonEncode({'id': 'srv-joao'}), 200);
      });
      final engine = buildEngine(httpClient);

      await engine.processQueue();
      await (db.update(
        db.localStorytellers,
      )..where((t) => t.id.equals('stl_lost'))).write(
        LocalStorytellersCompanion(lastRetryAt: Value(DateTime(2000))),
      );
      await engine.processQueue();

      expect(keys, ['stl_lost', 'stl_lost']);
      expect(
        await storytellerRepo.getByProject('proj-1', 'user-a'),
        hasLength(1),
      );
      httpClient.close();
    });

    group('a storyteller whose answer was lost', () {
      late Map<String, Map<String, dynamic>> held;
      late List<String> edits;
      late int editsToRefuse;
      late int refusal;
      late Map<String, dynamic> serverAdds;

      MockClient server() {
        held = {};
        edits = [];
        editsToRefuse = 0;
        refusal = 500;
        serverAdds = {};
        var answers = 0;
        return MockClient((request) async {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          if (request.method == 'PATCH') {
            edits.add(request.url.path);
            if (editsToRefuse-- > 0) return http.Response('boom', refusal);
            final id = request.url.pathSegments.last;
            held[id]!.addAll(body);
            return http.Response(jsonEncode(held[id]), 200);
          }
          final key = body['client_key'] as String;
          final created = held.putIfAbsent(
            'srv-$key',
            () => {...body, ...serverAdds, 'id': 'srv-$key'},
          );
          if (++answers == 1) throw const SocketException('answer lost');
          return http.Response(jsonEncode(created), 200);
        });
      }

      Future<void> nextTry() =>
          (db.update(
            db.localStorytellers,
          )..where((t) => t.id.equals('stl_lost'))).write(
            LocalStorytellersCompanion(lastRetryAt: Value(DateTime(2000))),
          );

      setUp(() async {
        await storytellerRepo.insertLocal(
          makeStoryteller(id: 'stl_lost', name: 'Ana'),
        );
      });

      test('and renamed is one storyteller on the server, with the new '
          'name', () async {
        final engine = buildEngine(server());
        await engine.processQueue();
        await storytellerRepo.updateUnsent('stl_lost', name: 'Ana Maria');
        await nextTry();
        await engine.processQueue();

        expect(held.values.map((s) => s['name']), ['Ana Maria']);
        expect(await storytellerRepo.getPendingSyncs(), isEmpty);
      });

      test('and renamed, with the edit refused once, waits and is put '
          'right on the next pass', () async {
        final engine = buildEngine(server());
        editsToRefuse = 1;
        await engine.processQueue();
        await storytellerRepo.updateUnsent('stl_lost', name: 'Ana Maria');
        await nextTry();
        await engine.processQueue();

        expect(held.values.map((s) => s['name']), ['Ana']);
        expect(await storytellerRepo.getPendingSyncs(), hasLength(1));

        await nextTry();
        await engine.processQueue();

        expect(held.values.map((s) => s['name']), ['Ana Maria']);
        expect(await storytellerRepo.getPendingSyncs(), isEmpty);
      });

      test('and renamed, with the edit refused for the session, waits and '
          'spends no try', () async {
        final engine = buildEngine(server());
        editsToRefuse = 1;
        refusal = 401;
        await engine.processQueue();
        await storytellerRepo.updateUnsent('stl_lost', name: 'Ana Maria');
        await nextTry();
        final [before] = await storytellerRepo.getPendingSyncs();
        await engine.processQueue();

        final [after] = await storytellerRepo.getPendingSyncs();
        expect(after.retryCount, before.retryCount);
        expect(after.syncStatus, before.syncStatus);
      });

      test(
        'with its place and age cleared reaches the server cleared',
        () async {
          Future<void> write(String? location, int? age) =>
              (db.update(
                db.localStorytellers,
              )..where((t) => t.id.equals('stl_lost'))).write(
                LocalStorytellersCompanion(
                  location: Value(location),
                  age: Value(age),
                ),
              );
          final engine = buildEngine(server());
          await write('Aracaju', 42);
          await engine.processQueue();
          await write(null, null);
          await nextTry();
          await engine.processQueue();

          final [onServer] = held.values.toList();
          expect(onServer['location'], isNull);
          expect(onServer['age'], isNull);
          expect(await storytellerRepo.getPendingSyncs(), isEmpty);
        },
      );

      test('answered with an empty place for none sends no edit', () async {
        final engine = buildEngine(server());
        serverAdds = {'location': '', 'dialect': ''};
        await engine.processQueue();
        await nextTry();
        await engine.processQueue();

        expect(edits, isEmpty);
        expect(await storytellerRepo.getPendingSyncs(), isEmpty);
      });

      test('and unchanged is sent again with no edit', () async {
        final engine = buildEngine(server());
        await engine.processQueue();
        await nextTry();
        await engine.processQueue();

        expect(held, hasLength(1));
        expect(edits, isEmpty);
        expect(await storytellerRepo.getPendingSyncs(), isEmpty);
      });
    });

    test('a storyteller deleted before its turn is not sent', () async {
      await storytellerRepo.insertLocal(
        makeStoryteller(id: 'stl_a', name: 'A'),
      );
      await storytellerRepo.insertLocal(
        makeStoryteller(id: 'stl_b', name: 'B'),
      );
      final sent = <String>[];
      final httpClient = MockClient((request) async {
        final name = (jsonDecode(request.body) as Map)['name'] as String;
        sent.add(name);
        await storytellerRepo.delete(name == 'A' ? 'stl_b' : 'stl_a');
        return http.Response(jsonEncode({'id': 'srv-$name'}), 201);
      });

      await buildEngine(httpClient).processQueue();

      expect(sent, hasLength(1));
      httpClient.close();
    });

    test('a storyteller edited before its turn is sent once, with the new '
        'name', () async {
      await storytellerRepo.insertLocal(
        makeStoryteller(id: 'stl_a', name: 'A'),
      );
      await storytellerRepo.insertLocal(
        makeStoryteller(id: 'stl_b', name: 'B'),
      );
      final sent = <String>[];
      final httpClient = MockClient((request) async {
        final name = (jsonDecode(request.body) as Map)['name'] as String;
        sent.add(name);
        await storytellerRepo.updateUnsent(
          name == 'A' ? 'stl_b' : 'stl_a',
          name: 'Renamed',
        );
        return http.Response(jsonEncode({'id': 'srv-$name'}), 201);
      });

      final engine = buildEngine(httpClient);
      await engine.processQueue();
      await engine.processQueue();

      expect(sent, hasLength(2));
      expect(sent.last, 'Renamed');
      httpClient.close();
    });

    test('storyteller sync runs BEFORE recording uploads', () async {
      await storytellerRepo.insertLocal(
        makeStoryteller(id: 'stl_first', name: 'First'),
        syncStatus: 'local',
      );

      final testFile = File('${tempDir.path}/order_test.m4a');
      testFile.writeAsBytesSync(Uint8List(1024));

      await recordingRepo.insertRecording(
        LocalRecordingsCompanion(
          id: const Value('rec_after'),
          projectId: const Value('proj-1'),
          userId: const Value('user-a'),
          genreId: const Value('g-1'),
          title: const Value('Rec After Storyteller'),
          // Long enough for the create-time description rule (ENG-354), which
          // would otherwise stop the recording before its create is issued.
          description: const Value('A description with enough substance'),
          durationSeconds: const Value(10.0),
          fileSizeBytes: const Value(1024),
          format: const Value('m4a'),
          localFilePath: Value(testFile.path),
          uploadStatus: const Value('local'),
          storytellerId: const Value('stl_first'),
          recordedAt: Value(DateTime(2026, 1, 1)),
        ),
      );

      final order = <String>[];
      final httpClient = MockClient((request) async {
        final path = request.url.path;

        if (request.method == 'POST' &&
            path == '/api/oc/projects/proj-1/storytellers') {
          order.add('storyteller');
          return http.Response(
            jsonEncode({
              'id': 'srv-first',
              'project_id': 'proj-1',
              'name': 'First',
              'sex': 'male',
              'external_acceptance_confirmed': true,
              'created_at': DateTime(2026, 1, 1).toIso8601String(),
            }),
            201,
          );
        }

        if (request.method == 'POST' && path == '/api/oc/recordings') {
          order.add('recording-create');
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

      expect(
        order.indexOf('storyteller'),
        lessThan(order.indexOf('recording-create')),
        reason: 'storyteller sync must happen before recording upload',
      );

      httpClient.close();
    });

    test('a storyteller whose last retry was stamped by a clock running '
        'ahead is sent on the next pass', () async {
      await storytellerRepo.insertLocal(
        makeStoryteller(id: 'stl_ahead', name: 'Ahead'),
        syncStatus: 'failed',
      );
      await (db.update(
        db.localStorytellers,
      )..where((t) => t.id.equals('stl_ahead'))).write(
        LocalStorytellersCompanion(
          retryCount: const Value(1),
          lastRetryAt: Value(DateTime.now().add(const Duration(days: 1))),
        ),
      );
      final posted = <String>[];
      final httpClient = MockClient((request) async {
        if (request.method == 'POST' &&
            request.url.path == '/api/oc/projects/proj-1/storytellers') {
          posted.add((jsonDecode(request.body) as Map)['name'] as String);
          return http.Response(jsonEncode({'id': 'srv-ahead'}), 201);
        }
        return http.Response('Not Found', 404);
      });

      await buildEngine(httpClient).processQueue();

      expect(posted, ['Ahead']);
      httpClient.close();
    });

    test('failed POST increments retryCount and keeps row pending', () async {
      await storytellerRepo.insertLocal(
        makeStoryteller(id: 'stl_fail', name: 'WillFail'),
        syncStatus: 'local',
      );

      final httpClient = MockClient((request) async {
        if (request.method == 'POST' &&
            request.url.path == '/api/oc/projects/proj-1/storytellers') {
          return http.Response('boom', 500);
        }
        return http.Response('Not Found', 404);
      });

      final engine = buildEngine(httpClient);
      await engine.processQueue();

      final pending = await storytellerRepo.getPendingSyncs();
      expect(pending.length, 1);
      expect(pending.single.retryCount, 1);
      expect(pending.single.syncStatus, 'failed');

      httpClient.close();
    });

    group('a storyteller that failed before', () {
      Future<void> failedBefore(
        String id, {
        required int tries,
        required Duration ago,
      }) async {
        await storytellerRepo.insertLocal(
          makeStoryteller(id: id, name: id),
          syncStatus: 'failed',
        );
        await (db.update(
          db.localStorytellers,
        )..where((t) => t.id.equals(id))).write(
          LocalStorytellersCompanion(
            retryCount: Value(tries),
            lastRetryAt: Value(DateTime.now().subtract(ago)),
          ),
        );
      }

      test('is sent after many failures once the longest wait has passed, '
          'and its recording follows', () async {
        await failedBefore(
          'stl_stuck',
          tries: 50,
          ago: const Duration(minutes: 2),
        );
        final audio = File('${tempDir.path}/stuck.m4a')
          ..writeAsBytesSync(Uint8List(1024));
        await recordingRepo.insertRecording(
          LocalRecordingsCompanion(
            id: const Value('rec_stuck'),
            projectId: const Value('proj-1'),
            userId: const Value('user-a'),
            genreId: const Value('g-1'),
            title: const Value('Told by the stuck storyteller'),
            description: const Value('A description with enough substance'),
            durationSeconds: const Value(10.0),
            fileSizeBytes: const Value(1024),
            format: const Value('m4a'),
            localFilePath: Value(audio.path),
            uploadStatus: const Value('local'),
            storytellerId: const Value('stl_stuck'),
            recordedAt: Value(DateTime(2026, 1, 1)),
          ),
        );
        Object? sentStorytellerId;
        final httpClient = MockClient((request) async {
          final path = request.url.path;
          if (path == '/api/oc/projects/proj-1/storytellers') {
            return http.Response(jsonEncode({'id': 'srv-stuck'}), 201);
          }
          if (path == '/api/oc/recordings') {
            sentStorytellerId =
                (jsonDecode(request.body) as Map)['storyteller_id'];
            return http.Response(jsonEncode({'id': 'srv-rec'}), 201);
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
          if (path.contains('/confirm-upload')) {
            return http.Response(jsonEncode({'gcs_url': 'https://x/f'}), 200);
          }
          if (request.url.host == 'storage.googleapis.com') {
            return http.Response('', 200);
          }
          return http.Response('Not Found', 404);
        });

        await buildEngine(httpClient).processQueue();

        expect(sentStorytellerId, 'srv-stuck');
        final storyteller = await storytellerRepo.getRowById('stl_stuck');
        expect(storyteller!.syncStatus, 'synced');
        final recording = await recordingRepo.getRecordingById('rec_stuck');
        expect(recording!.uploadStatus, 'uploaded');
        httpClient.close();
      });

      test('is not sent again in the round right after it fails', () async {
        await failedBefore(
          'stl_again',
          tries: 9,
          ago: const Duration(minutes: 2),
        );
        var posts = 0;
        final httpClient = MockClient((_) async {
          posts++;
          return http.Response('boom', 500);
        });
        final engine = buildEngine(httpClient);

        await engine.processQueue();
        await engine.processQueue();

        expect(posts, 1);
        httpClient.close();
      });
    });

    test('a sign-in the server no longer accepts stops the storytellers, '
        'spends no try, and they are sent once the session is back', () async {
      await storytellerRepo.insertLocal(
        makeStoryteller(id: 'stl_expired', name: 'Expired'),
      );
      await storytellerRepo.insertLocal(
        makeStoryteller(id: 'stl_next', name: 'Next'),
      );
      var accepted = false;
      var refused = 0;
      final httpClient = MockClient((request) async {
        if (!accepted) {
          refused++;
          return http.Response('', 401);
        }
        final name = (jsonDecode(request.body) as Map)['name'];
        return http.Response(jsonEncode({'id': 'srv-$name'}), 201);
      });
      final engine = buildEngine(httpClient);

      await engine.processQueue();
      final waiting = await storytellerRepo.getPendingSyncs();
      accepted = true;
      await engine.processQueue();

      expect(refused, 1);
      expect(
        {for (final r in waiting) r.id: (r.syncStatus, r.retryCount)},
        {'stl_expired': ('local', 0), 'stl_next': ('local', 0)},
      );
      expect(await storytellerRepo.getPendingSyncs(), isEmpty);
      httpClient.close();
    });

    test(
      'storyteller failure does NOT abort processing of other storytellers',
      () async {
        await storytellerRepo.insertLocal(
          makeStoryteller(id: 'stl_bad', name: 'Bad', projectId: 'proj-1'),
          syncStatus: 'local',
        );
        await storytellerRepo.insertLocal(
          makeStoryteller(id: 'stl_good', name: 'Good', projectId: 'proj-2'),
          syncStatus: 'local',
        );

        final httpClient = MockClient((request) async {
          final path = request.url.path;
          if (request.method == 'POST' &&
              path == '/api/oc/projects/proj-1/storytellers') {
            return http.Response('boom', 500);
          }
          if (request.method == 'POST' &&
              path == '/api/oc/projects/proj-2/storytellers') {
            return http.Response(
              jsonEncode({
                'id': 'srv-good',
                'project_id': 'proj-2',
                'name': 'Good',
                'sex': 'male',
                'external_acceptance_confirmed': true,
                'created_at': DateTime(2026, 1, 1).toIso8601String(),
              }),
              201,
            );
          }
          return http.Response('Not Found', 404);
        });

        final engine = buildEngine(httpClient);
        await engine.processQueue();

        final pending = await storytellerRepo.getPendingSyncs();
        expect(pending.length, 1);
        expect(pending.single.id, 'stl_bad');

        httpClient.close();
      },
    );

    group('with storytellers of two people waiting', () {
      late List<String> postedNames;
      late MockClient httpClient;

      setUp(() async {
        await storytellerRepo.insertLocal(
          makeStoryteller(id: 'stl_a', name: 'Of A', createdByUserId: 'user-a'),
          syncStatus: 'local',
        );
        await storytellerRepo.insertLocal(
          makeStoryteller(id: 'stl_b', name: 'Of B', createdByUserId: 'user-b'),
          syncStatus: 'local',
        );
        postedNames = [];
        httpClient = MockClient((request) async {
          if (request.method == 'POST' &&
              request.url.path == '/api/oc/projects/proj-1/storytellers') {
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            postedNames.add(body['name'] as String);
            return http.Response(
              jsonEncode({'id': 'srv-${body['name']}'}),
              201,
            );
          }
          return http.Response('Not Found', 404);
        });
      });

      tearDown(() => httpClient.close());

      test('a pass sends only the signed-in person\'s storyteller', () async {
        await buildEngine(httpClient).processQueue();

        expect(postedNames, ['Of A']);
        final ofB = await storytellerRepo.getRowById('stl_b');
        expect((ofB!.syncStatus, ofB.retryCount), ('local', 0));
      });

      test(
        'a sign-out mid-pass sends nothing more and spends no retry',
        () async {
          await storytellerRepo.insertLocal(
            makeStoryteller(id: 'stl_a2', name: 'Also of A'),
            syncStatus: 'local',
          );

          await buildEngine(
            httpClient,
            signedInUserId: () => postedNames.isEmpty ? 'user-a' : null,
          ).processQueue();

          expect(postedNames, hasLength(1));
          final unsent = postedNames.single == 'Of A' ? 'stl_a2' : 'stl_a';
          final row = await storytellerRepo.getRowById(unsent);
          expect((row!.syncStatus, row.retryCount), ('local', 0));
        },
      );

      test(
        'with nobody signed in a pass sends nothing and spends no retry',
        () async {
          await storytellerRepo.insertLocal(
            makeStoryteller(id: 'stl_nobody', createdByUserId: null),
            syncStatus: 'local',
          );

          await buildEngine(
            httpClient,
            signedInUserId: () => null,
          ).processQueue();

          expect(postedNames, isEmpty);
          final rows = await storytellerRepo.getPendingSyncs();
          expect(
            {for (final r in rows) r.id: (r.syncStatus, r.retryCount)},
            {
              'stl_a': ('local', 0),
              'stl_b': ('local', 0),
              'stl_nobody': ('local', 0),
            },
          );
        },
      );
    });
  });
}
