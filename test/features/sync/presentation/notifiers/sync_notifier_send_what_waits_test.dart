import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart' show PlatformException;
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
import 'package:oral_collector/features/recording/domain/entities/pending_metadata_field.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_state.dart';
import 'package:oral_collector/features/storyteller/data/repositories/local_storyteller_repository.dart';
import 'package:oral_collector/features/storyteller/domain/entities/storyteller.dart';
import 'package:oral_collector/features/sync/data/providers.dart';
import 'package:oral_collector/features/sync/data/repositories/sync_engine.dart';
import 'package:oral_collector/features/sync/data/services/background_sync_service.dart';
import 'package:oral_collector/features/sync/data/services/upload_downloader.dart';
import 'package:oral_collector/features/sync/data/services/upload_foreground_service.dart';
import 'package:oral_collector/features/sync/domain/repositories/connectivity_service.dart';
import 'package:oral_collector/features/sync/domain/repositories/sync_engine.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';

import '../../../../support/failing_preferences.dart';
import '../../../../support/sync_engine_api.dart';

class _Network implements ConnectivityService {
  final changes = StreamController<bool>.broadcast();
  bool online = true;
  bool wifi = true;
  bool broken = false;
  int asked = 0;
  Future<void>? firstAnswer;

  @override
  Stream<bool> get onConnectivityChanged => changes.stream;
  @override
  Future<bool> get isOnline async {
    asked++;
    if (firstAnswer case final answer?) await answer;
    if (broken) throw PlatformException(code: 'no answer');
    return online;
  }

  @override
  Future<bool> get isOnWifi async {
    asked++;
    return online && wifi;
  }
}

class _SlowPreferences extends InMemorySharedPreferencesStore {
  _SlowPreferences(super.data, this._read) : super.withData();
  final Future<void> _read;

  @override
  Future<Map<String, Object>> getAllWithParameters(
    GetAllParameters parameters,
  ) async {
    await _read;
    return super.getAllWithParameters(parameters);
  }
}

class _Recordings extends LocalRecordingRepository {
  _Recordings(super.db);
  bool broken = false;

  @override
  Future<List<LocalRecording>> getPendingUploadsOf(String? userId) async =>
      broken
      ? throw StateError('database not open')
      : super.getPendingUploadsOf(userId);
}

class _Storage extends Mock implements FlutterSecureStorage {}

class _Engine extends Mock implements SyncEngine {}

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

class _Session extends RecordingSessionNotifier {
  _Session(this._state);
  final RecordingState _state;
  @override
  RecordingState build() => _state;
}

class _Notification extends Mock implements UploadForegroundService {
  int shown = 0;

  @override
  Future<void> start({
    required Future<String> Function() titleResolver,
    required String body,
  }) async => shown++;

