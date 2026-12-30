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
import 'package:oral_collector/features/recording/data/local_recording_to_entity.dart';
import 'package:oral_collector/features/recording/data/repositories/local_recording_repository.dart';
import 'package:oral_collector/features/recording/data/services/recording_split_persister.dart';
import 'package:oral_collector/features/storyteller/data/repositories/local_storyteller_repository.dart';
import 'package:oral_collector/features/sync/data/repositories/sync_engine.dart';
import 'package:oral_collector/features/sync/domain/repositories/connectivity_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../support/failing_preferences.dart';
import '../../../../support/sync_engine_api.dart';

class MockConnectivity extends Mock implements ConnectivityService {}

class MockSecureStorage extends Mock implements FlutterSecureStorage {}

class _KeepingServer {
  _KeepingServer({
    this.loseAnswerOfCreate,
    this.answerFirstCreate,
    this.neverGetsFirstCreate = false,
  });

  final bool neverGetsFirstCreate;

  var deletesRefused = false;
  final createBodies = <Map<String, dynamic>>[];
  int? getAnswers;
  var conflictOnReplay = false;
  Future<void> Function()? onListing;
  var gets = 0;
  final int? loseAnswerOfCreate;
  final Future<void>? answerFirstCreate;
  final firstCreateArrived = Completer<void>();
  final recordings = <Map<String, dynamic>>[];
  final uploads = <(String, int)>[];
  var _creates = 0;
  var _made = 0;

  Map<String, dynamic>? _byId(String id) =>
      recordings.where((r) => r['id'] == id).firstOrNull;

  http.Response _json(Object body, int status) =>
      http.Response(jsonEncode(body), status);

  late final client = MockClient((request) async {
    if (request.url.host == 'storage.googleapis.com') {
      uploads.add((request.url.path.substring(1), request.bodyBytes.length));
      return http.Response('', 200);
    }
    final path = request.url.path;
    final body = request.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(request.body) as Map<String, dynamic>;
    if (request.method == 'POST' && path == '/api/oc/recordings') {
      _creates++;
      createBodies.add(body);
      if (_creates == 1 && answerFirstCreate != null) {
        firstCreateArrived.complete();
        await answerFirstCreate;
        if (neverGetsFirstCreate) {
          throw http.ClientException('connection closed');
        }
      }
      final key = body['client_key'];
      final sent = recordings
          .where(
            (r) =>
                key != null && r['client_key'] == key && r['gcs_url'] == null,
          )
          .firstOrNull;
      if (sent != null && conflictOnReplay) return _json({}, 409);
      if (sent != null) return _json(sent, 200);
      final made = {
        ...body,
        'id': 'srv-${++_made}',
        'user_id': 'user-a',
        'upload_status': 'local',
        'cleaning_status': 'pending',
      };
      recordings.add(made);
      if (_creates == loseAnswerOfCreate) {
        throw http.ClientException('connection closed');
      }
      return _json(made, 201);
    }
    if (request.method == 'POST' && path == '/api/oc/recordings/upload-url') {
      return _json({
        'upload_url': 'https://storage.googleapis.com/${body['recording_id']}',
        'content_type': 'audio/mp4',
      }, 200);
    }
    if (request.method == 'GET' && path == '/api/oc/recordings') {
      await onListing?.call();
      return _json(recordings, 200);
    }
    final confirmed = RegExp(
      r'^/api/oc/recordings/([^/]+)/confirm-upload$',
    ).firstMatch(path);
    if (request.method == 'POST' && confirmed != null) {
      final held = _byId(confirmed.group(1)!)!;
      if (uploads.lastWhere((u) => u.$1 == held['id']).$2 !=
          held['file_size_bytes']) {
        return _json({'code': 'UPLOAD_SIZE_MISMATCH'}, 400);
      }
      held['gcs_url'] = 'https://example/${held['id']}';
      held['upload_status'] = 'uploaded';
      return _json({'gcs_url': held['gcs_url']}, 200);
    }
    final edited = RegExp(r'^/api/oc/recordings/([^/]+)$').firstMatch(path);
    if (request.method == 'GET' && edited != null) {
      gets++;
      if (getAnswers case final status?) return http.Response('', status);
      final held = _byId(edited.group(1)!);
      return held == null ? http.Response('', 404) : _json(held, 200);
    }
    if (request.method == 'DELETE' && edited != null) {
      if (deletesRefused) throw http.ClientException('connection closed');
      recordings.removeWhere((r) => r['id'] == edited.group(1));
      return http.Response('', 204);
    }
    if (request.method == 'PATCH' && edited != null) {
      final held = _byId(edited.group(1)!)!..addAll(body);
      return _json(held, 200);
    }
    return http.Response('Not Found', 404);
  });
}

