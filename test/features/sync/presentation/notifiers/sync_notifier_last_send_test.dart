import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/auth/auth_state.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/network/authenticated_client.dart';
import 'package:oral_collector/features/auth/domain/entities/user.dart';
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/data/repositories/local_recording_repository.dart';
import 'package:oral_collector/features/storyteller/data/repositories/local_storyteller_repository.dart';
import 'package:oral_collector/features/sync/data/providers.dart';
import 'package:oral_collector/features/sync/data/repositories/sync_engine.dart';
import 'package:oral_collector/features/sync/data/services/upload_downloader.dart';
import 'package:oral_collector/features/sync/domain/repositories/connectivity_service.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../support/sync_engine_api.dart';

class _MockConnectivity extends Mock implements ConnectivityService {}

class _MockStorage extends Mock implements FlutterSecureStorage {}

class _Accepts extends Mock implements UploadDownloader {
  @override
  Future<UploadResult> putChunk({
    required String taskId,
    required String url,
    required String filePath,
    required int offset,
    required int end,
    required Map<String, String> headers,
  }) async => const UploadResult(statusCode: 200);
}

class _SignedIn extends AuthNotifier {
  @override
  AuthState build() => const AuthState(
    currentUser: User(id: 'user-a', email: 'a@x.org', isPlatformAdmin: false),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final sentAt = DateTime(2026, 12, 3, 9);
  late AppDatabase db;
  late Directory dir;
  late ProviderContainer app;
  late bool serverAnswers;
  late bool serverConfirms;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    serverAnswers = true;
    serverConfirms = true;
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dir = Directory.systemTemp.createTempSync('last_send');
    final connectivity = _MockConnectivity();
    when(() => connectivity.isOnline).thenAnswer((_) async => true);
    when(() => connectivity.isOnWifi).thenAnswer((_) async => true);
    when(
      () => connectivity.onConnectivityChanged,
    ).thenAnswer((_) => const Stream.empty());
    final storage = _MockStorage();
    when(
      () => storage.read(key: any(named: 'key')),
    ).thenAnswer((_) async => 'token');
    final client = AuthenticatedClient(
      storage: storage,
      client: MockClient((request) async {
        final confirming = request.url.path.endsWith('/confirm-upload');
        if (!serverAnswers || (confirming && !serverConfirms)) {
          throw http.ClientException('connection reset');
        }
        return http.Response(
          jsonEncode({'upload_url': 'https://s.test', 'content_type': 'a'}),
          200,
        );
      }),
    );
    final repo = LocalRecordingRepository(db);
    app = ProviderContainer(
      overrides: [
        authNotifierProvider.overrideWith(_SignedIn.new),
        connectivityServiceProvider.overrideWithValue(connectivity),
        localRecordingRepositoryProvider.overrideWithValue(repo),
        syncEngineProvider.overrideWithValue(
          SyncEngineImpl(
            recordingRepo: repo,
            storytellerRepo: LocalStorytellerRepository(db),
            connectivity: connectivity,
            client: client,
            recordingApi: apiRepoFor(client),
            signedInUserId: () => 'user-a',
            uploadDownloader: _Accepts(),
            now: () => sentAt,
          ),
        ),
      ],
    );
    app.read(syncNotifierProvider);
    await pumpEventQueue();
  });

  tearDown(() async {
    app.dispose();
    await db.close();
    dir.deleteSync(recursive: true);
  });

  Future<void> keep(String id) => db
      .into(db.localRecordings)
      .insert(
        LocalRecordingsCompanion.insert(
          id: id,
          projectId: 'p1',
          genreId: 'g1',
          userId: const Value('user-a'),
          serverId: Value('srv-$id'),
          title: Value(id),
          localFilePath: (File(
            '${dir.path}/$id.m4a',
          )..writeAsBytesSync([1])).path,
          recordedAt: DateTime(2026, 12, 1),
        ),
      );

  SyncNotifier sync() => app.read(syncNotifierProvider.notifier);

  test('a run that sends a recording keeps that moment', () async {
    await keep('r1');

    await sync().processQueue();

    expect(app.read(syncNotifierProvider).lastSentAt, sentAt);
  });

  test('so does sending one recording on its own', () async {
    await keep('r1');

    await sync().syncOne('r1');

    expect(app.read(syncNotifierProvider).lastSentAt, sentAt);
  });

  test('a run with nothing waiting ends, and no send is known', () async {
    await sync().processQueue();

    expect(app.read(syncNotifierProvider).lastSyncAt, isNotNull);
    expect(app.read(syncNotifierProvider).lastSentAt, isNull);
  });

  test('a run where every attempt fails keeps the earlier send', () async {
    await keep('r1');
    await sync().processQueue();
    final earlierRun = app.read(syncNotifierProvider).lastSyncAt!;
    await keep('r2');
    serverAnswers = false;

    await sync().processQueue();

    final state = app.read(syncNotifierProvider);
    expect(state.lastSentAt, sentAt);
    expect(state.lastSyncAt!.isAfter(earlierRun), isTrue);
  });

  test('a run where every attempt fails leaves no send known', () async {
    await keep('r1');
    serverAnswers = false;

    await sync().processQueue();

    expect(app.read(syncNotifierProvider).lastSyncAt, isNotNull);
    expect(app.read(syncNotifierProvider).lastSentAt, isNull);
  });

  test('audio put but never confirmed is not a send', () async {
    await keep('r1');
    serverConfirms = false;

    await sync().processQueue();

    expect(app.read(syncNotifierProvider).lastSentAt, isNull);
  });
}