  @override
  Future<void> stop() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late _Recordings recordings;
  late LocalStorytellerRepository storytellers;
  late Directory dir;
  late _Network network;
  late _Notification notification;
  late List<String> requests;
  late List<String?> createdFor;
  Completer<void>? serverHolds;
  int storytellerAnswer = 201;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    recordings = _Recordings(db);
    storytellers = LocalStorytellerRepository(db);
    dir = Directory.systemTemp.createTempSync('send_what_waits');
    network = _Network();
    notification = _Notification();
    requests = [];
    createdFor = [];
    serverHolds = null;
    storytellerAnswer = 201;
  });

  tearDown(() async {
    await network.changes.close();
    await db.close();
    dir.deleteSync(recursive: true);
  });

  Future<http.Response> server(http.Request request) async {
    requests.add('${request.method} ${request.url.path}');
    final path = request.url.path;
    if (path == '/api/oc/recordings') {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      createdFor.add(body['storyteller_id'] as String?);
      await serverHolds?.future;
      return http.Response(jsonEncode({'id': 'srv-${body['title']}'}), 201);
    }
    if (path.endsWith('/storytellers')) {
      return http.Response(jsonEncode({'id': 'srv-teller'}), storytellerAnswer);
    }
    return http.Response(
      jsonEncode({'upload_url': 'https://s.test', 'content_type': 'audio/mp4'}),
      200,
    );
  }

  ProviderContainer open({
    RecordingState session = const RecordingState(),
    SyncEngine? engine,
  }) {
    final storage = _Storage();
    when(
      () => storage.read(key: any(named: 'key')),
    ).thenAnswer((_) async => 'token');
    final client = AuthenticatedClient(
      storage: storage,
      client: MockClient(server),
    );
    final app = ProviderContainer(
      overrides: [
        authNotifierProvider.overrideWith(_SignedIn.new),
        connectivityServiceProvider.overrideWithValue(network),
        localRecordingRepositoryProvider.overrideWithValue(recordings),
        uploadForegroundServiceProvider.overrideWithValue(notification),
        recordingSessionNotifierProvider.overrideWith(() => _Session(session)),
        syncEngineProvider.overrideWithValue(
          engine ??
              SyncEngineImpl(
                recordingRepo: recordings,
                storytellerRepo: storytellers,
                connectivity: network,
                client: client,
                recordingApi: apiRepoFor(client),
                signedInUserId: () => 'user-a',
                uploadDownloader: _Accepts(),
              ),
        ),
      ],
    );
    addTearDown(app.dispose);
    return app;
  }

  File audioOf(String id) => File('${dir.path}/$id.m4a');

  Future<void> keep(
    String id, {
    String? storytellerId,
    String status = 'local',
  }) => db
      .into(db.localRecordings)
      .insert(
        LocalRecordingsCompanion.insert(
          id: id,
          projectId: 'p1',
          genreId: 'g1',
          userId: const Value('user-a'),
          title: Value(id),
          description: const Value('A description long enough to be accepted'),
          storytellerId: Value(storytellerId),
          uploadStatus: Value(status),
          localFilePath: (audioOf(id)..writeAsBytesSync([1])).path,
          recordedAt: DateTime(2026, 12, 1),
        ),
      );

  Future<void> keepStoryteller() => storytellers.insertLocal(
    Storyteller(
      id: 'stl_1',
      projectId: 'p1',
      name: 'Ana',
      sex: StorytellerSex.female,
      externalAcceptanceConfirmed: true,
      createdByUserId: 'user-a',
      createdAt: DateTime(2026, 12, 1),
    ),
  );

  SyncNotifier sync(ProviderContainer app) =>
      app.read(syncNotifierProvider.notifier);
  SyncState stateOf(ProviderContainer app) => app.read(syncNotifierProvider);
  Future<String> statusOf(String id) async =>
      (await recordings.getRecordingById(id))!.uploadStatus;
  int sent(String path) => requests.where((r) => r.endsWith(path)).length;

  test('a recording waiting when the app opens is sent by the first pass, '
      'though the phone has not yet said it is online', () async {
    await keep('r1');
    final answer = Completer<void>();
    network.firstAnswer = answer.future;
    final app = open();
    final pass = sync(app).sendWhatWaits();
    await pumpEventQueue();

    answer.complete();
    await pass;

    expect(await statusOf('r1'), 'uploaded');
    expect(notification.shown, 1);
  });

  test('with nothing waiting there is no request, no notification and no pass '
      'reported', () async {
    final app = open();
    await sync(app).sendWhatWaits();
    final askedAtOpening = network.asked;

    await sync(app).sendWhatWaits();

    expect(requests, isEmpty);
    expect(notification.shown, 0);
    expect(stateOf(app).lastSyncAt, isNull);
    expect(network.asked, askedAtOpening);
  });

  test('without internet nothing is tried, and no try is spent', () async {
    await keep('r1');
    network.online = false;
    final app = open();

    await sync(app).sendWhatWaits();

    expect(requests, isEmpty);
    expect(notification.shown, 0);
    expect((await recordings.getRecordingById('r1'))!.retryCount, 0);
  });

  test('on mobile data with Wi-Fi only the audio waits, and goes when the '
      'Wi-Fi arrives', () async {
    await keep('r1');
    network.wifi = false;
    final app = open();

    await sync(app).sendWhatWaits();
    expect(requests, isEmpty);
    expect(notification.shown, 0);
    expect(stateOf(app).blockReason, SyncBlockReason.wifiOnly);

    network.wifi = true;
    network.changes.add(true);
    await _until(() async => stateOf(app).lastSyncAt != null);
    expect(await statusOf('r1'), 'uploaded');
  });

  test(
    'the first pass already follows the choices saved on the phone',
    () async {
      final read = Completer<void>();
      SharedPreferencesStorePlatform.instance = _SlowPreferences({
        'flutter.sync_auto_upload_wifi_only': false,
        'flutter.sync_auto_remove_after_upload': false,
      }, read.future);
      SharedPreferences.resetStatic();
      await keep('r1');
      network.wifi = false;
      final app = open();
      final pass = sync(app).sendWhatWaits();
      await pumpEventQueue();

      read.complete();
      await pass;

      expect(await statusOf('r1'), 'uploaded');
      expect(audioOf('r1').existsSync(), isTrue);
    },
  );

  test('the minute, the app coming back, the internet coming back and a tap on '
      'the recording together send it once', () async {
    await keep('r1');
    network.online = false;
    final app = open();
    await sync(app).sendWhatWaits();
    serverHolds = Completer<void>();

    network.online = true;
    network.changes.add(true);
    final asks = [
      sync(app).sendWhatWaits(),
      sync(app).sendWhatWaits(),
      sync(app).syncOne('r1'),
      sync(app).processQueue(),
    ];
    await _until(() async => createdFor.isNotEmpty);
    await sync(app).sendWhatWaits();
    unawaited(sync(app).syncOne('r1'));
    await pumpEventQueue();
    serverHolds!.complete();
    await Future.wait(asks);
    await _until(() async => await statusOf('r1') == 'uploaded');
    await pumpEventQueue();

    expect(sent('/api/oc/recordings'), 1);
    expect(sent('/confirm-upload'), 1);
  });

  test(
    'minutes that pass during a long send start no empty pass after it',
    () async {
      await keep('r1');
      serverHolds = Completer<void>();
      final app = open();
      final first = sync(app).sendWhatWaits();
      await _until(() async => createdFor.isNotEmpty);

      await sync(app).sendWhatWaits();
      await sync(app).sendWhatWaits();
      serverHolds!.complete();
      await first;

      expect(notification.shown, 1);
    },
  );

  test('a part the check at launch returned to the queue while a pass was '
      'running is sent right after it', () async {
    await keep('r1');
    await keep('stuck', status: 'uploading');
    serverHolds = Completer<void>();
    final app = open();
    app.read(syncNotifierProvider);
    await pumpEventQueue();
    final running = sync(app).processQueue();
    await _until(() async => createdFor.isNotEmpty);

    await recordings.updateRecording(
      'stuck',
      const LocalRecordingsCompanion(uploadStatus: Value('local')),
    );
    await sync(app).sendWhatWaits();
    serverHolds!.complete();
    await running;

    expect(await statusOf('stuck'), 'uploaded');
    expect(sent('/api/oc/recordings'), 2);
  });

  test('nothing is sent while a recording is being made', () async {
    await keep('r1');
    final app = open(session: const RecordingState(isRecording: true));

    await sync(app).sendWhatWaits();

    expect(requests, isEmpty);
    expect(await statusOf('r1'), 'local');
  });

  group('a first reading that failed costs only that reading:', () {
    test('the network', () async {
      await keep('r1');
      network.broken = true;
      final app = open();
      await sync(app).sendWhatWaits();
      expect(requests, isEmpty);

      network.broken = false;
      await sync(app).sendWhatWaits();

      expect(await statusOf('r1'), 'uploaded');
    });

    test('the count of what waits', () async {
      await keep('r1');
      recordings.broken = true;
      final app = open();
      await sync(app).sendWhatWaits();
      expect(requests, isEmpty);

      recordings.broken = false;
      await sync(app).sendWhatWaits();

      expect(await statusOf('r1'), 'uploaded');
    });

    test('the saved choices, which the next ask still follows', () async {
      SharedPreferences.setMockInitialValues({
        'sync_auto_upload_wifi_only': false,
        'sync_auto_remove_after_upload': false,
      });
      final heal = FailingPreferences.install(unreadable: true);
      await keep('r1');
      network.wifi = false;
      final app = open();
      await sync(app).sendWhatWaits();
      expect(requests, isEmpty);

      heal();
      await sync(app).sendWhatWaits();

      expect(await statusOf('r1'), 'uploaded');
      expect(audioOf('r1').existsSync(), isTrue);
    });
  });

  group('the look for what waits', () {
    late _Engine engine;
    late List<Completer<bool>> looks;

    setUp(() {
      engine = _Engine();
      looks = [];
      when(engine.hasSomethingToSend).thenAnswer((_) {
        looks.add(Completer());
        return looks.last.future;
      });
      when(() => _pass(engine)).thenAnswer((_) async {});
      when(
        () => engine.uploadSingle(
          any(),
          deleteAfterUpload: any(named: 'deleteAfterUpload'),
          onProgress: any(named: 'onProgress'),
          onNameAnswered: any(named: 'onNameAnswered'),
        ),
      ).thenAnswer((_) async {});
    });

    Future<ProviderContainer> opened({
      RecordingState session = const RecordingState(),
    }) async {
      final app = open(session: session, engine: engine);
      app.read(syncNotifierProvider);
      await _until(() async => stateOf(app).isOnline);
      return app;
    }

    test('is not made while a recording is being made', () async {
      final app = await opened(session: const RecordingState(isPaused: true));

      unawaited(sync(app).sendWhatWaits());
      await pumpEventQueue();

      expect(looks, isEmpty);
    });

    test('is not made while a pass runs, and is made once after it', () async {
      final passEnds = Completer<void>();
      when(() => _pass(engine)).thenAnswer((_) => passEnds.future);
      final app = await opened();
      final running = sync(app).processQueue();
      await _until(() async => notification.shown == 1);

      unawaited(sync(app).sendWhatWaits());
      unawaited(sync(app).sendWhatWaits());
      await pumpEventQueue();
      expect(looks, isEmpty);

      passEnds.complete();
      await _until(() async => looks.isNotEmpty);
      looks.single.complete(false);
      await running;
      expect(looks, hasLength(1));
      expect(notification.shown, 1);
    });

    for (final (name, pass, shown) in [
      ('a pass', (SyncNotifier sync) => sync.processQueue(), 1),
      ('one recording sent', (SyncNotifier sync) => sync.syncOne('r1'), 0),
    ]) {
      test('is made again when $name began and ended during it', () async {
        await keep('r1');
        final app = await opened();
        final ask = sync(app).sendWhatWaits();
        await _until(() async => looks.isNotEmpty);
        await pass(sync(app));

        looks.single.complete(true);
        await _until(
          () async => looks.length == 2 || notification.shown > shown,
        );
        expect(notification.shown, shown);

        looks.last.complete(false);
        await ask;
        expect(notification.shown, shown);
      });
    }
  });

  test('a storyteller waiting alone is sent, with no recording made', () async {
    await keepStoryteller();
    final app = open();

    await sync(app).sendWhatWaits();

    expect((await storytellers.getRowById('stl_1'))!.serverId, 'srv-teller');
  });

  test('a recording that waits for a storyteller just refused starts no pass '
      'and keeps its storyteller', () async {
    await keepStoryteller();
    await keep('r1', storytellerId: 'stl_1');
    storytellerAnswer = 503;
    final app = open();
    await sync(app).sendWhatWaits();
    expect(notification.shown, 1);

    await sync(app).sendWhatWaits();

    expect(notification.shown, 1);
    expect(sent('/storytellers'), 1);
    expect((await recordings.getRecordingById('r1'))!.storytellerId, 'stl_1');
    expect(await statusOf('r1'), 'local');
  });

  group('an edit to a recording the project has', () {
    Future<void> edited(PendingMetadataField field) async {
      await keep('r1', storytellerId: 'stl_1', status: 'uploaded');
      await recordings.updateRecording(
        'r1',
        const LocalRecordingsCompanion(serverId: Value('srv-r1')),
      );
      await recordings.markMetadataPending('r1', {field}, editedBy: 'user-a');
    }

    test('is sent by the pass', () async {
      await edited(PendingMetadataField.title);
      final app = open();

      await sync(app).sendWhatWaits();

      expect(requests, ['PATCH /api/oc/recordings/srv-r1']);
    });

    test('that only names a storyteller just refused starts no pass', () async {
      await keepStoryteller();
      await edited(PendingMetadataField.storyteller);
      storytellerAnswer = 503;
      final app = open();
      await sync(app).sendWhatWaits();

      await sync(app).sendWhatWaits();

      expect(notification.shown, 1);
      expect(requests, ['POST /api/oc/projects/p1/storytellers']);
    });
  });

  test('a recording stopped for its missing file is sent once the file is '
      'back', () async {
    await keep('r1', status: 'failed_missing_file');
    final app = open();

    await sync(app).sendWhatWaits();

    expect(await statusOf('r1'), 'uploaded');
  });

  testWidgets('left open on Home, a minute later what waits is sent, and only '
      'then', (tester) async {
    final engine = _Engine();
    var waiting = false;
    when(engine.hasSomethingToSend).thenAnswer((_) async => waiting);
    when(() => _pass(engine)).thenAnswer((_) async => waiting = false);
    final app = ProviderContainer(
      overrides: [
        authNotifierProvider.overrideWith(_SignedIn.new),
        connectivityServiceProvider.overrideWithValue(network),
        localRecordingRepositoryProvider.overrideWithValue(_NoRecordings()),
        uploadForegroundServiceProvider.overrideWithValue(notification),
        recordingSessionNotifierProvider.overrideWith(
          () => _Session(const RecordingState()),
        ),
        syncEngineProvider.overrideWithValue(engine),
      ],
    );
    final minute = BackgroundSyncService()
      ..askNowAndEveryMinuteWhileShown(
        () =>
            unawaited(app.read(syncNotifierProvider.notifier).sendWhatWaits()),
      );
    addTearDown(minute.dispose);
    await tester.pump(const Duration(minutes: 3));
    expect(notification.shown, 0);

    waiting = true;
    await tester.pump(const Duration(seconds: 59));
    expect(notification.shown, 0);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(notification.shown, 1);

    await tester.pump(const Duration(minutes: 5));
    expect(notification.shown, 1);
    minute.dispose();
    app.dispose();
  });
}

Future<void> _pass(SyncEngine engine) => engine.processQueue(
  deleteAfterUpload: any(named: 'deleteAfterUpload'),
  wifiOnly: any(named: 'wifiOnly'),
  maxConcurrency: any(named: 'maxConcurrency'),
  onProgress: any(named: 'onProgress'),
);

class _NoRecordings extends Mock implements LocalRecordingRepository {
  @override
  Stream<void> watchChanges() => const Stream.empty();
  @override
  Future<List<LocalRecording>> getPendingUploadsOf(String? userId) async => [];
  @override
  Future<List<LocalRecording>> getPendingMetadataSyncsOf(
    String? userId,
  ) async => [];
  @override
  Future<int> countStoppedOf(String userId) async => 0;
}

Future<void> _until(Future<bool> Function() done) async {
  for (var turn = 0; turn < 200; turn++) {
    if (await done()) return;
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
  fail('never happened');
}