class _DeletingOnLookup extends LocalRecordingRepository {
  _DeletingOnLookup(super.db, this.onFirstLookup);

  final Future<void> Function() onFirstLookup;
  var _done = false;

  @override
  Future<LocalRecording?> getRecordingByServerId(String serverId) async {
    if (!_done) {
      _done = true;
      await onFirstLookup();
    }
    return super.getRecordingByServerId(serverId);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late LocalRecordingRepository recordingRepo;
  late MockConnectivity connectivity;
  late MockSecureStorage storage;
  late Directory tempDir;
  var clock = DateTime(2026, 11, 18, 12);
  var signedInNow = 'user-a';

  setUp(() {
    clock = DateTime(2026, 11, 18, 12);
    signedInNow = 'user-a';
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    recordingRepo = LocalRecordingRepository(db);
    connectivity = MockConnectivity();
    storage = MockSecureStorage();
    tempDir = Directory.systemTemp.createTempSync('create_key');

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

  SyncEngineImpl engineOver(
    _KeepingServer server, {
    LocalRecordingRepository? repo,
    String? signedIn,
  }) {
    final authClient = AuthenticatedClient(
      client: server.client,
      storage: storage,
    );
    return SyncEngineImpl(
      recordingRepo: repo ?? recordingRepo,
      storytellerRepo: LocalStorytellerRepository(db),
      connectivity: connectivity,
      client: authClient,
      recordingApi: apiRepoFor(authClient),
      signedInUserId: () => signedIn ?? signedInNow,
      now: () => clock,
    );
  }

  String audio(String name, {int bytes = 1024}) {
    final file = File('${tempDir.path}/$name.m4a')
      ..writeAsBytesSync(Uint8List(bytes));
    return file.path;
  }

  LocalRecordingsCompanion recording(String id, String title) =>
      LocalRecordingsCompanion(
        id: Value(id),
        projectId: const Value('proj-1'),
        userId: const Value('user-a'),
        genreId: const Value('g-1'),
        title: Value(title),
        description: const Value('Ruth 1:4, told aloud in Hawaiian.'),
        durationSeconds: const Value(5.4),
        fileSizeBytes: const Value(1024),
        format: const Value('m4a'),
        localFilePath: Value(audio(id)),
        recordedAt: Value(DateTime(2026, 11, 18)),
      );

  Future<void> pastItsBackoff(String id) => recordingRepo.updateRecording(
    id,
    LocalRecordingsCompanion(lastRetryAt: Value(DateTime(2026, 11, 18))),
  );

  test('a part sent again after its answer was lost goes on as the part the '
      'server already made, and each part\'s audio goes to its own', () async {
    await recordingRepo.insertRecording(
      recording('parent', 'Ruth: the sons marry').copyWith(
        uploadStatus: const Value('uploaded'),
        serverId: const Value('srv-parent'),
      ),
    );
    final parent = await recordingRepo.getRecordingById('parent');
    await recordingRepo.splitRecordingReplacingParent(
      parent: localRecordingToEntity(parent!),
      segments: [
        for (final i in [1, 2])
          SplitSegmentSpec(
            id: 'part-$i',
            title: 'Ruth: the sons marry',
            localFilePath: audio('part$i'),
            durationSeconds: 5.4,
            fileSizeBytes: 1024,
          ),
      ],
      owner: 'user-a',
    );
    final server = _KeepingServer(loseAnswerOfCreate: 1);
    final engine = engineOver(server);

    await engine.processQueue();
    await pastItsBackoff('part-1');
    await engine.processQueue();

    expect(
      server.recordings.map(
        (r) => (r['title'], r['split_index'], r['client_key'], r['gcs_url']),
      ),
      [
        ('Ruth: the sons marry', 0, 'part-1', 'https://example/srv-1'),
        ('Ruth: the sons marry', 1, 'part-2', 'https://example/srv-2'),
      ],
      reason: 'the part sent again made a third, empty recording',
    );
    for (final (part, serverId) in [('part-1', 'srv-1'), ('part-2', 'srv-2')]) {
      final row = await recordingRepo.getRecordingById(part);
      expect((row!.serverId, row.uploadStatus), (serverId, 'uploaded'));
    }
    server.client.close();
  });

  test('a recording renamed between two sends goes on as the one the server '
      'made, and takes the new name', () async {
    await recordingRepo.insertRecording(recording('rec-1', 'Ruth at the well'));
    final server = _KeepingServer(loseAnswerOfCreate: 1);
    final engine = engineOver(server);

    await engine.processQueue();
    await recordingRepo.updateRecording(
      'rec-1',
      const LocalRecordingsCompanion(title: Value('Ruth gleans')),
    );
    await pastItsBackoff('rec-1');
    await engine.processQueue();

    expect(
      server.recordings.map(
        (r) => (r['id'], r['title'], r['client_key'], r['gcs_url']),
      ),
      [('srv-1', 'Ruth gleans', 'rec-1', 'https://example/srv-1')],
      reason: 'the server kept the name of the first send',
    );
    final row = await recordingRepo.getRecordingById('rec-1');
    expect((row!.serverId, row.uploadStatus), ('srv-1', 'uploaded'));
    server.client.close();
  });

  test('a recording whose audio was cut between two sends goes on as the one '
      'the server made, and takes the new audio', () async {
    await recordingRepo.insertRecording(recording('rec-1', 'Ruth at the well'));
    final server = _KeepingServer(loseAnswerOfCreate: 1);
    final engine = engineOver(server);

    await engine.processQueue();
    await recordingRepo.replaceAudioAndQueueResend(
      recordingId: 'rec-1',
      newFilePath: audio('cut', bytes: 512),
      newDurationSeconds: 2.7,
      newFileSizeBytes: 512,
      editedBy: 'user-a',
    );
    await pastItsBackoff('rec-1');
    await engine.processQueue();

    expect(
      server.recordings.map(
        (r) => (
          r['id'],
          r['duration_seconds'],
          r['file_size_bytes'],
          r['gcs_url'],
        ),
      ),
      [('srv-1', 2.7, 512, 'https://example/srv-1')],
      reason: 'the server refused the new audio against the first size',
    );
    expect(server.uploads, [('srv-1', 512)]);
    final row = await recordingRepo.getRecordingById('rec-1');
    expect((row!.serverId, row.uploadStatus), ('srv-1', 'uploaded'));
    server.client.close();
  });

  test('a recording sent again whose first copy another row already took '
      'goes on as a recording of its own', () async {
    await recordingRepo.insertRecording(recording('rec-1', 'Ruth at the well'));
    final server = _KeepingServer(loseAnswerOfCreate: 1);
    final engine = engineOver(server);

    await engine.processQueue();
    await recordingRepo.insertRecording(
      recording(
        'twin',
        'Ruth at the well',
      ).copyWith(serverId: const Value('srv-1')),
    );
    await pastItsBackoff('rec-1');
    await engine.processQueue();
    await pastItsBackoff('rec-1');
    await engine.processQueue();

    final rows = [
      for (final id in ['rec-1', 'twin'])
        await recordingRepo.getRecordingById(id),
    ];
    expect(
      rows.map((r) => (r!.id, r.serverId, r.uploadStatus)),
      [('rec-1', 'srv-2', 'uploaded'), ('twin', 'srv-1', 'uploaded')],
      reason: 'two rows on the phone held one recording of the server',
    );
    expect(server.recordings.map((r) => r['gcs_url']), [
      'https://example/srv-1',
      'https://example/srv-2',
    ]);
    server.client.close();
  });

  test('an upload stopped while its create is on the wire sends nothing '
      'more, and goes on as the same recording once put back', () async {
    await recordingRepo.insertRecording(recording('rec-1', 'Ruth at the well'));
    final answer = Completer<void>();
    final server = _KeepingServer(answerFirstCreate: answer.future);
    final engine = engineOver(server);

    final draining = engine.processQueue();
    await server.firstCreateArrived.future;
    final held = await recordingRepo.getRecordingById('rec-1');
    engine.stopUpload('rec-1');
    await recordingRepo.deleteRecording('rec-1');
    answer.complete();
    await draining;

    expect(server.recordings, hasLength(1));
    expect(server.uploads, isEmpty, reason: 'audio sent for a deleted row');

    await recordingRepo.insertRecording(
      held!.copyWith(uploadStatus: 'local').toCompanion(false),
    );
    await engine.processQueue();

    expect(
      server.recordings.map((r) => (r['id'], r['client_key'], r['gcs_url'])),
      [('srv-1', 'rec-1', 'https://example/srv-1')],
    );
    final row = await recordingRepo.getRecordingById('rec-1');
    expect((row!.serverId, row.uploadStatus), ('srv-1', 'uploaded'));
    server.client.close();
  });

  test('a stopped create that fails on the wire leaves the row put back '
      'untouched', () async {
    await recordingRepo.insertRecording(recording('rec-1', 'Ruth at the well'));
    final answer = Completer<void>();
    final server = _KeepingServer(
      answerFirstCreate: answer.future,
      loseAnswerOfCreate: 1,
    );
    final engine = engineOver(server);

    final draining = engine.processQueue();
    await server.firstCreateArrived.future;
    final held = await recordingRepo.getRecordingById('rec-1');
    engine.stopUpload('rec-1');
    await recordingRepo.deleteRecording('rec-1');
    await recordingRepo.insertRecording(
      held!.copyWith(uploadStatus: 'local').toCompanion(false),
    );
    answer.complete();
    await draining;

    final row = await recordingRepo.getRecordingById('rec-1');
    expect((row!.uploadStatus, row.retryCount), ('local', 0));
    server.client.close();
  });

  group('a recording deleted while its create is on the wire', () {
    Future<(_KeepingServer, SyncEngineImpl, LocalRecording)> deletedOnTheWire({
      required bool alreadyHasAudio,
      bool signedOutMeanwhile = false,
      bool byASplit = false,
    }) async {
      await recordingRepo.insertRecording(
        recording('rec-1', 'Ruth at the well'),
      );
      final answer = Completer<void>();
      final server = _KeepingServer(answerFirstCreate: answer.future);
      final engine = engineOver(server);
      final draining = engine.processQueue();
      await server.firstCreateArrived.future;
      final held = (await recordingRepo.getRecordingById('rec-1'))!;
      if (byASplit) {
        await RecordingSplitPersister(
          localRepo: recordingRepo,
          stopUpload: engine.stopUpload,
          triggerUpload: engine.processQueue,
        ).persist(
          parent: localRecordingToEntity(held),
          segments: const [],
          maker: 'user-a',
        );
      } else {
        engine.stopUpload('rec-1');
        await recordingRepo.deleteRecording('rec-1');
      }
      if (signedOutMeanwhile) signedInNow = 'user-b';
      answer.complete();
      await draining;
      if (alreadyHasAudio) {
        server.recordings.single['gcs_url'] = 'https://example/srv-1';
        server.recordings.single['upload_status'] = 'uploaded';
      }
      return (server, engine, held);
    }

    const undoWindow = Duration(minutes: 1);

    for (final byASplit in [false, true]) {
      test(
        'leaves nothing on the server once «Desfazer» can no longer be '
        'tapped${byASplit ? ', also when a split deleted it' : ''}',
        () async {
          final (server, engine, _) = await deletedOnTheWire(
            alreadyHasAudio: false,
            byASplit: byASplit,
          );

          clock = clock.add(undoWindow);
          await engine.processQueue();

          expect(server.uploads, isEmpty);
          expect(server.recordings, isEmpty);
          server.client.close();
        },
      );
    }

    test(
      'is not removed from the server while «Desfazer» can be tapped',
      () async {
        final (server, engine, _) = await deletedOnTheWire(
          alreadyHasAudio: false,
        );

        clock = clock.add(const Duration(seconds: 5));
        await engine.processQueue();

        expect(server.recordings.map((r) => r['id']), ['srv-1']);
        server.client.close();
      },
    );

    test('and brought back is sent once, with its audio', () async {
      final (server, engine, held) = await deletedOnTheWire(
        alreadyHasAudio: false,
      );
      await recordingRepo.insertRecording(
        held.copyWith(uploadStatus: 'local').toCompanion(false),
      );

      clock = clock.add(undoWindow);
      await engine.processQueue();

      expect(server.recordings.map((r) => (r['id'], r['gcs_url'])), [
        ('srv-1', 'https://example/srv-1'),
      ]);
      server.client.close();
    });

    test(
      "is not removed from the server when it is another person's",
      () async {
        final (server, engine, _) = await deletedOnTheWire(
          alreadyHasAudio: false,
        );
        server.recordings.single['user_id'] = 'user-b';

        clock = clock.add(undoWindow);
        await engine.processQueue();

        expect(server.recordings.map((r) => r['id']), ['srv-1']);
        server.client.close();
      },
    );

    test('is removed too when it was deleted after the server handed back '
        'the entry it already held', () async {
      await recordingRepo.insertRecording(
        recording('rec-1', 'Ruth at the well'),
      );
      final server = _KeepingServer(loseAnswerOfCreate: 1);
      await engineOver(server).processQueue();
      await pastItsBackoff('rec-1');
      late final SyncEngineImpl engine;
      final deletingRepo = _DeletingOnLookup(db, () async {
        engine.stopUpload('rec-1');
        await recordingRepo.deleteRecording('rec-1');
      });
      engine = engineOver(server, repo: deletingRepo);
      await engine.processQueue();
      expect(server.recordings, hasLength(1));

      clock = clock.add(undoWindow);
      await engine.processQueue();

      expect(server.recordings, isEmpty);
      server.client.close();
    });

    test('is removed too when it was deleted while the server was asked for '
        'the entry that holds the title', () async {
      await recordingRepo.insertRecording(
        recording('rec-1', 'Ruth at the well'),
      );
      final server = _KeepingServer(loseAnswerOfCreate: 1);
      await engineOver(server).processQueue();
      await pastItsBackoff('rec-1');
      server.conflictOnReplay = true;
      final engine = engineOver(server);
      server.onListing = () async {
        server.onListing = null;
        engine.stopUpload('rec-1');
        await recordingRepo.deleteRecording('rec-1');
      };
      await engine.processQueue();
      expect(server.recordings, hasLength(1));

      clock = clock.add(undoWindow);
      await engine.processQueue();

      expect(server.recordings, isEmpty);
      server.client.close();
    });

    test('is let go once the server says the entry is gone', () async {
      final (server, engine, _) = await deletedOnTheWire(
        alreadyHasAudio: false,
      );
      server.recordings.clear();
      clock = clock.add(undoWindow);
      await engine.processQueue();
      final asked = server.gets;

      await engine.processQueue();

      expect(server.gets, asked);
      server.client.close();
    });

    test(
      'is kept when the server refuses to say whether it is still there',
      () async {
        final (server, engine, _) = await deletedOnTheWire(
          alreadyHasAudio: false,
        );
        server.getAnswers = 422;
        clock = clock.add(undoWindow);
        await engine.processQueue();

        server.getAnswers = null;
        await engine.processQueue();

        expect(server.recordings, isEmpty);
        server.client.close();
      },
    );

    test(
      "is kept for the person who sent it while someone else is signed in",
      () async {
        final (server, engine, _) = await deletedOnTheWire(
          alreadyHasAudio: false,
        );
        clock = clock.add(undoWindow);
        server.getAnswers = 404;
        await engineOver(server, signedIn: 'user-b').processQueue();
        server.getAnswers = null;

        await engine.processQueue();

        expect(server.recordings, isEmpty);
        server.client.close();
      },
    );

    test('is kept for the person who sent it when they signed out while it '
        'was on the wire', () async {
      final (server, engine, _) = await deletedOnTheWire(
        alreadyHasAudio: false,
        signedOutMeanwhile: true,
      );
      clock = clock.add(undoWindow);
      server.getAnswers = 404;
      await engine.processQueue();
      server.getAnswers = null;
      signedInNow = 'user-a';

      await engine.processQueue();

      expect(server.recordings, isEmpty);
      server.client.close();
    });

    test('is removed in a later round, also after a restart, when the '
        'connection fell first', () async {
      final (server, engine, _) = await deletedOnTheWire(
        alreadyHasAudio: false,
      );
      server.deletesRefused = true;
      clock = clock.add(undoWindow);
      await engine.processQueue();
      expect(server.recordings, hasLength(1));

      server.deletesRefused = false;
      await engineOver(server).processQueue();

      expect(server.recordings, isEmpty);
      server.client.close();
    });

    test('is not removed from the server when the entry already has its '
        'audio', () async {
      final (server, engine, _) = await deletedOnTheWire(alreadyHasAudio: true);

      clock = clock.add(undoWindow);
      await engine.processQueue();

      expect(server.recordings.map((r) => r['id']), ['srv-1']);
      server.client.close();
    });
  });

  group('a recording deleted while its create is on the wire, answer lost', () {
    const undoWindow = Duration(minutes: 1);

    Future<(_KeepingServer, LocalRecording)> deletedAndAnswerLost({
      bool serverGetsIt = true,
    }) async {
      await recordingRepo.insertRecording(
        recording('rec-1', 'Ruth at the well'),
      );
      final answer = Completer<void>();
      final server = _KeepingServer(
        answerFirstCreate: answer.future,
        loseAnswerOfCreate: 1,
        neverGetsFirstCreate: !serverGetsIt,
      );
      final engine = engineOver(server);
      final draining = engine.processQueue();
      await server.firstCreateArrived.future;
      final held = (await recordingRepo.getRecordingById('rec-1'))!;
      engine.stopUpload('rec-1');
      await recordingRepo.deleteRecording('rec-1');
      answer.complete();
      await draining;
      return (server, held);
    }

    test('leaves nothing on the server once «Desfazer» can no longer be '
        'tapped', () async {
      final (server, _) = await deletedAndAnswerLost();
      expect(server.recordings, hasLength(1));

      clock = clock.add(undoWindow);
      await engineOver(server).processQueue();

      expect(server.recordings, isEmpty);
      server.client.close();
    });

    test(
      'is not removed from the server while «Desfazer» can be tapped',
      () async {
        final (server, _) = await deletedAndAnswerLost();

        clock = clock.add(const Duration(seconds: 5));
        await engineOver(server).processQueue();

        expect(server.recordings, hasLength(1));
        server.client.close();
      },
    );

    test('and brought back is sent once, with its audio', () async {
      final (server, held) = await deletedAndAnswerLost();
      await recordingRepo.insertRecording(
        held.copyWith(uploadStatus: 'local').toCompanion(false),
      );

      clock = clock.add(undoWindow);
      await engineOver(server).processQueue();
      await pastItsBackoff('rec-1');
      await engineOver(server).processQueue();

      expect(server.recordings.map((r) => (r['id'], r['gcs_url'])), [
        ('srv-1', 'https://example/srv-1'),
      ]);
      server.client.close();
    });

    test('is asked for again without its title', () async {
      final (server, _) = await deletedAndAnswerLost();

      clock = clock.add(undoWindow);
      await engineOver(server).processQueue();

      expect(server.createBodies, hasLength(2));
      expect(server.createBodies.last, isNot(contains('title')));
      expect(server.createBodies.last['client_key'], 'rec-1');
      server.client.close();
    });

    test('is not asked for again while someone else is signed in', () async {
      final (server, _) = await deletedAndAnswerLost();

      clock = clock.add(undoWindow);
      await engineOver(server, signedIn: 'user-b').processQueue();

      expect(server.createBodies, hasLength(1));
      server.client.close();
    });

    test('is still removed when deleted again before it was sent', () async {
      final (server, held) = await deletedAndAnswerLost();
      await recordingRepo.insertRecording(
        held.copyWith(uploadStatus: 'local').toCompanion(false),
      );
      when(() => connectivity.isOnWifi).thenAnswer((_) async => false);
      clock = clock.add(undoWindow);
      await engineOver(server).processQueue(wifiOnly: true);
      await recordingRepo.deleteRecording('rec-1');

      await engineOver(server).processQueue();

      expect(server.recordings, isEmpty);
      server.client.close();
    });

    test('failing to save it does not stop the queue', () async {
      final heal = FailingPreferences.install(unreadable: true);
      final (server, _) = await deletedAndAnswerLost();
      heal();
      await recordingRepo.insertRecording(recording('rec-2', 'Naomi returns'));

      await engineOver(server).processQueue();

      final row = await recordingRepo.getRecordingById('rec-2');
      expect(row!.uploadStatus, 'uploaded');
      server.client.close();
    });

    test(
      'leaves nothing on the server when it never got the creation',
      () async {
        final (server, _) = await deletedAndAnswerLost(serverGetsIt: false);
        expect(server.recordings, isEmpty);

        clock = clock.add(undoWindow);
        await engineOver(server).processQueue();

        expect(server.recordings, isEmpty);
        server.client.close();
      },
    );
  });
}
