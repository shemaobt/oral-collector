import 'dart:async';
import 'dart:convert';
import 'dart:io';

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

import '../../../../support/sync_engine_api.dart';

class _Connectivity extends Mock implements ConnectivityService {}

class _Storage extends Mock implements FlutterSecureStorage {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory dir;
  late AppDatabase db;
  late LocalRecordingRepository recordings;
  late AuthenticatedClient client;
  late SyncEngineImpl engine;
  late List<String> removalsAsked;
  late List<String> settledByServer;
  late Set<String> refusedParts;
  late Map<String, int> answers;
  late bool online;
  late bool reachable;
  late DateTime now;
  void Function()? whileAsked;
  String? timesOut;
  late bool wifi;
  late String signedIn;

  http.Response answerToPart(http.Request request) {
    final path = request.url.pathSegments;
    if (path.last == 'confirm-upload') {
      settledByServer.add('received ${path[path.length - 2]}');
    }
    final part = path.last == 'recordings'
        ? (jsonDecode(request.body) as Map)['client_key']
        : null;
    if (refusedParts.contains(part)) return http.Response('{}', 422);
    return http.Response(
      jsonEncode({
        'id': 'srv-$part',
        'gcs_url': 'gs://audio',
        'upload_url': 'https://storage.googleapis.com/part',
        'content_type': 'audio/mp4',
      }),
      part == null ? 200 : 201,
    );
  }

  SplitSegmentSpec segment(String id) {
    final file = File('${dir.path}/$id.m4a')..writeAsBytesSync([1, 2, 3]);
    return SplitSegmentSpec(
      id: id,
      title: id,
      localFilePath: file.path,
      durationSeconds: 5,
      fileSizeBytes: 3,
    );
  }

