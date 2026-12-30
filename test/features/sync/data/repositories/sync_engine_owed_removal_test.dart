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
  late Map<String, int> answers;
  late bool online;
  late bool wifi;
  late String signedIn;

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
        if (!online) throw const SocketException('no internet');
        if (request.method != 'DELETE') return http.Response('', 500);
        final id = request.url.pathSegments.last;
        removalsAsked.add(id);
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
    );
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    dir = Directory.systemTemp.createTempSync('owed_removal');
    removalsAsked = [];
    answers = {};
    online = true;
    wifi = true;
    signedIn = 'ana';
    openApp();
  });

  tearDown(() async {
    await db.close();
    dir.deleteSync(recursive: true);
  });

  Future<void> divide(String id) async {
    await recordings.insertRecording(
      LocalRecordingsCompanion.insert(
        id: id,
        projectId: 'p1',
        genreId: 'g1',
        localFilePath: '/audio/$id.m4a',
        recordedAt: DateTime(2026, 12, 1),
        serverId: Value('srv-$id'),
      ),
    );
    await RecordingSplitPersister(
      localRepo: recordings,
      apiRepo: apiRepoFor(client),
      triggerUpload: () async {},
      signedInUserId: () => signedIn,
    ).persist(
      parent: localRecordingToEntity((await recordings.getRecordingById(id))!),
      segments: const [],
      maker: signedIn,
    );
  }

  Future<List<String>> askedInAPass({bool wifiOnly = false}) async {
    removalsAsked.clear();
    await engine.processQueue(wifiOnly: wifiOnly);
    return [...removalsAsked];
  }

  Future<void> divideOffline(String id) async {
    online = false;
    await divide(id);
    online = true;
  }

  test('a split with no internet is asked again by the next pass, and nothing '
      'is owed once the server accepts', () async {
    await divideOffline('r1');

    expect(await engine.hasSomethingToSend(), isTrue);
    expect(await askedInAPass(), ['srv-r1']);
    expect(await engine.hasSomethingToSend(), isFalse);
    expect(await askedInAPass(), isEmpty);
  });

  test('the removal is still owed after the app is closed', () async {
    await divideOffline('r1');
    await db.close();
    openApp();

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

  for (final status in [401, 408, 429, 500, 503]) {
    test('an answer of $status keeps the removal owed', () async {
      answers['srv-r1'] = status;
      await divide('r1');

      expect(await askedInAPass(), ['srv-r1']);
      answers.clear();
      expect(await askedInAPass(), ['srv-r1']);
      expect(await askedInAPass(), isEmpty);
    });
  }

  test('a removal the server fails on does not hold the next one', () async {
    await divideOffline('r1');
    await divideOffline('r2');
    answers['srv-r1'] = 500;

    expect(await askedInAPass(), ['srv-r1', 'srv-r2']);
    expect(await askedInAPass(), ['srv-r1']);
  });

  test('another person never runs the removal, and it runs when who divided '
      'returns', () async {
    await divideOffline('r1');

    signedIn = 'bia';
    expect(await engine.hasSomethingToSend(), isFalse);
    expect(await askedInAPass(), isEmpty);

    signedIn = 'ana';
    expect(await askedInAPass(), ['srv-r1']);
  });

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