  void openApp() {
    db = AppDatabase.forTesting(NativeDatabase(File('${dir.path}/app.db')));
    recordings = LocalRecordingRepository(db);
    final connectivity = _Connectivity();
    when(() => connectivity.isOnline).thenAnswer((_) async => online);
    when(() => connectivity.isOnWifi).thenAnswer((_) async => wifi);
    final storage = _Storage();
    when(
      () => storage.read(key: any(named: 'key')),
    ).thenAnswer((_) async => 'token');
    client = AuthenticatedClient(
      storage: storage,
      client: MockClient((request) async {
        if (!reachable) throw const SocketException('no internet');
        if (request.method != 'DELETE') return answerToPart(request);
        final id = request.url.pathSegments.last;
        settledByServer.add('removed $id');
        removalsAsked.add(id);
        whileAsked?.call();
        if (id == timesOut) throw TimeoutException('no answer');
        return http.Response('', answers[id] ?? 204);
      }),
    );
    engine = SyncEngineImpl(
      recordingRepo: recordings,
      storytellerRepo: LocalStorytellerRepository(db),
      connectivity: connectivity,
      client: client,
      recordingApi: apiRepoFor(client),
      signedInUserId: () => signedIn,
      now: () => now,
    );
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    dir = Directory.systemTemp.createTempSync('owed_removal');
    removalsAsked = [];
    settledByServer = [];
    refusedParts = {};
    answers = {};
    online = true;
    reachable = true;
    now = DateTime(2026, 12, 30);
    whileAsked = null;
    timesOut = null;
    wifi = true;
    signedIn = 'ana';
    openApp();
  });

  tearDown(() async {
    await db.close();
    dir.deleteSync(recursive: true);
  });

  /// Divided from an editor opened before the recording had been sent.
  Future<void> divide(
    String id, {
    List<String> parts = const [],
    bool sent = true,
  }) async {
    final isNew = await recordings.getRecordingById(id) == null;
    if (isNew) {
      await recordings.insertRecording(
        LocalRecordingsCompanion.insert(
          id: id,
          projectId: 'p1',
          genreId: 'g1',
          localFilePath: '/audio/$id.m4a',
          recordedAt: DateTime(2026, 12, 1),
          description: const Value('Ruth 1:4, told aloud in Hawaiian.'),
        ),
      );
    }
    final opened = (await recordings.getRecordingById(id))!;
    if (isNew && sent) {
      await recordings.markAsUploaded(id, 'srv-$id', null, DateTime(2026));
    }
    late Future<void> pass;
    await RecordingSplitPersister(
      localRepo: recordings,
      stopUpload: engine.stopUpload,
      triggerUpload: () => pass = engine.processQueue(),
    ).persist(
      parent: localRecordingToEntity(opened),
      segments: [for (final part in parts) segment(part)],
      maker: signedIn,
    );
    await pass;
  }

  Future<List<String>> askedInAPass({bool wifiOnly = false}) async {
    removalsAsked.clear();
    await engine.processQueue(wifiOnly: wifiOnly);
    return [...removalsAsked];
  }

  Future<void> divideOffline(
    String id, {
    List<String> parts = const [],
    bool sent = true,
  }) async {
    online = false;
    await divide(id, parts: parts, sent: sent);
    online = true;
  }

  test('a split with internet removes the original in the same pass, once '
      'every part is on the server', () async {
    await divide('r1', parts: ['a', 'b']);

    expect(settledByServer, [
      'received srv-a',
      'received srv-b',
      'removed srv-r1',
    ]);
    expect(await askedInAPass(), isEmpty);
  });

  test('a part that stopped holds the removal, which starts no pass, until the '
      'person deletes the part', () async {
    refusedParts = {'b'};
    await divide('r1', parts: ['a', 'b']);

    expect(removalsAsked, isEmpty);
    expect(await engine.hasSomethingToSend(), isFalse);
    expect(await askedInAPass(), isEmpty);

    await recordings.deleteRecording('b');
    expect(await engine.hasSomethingToSend(), isTrue);
    expect(await askedInAPass(), ['srv-r1']);
  });

  const registered = LocalRecordingsCompanion(serverId: Value('srv-a'));
  for (final (state, sent, a, before, after) in [
    (
      'never sent',
      true,
      const LocalRecordingsCompanion(),
      <String>[],
      ['srv-r1'],
    ),
    ('registered without its audio', true, registered, ['srv-a'], ['srv-r1']),
    (
      'sent, with new audio waiting',
      true,
      registered.copyWith(gcsUrl: const Value('gs://audio/srv-a')),
      ['srv-r1'],
      ['srv-a'],
    ),
    (
      'its original never sent and its confirmation lost',
      false,
      registered,
      <String>[],
      ['srv-a'],
    ),
  ]) {
    test('a part divided again, $state: no audio leaves the server before '
        'the pieces cut from it arrive', () async {
      await divideOffline('r1', parts: ['a', 'b'], sent: sent);
      await recordings.updateRecording('a', a);
      refusedParts = {'a2'};

      await divide('a', parts: ['a1', 'a2']);
      expect(removalsAsked, before);

      await recordings.deleteRecording('a2');
      expect(await askedInAPass(), after);
    });
  }

  test('a split with no internet is asked again by the next pass, and nothing '
      'is owed once the server accepts', () async {
    reachable = false;
    await divide('r1');
    reachable = true;

    expect(await askedInAPass(), ['srv-r1']);
    expect(await engine.hasSomethingToSend(), isFalse);
    expect(await askedInAPass(), isEmpty);
  });

  test('the removal is still owed after the app is closed, and starts a pass '
      'by itself when it opens', () async {
    reachable = false;
    await divide('r1');
    reachable = true;
    await db.close();
    openApp();

    expect(await engine.hasSomethingToSend(), isTrue);
    expect(await askedInAPass(), ['srv-r1']);
  });

  for (final (status, meaning) in [(404, 'gone'), (403, 'refused')]) {
    test('an original the server calls $meaning is not asked again', () async {
      await divideOffline('r1');
      answers['srv-r1'] = status;

      expect(await askedInAPass(), ['srv-r1']);
      expect(await askedInAPass(), isEmpty);
    });
  }

  for (final status in [401, 408, 409, 429, 500]) {
    test('an answer of $status keeps the removal owed', () async {
      answers['srv-r1'] = status;
      await divide('r1');

      expect(await askedInAPass(), ['srv-r1']);
      expect(await engine.hasSomethingToSend(), status == 401);
      answers.clear();
      expect(await askedInAPass(), ['srv-r1']);
      expect(await askedInAPass(), isEmpty);
    });
  }

  for (final (failure, fail) in [
    ('a conflict', () => answers['srv-r1'] = 409),
    ('a timeout', () => timesOut = 'srv-r1'),
  ]) {
    test('$failure on one removal does not hold the next one', () async {
      await divideOffline('r1');
      await divideOffline('r2');
      fail();

      expect(await askedInAPass(), ['srv-r1', 'srv-r2']);
      expect(await askedInAPass(), ['srv-r1']);
    });
  }

  for (final (failure, fail) in [
    ('the server fails', () => answers['srv-r1'] = 500),
    ('the server never answers', () => timesOut = 'srv-r1'),
    ('the network has no internet', () => reachable = false),
  ]) {
    test('when $failure, what is owed starts a pass by itself again only after '
        'fifteen minutes', () async {
      await divideOffline('r1');
      await divideOffline('r2');
      fail();
      await engine.processQueue();

      now = now.add(const Duration(minutes: 14));
      expect(await engine.hasSomethingToSend(), isFalse);
      now = now.add(const Duration(minutes: 1));
      expect(await engine.hasSomethingToSend(), isTrue);
    });
  }

  for (final status in [403, 500]) {
    test('a person who signs in while the server answers $status never runs '
        'the removals, and who divided still does on returning', () async {
      await divideOffline('r1');
      await divideOffline('r2');
      answers['srv-r1'] = status;
      whileAsked = () => signedIn = 'bia';
      expect(await askedInAPass(), ['srv-r1']);

      whileAsked = null;
      expect(await engine.hasSomethingToSend(), isFalse);
      expect(await askedInAPass(), isEmpty);
      signedIn = 'ana';
      expect(await askedInAPass(), ['srv-r1', 'srv-r2']);
    });
  }

  test('mobile data holds the audio back, not the removal', () async {
    wifi = false;
    await divideOffline('r1');
    expect(await askedInAPass(wifiOnly: true), ['srv-r1']);

    await divideOffline('r2');
    removalsAsked.clear();
    await engine.processPendingMetadata();
    expect(removalsAsked, ['srv-r2']);
  });
}
