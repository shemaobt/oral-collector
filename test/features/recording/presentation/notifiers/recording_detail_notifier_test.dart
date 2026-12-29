/// Unit tests for RecordingDetailNotifier (ENG-194): the load + mutation + IO
/// orchestration extracted from recording_detail_screen. Drives the notifier
/// through a ProviderContainer with a real in-memory Drift repo and the platform
/// IO seams faked, so the behaviour the screen used to do inline is pinned
/// without a device — including the Companion null semantics the typed repo
/// writes must preserve.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/database/database_provider.dart';
import 'package:oral_collector/core/errors/api_exception.dart';
import 'package:oral_collector/core/errors/app_exception.dart'
    show
        ConflictException,
        NetworkException,
        ServerException,
        UnauthorizedException,
        ValidationException;
import 'package:oral_collector/core/network/authenticated_client.dart';
import 'package:oral_collector/features/auth/data/providers/role_provider.dart';
import 'package:oral_collector/features/project/presentation/notifiers/member_notifier.dart';
import 'package:oral_collector/features/project/presentation/notifiers/member_state.dart';
import 'package:oral_collector/features/project/presentation/notifiers/stats_notifier.dart';
import 'package:oral_collector/features/project/presentation/notifiers/stats_state.dart';
import 'package:oral_collector/features/recording/data/local_recording_to_entity.dart';
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/data/repositories/local_recording_repository.dart';
import 'package:oral_collector/features/recording/data/server_to_recording_entity.dart';
import 'package:oral_collector/features/recording/data/services/audio_downloader.dart';
import 'package:oral_collector/features/recording/data/services/recording_file_importer.dart';
import 'package:oral_collector/features/recording/domain/entities/classification.dart';
import 'package:oral_collector/features/recording/domain/entities/local_recording_entity.dart';
import 'package:oral_collector/features/recording/domain/entities/pending_metadata_field.dart';
import 'package:oral_collector/features/recording/domain/entities/review_flag.dart';
import 'package:oral_collector/features/recording/domain/entities/review_pendency.dart';
import 'package:oral_collector/features/recording/domain/entities/server_recording.dart';
import 'package:oral_collector/features/recording/domain/entities/update_recording_request.dart';
import 'package:oral_collector/features/recording/domain/recording_row_state.dart';
import 'package:oral_collector/features/recording/domain/repositories/recording_api_repository.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_detail_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_detail_state.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_state.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recordings_list_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recordings_list_state.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/replace_audio_outcome.dart';
import 'package:oral_collector/features/storyteller/data/providers.dart'
    as storyteller_providers;
import 'package:oral_collector/features/storyteller/data/repositories/local_storyteller_repository.dart';
import 'package:oral_collector/features/storyteller/domain/entities/storyteller.dart';
import 'package:oral_collector/features/storyteller/domain/repositories/storyteller_repository.dart';
import 'package:oral_collector/features/sync/data/providers.dart';
import 'package:oral_collector/features/sync/data/repositories/sync_engine.dart';
import 'package:oral_collector/features/sync/data/services/upload_downloader.dart';
import 'package:oral_collector/features/sync/data/services/upload_foreground_service.dart';
import 'package:oral_collector/features/sync/domain/repositories/connectivity_service.dart';
import 'package:oral_collector/features/sync/domain/repositories/sync_engine.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../support/pump_until.dart';
import '../../../../support/signed_in.dart';
import '../../../../support/sync_engine_api.dart';

const recordingId = 'rec-1';

/// Keeps `load()`'s storyteller lookup off the network; the notifier already
/// treats an unavailable lookup as "show what the row says".
class _OfflineStorytellerApi implements StorytellerRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw const SocketException('no network in tests');
}

class _FakeApiRepo implements RecordingApiRepository {
  _FakeApiRepo({
    this.updateResult = true,
    this.updateError,
    this.laterError,
    this.getRecordingResult,
    this.getRecordingError,
    this.updateReviewFlags,
  });

  bool updateResult;
  List<ReviewFlag>? updateReviewFlags;
  Object? updateError;
  Object? laterError;
  ServerRecording? getRecordingResult;
  Object? getRecordingError;

  int updateCalls = 0;
  final cleaningSent = <String?>[];
  Completer<void>? holdNext;
  String? serverCleaning;
  int getRecordingCalls = 0;
  String? lastGetServerId;
  Completer<void>? holdGet;
  Map<String, Object?> lastUpdate = const {};
  Map<String, dynamic> lastBody = const {};
  final server = <String, Map<String, dynamic>>{};

  @override
  Future<UpdateRecordingOutcome> updateRecording(
    String serverId,
    UpdateRecordingRequest request,
  ) async {
    updateCalls++;
    cleaningSent.add(request.cleaningStatus);
    lastBody = request.toJson();
    lastUpdate = {
      'title': request.title,
      'description': request.description,
      'genreId': request.genreId,
      'subcategoryId': request.subcategoryId,
      'registerId': request.registerId,
      'secondaryGenreId': request.secondaryGenreId,
      'secondarySubcategoryId': request.secondarySubcategoryId,
      'secondaryRegisterId': request.secondaryRegisterId,
      'clearSecondary': request.clearSecondary,
      'storytellerId': request.storytellerId,
      'cleaningStatus': request.cleaningStatus,
      'durationSeconds': request.durationSeconds,
      'fileSizeBytes': request.fileSizeBytes,
    };
    final held = holdNext;
    holdNext = null;
    if (held != null) await held.future;
    if (updateError != null) throw updateError!;
    if (updateCalls > 1 && laterError != null) throw laterError!;
    serverCleaning = request.cleaningStatus ?? serverCleaning;
    server.putIfAbsent(serverId, () => {}).addAll(request.toJson());
    return (success: updateResult, reviewFlags: updateReviewFlags);
  }

  @override
  Future<ServerRecording> getRecording(String serverId) async {
    getRecordingCalls++;
    lastGetServerId = serverId;
    await holdGet?.future;
    if (getRecordingError != null) throw getRecordingError!;
    final result = getRecordingResult;
    if (result == null) throw StateError('getRecording not expected');
    return result;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not expected');
}

class _SyncSpy {
  int processQueueCalls = 0;
  int resetAndRetryCalls = 0;
  String? storytellerWhenRetried;
  String? descriptionWhenRetried;
  String? statusAfterRetry;
}

class _SyncNotifier extends SyncNotifier {
  _SyncNotifier(this._online, this._spy, [this._wifiOnly = true]);
  final bool _online;
  final bool _wifiOnly;
  final _SyncSpy _spy;

  @override
  SyncState build() =>
      SyncState(isOnline: _online, autoUploadWifiOnly: _wifiOnly);
  void goOnline() => state = state.copyWith(isOnline: true);
  void goOffline() => state = state.copyWith(isOnline: false);
  @override
  Future<void> processQueue() async => _spy.processQueueCalls++;
  @override
  Future<void> resetAndRetry(String id) async {
    _spy.resetAndRetryCalls++;
    // Mirrors the real notifier's first step so the row's queue state is
    // observable in the DB instead of only in the spy counter.
    final repo = ref.read(localRecordingRepositoryProvider);
    final row = await repo.getRecordingById(id);
    _spy.storytellerWhenRetried = row?.storytellerId;
    _spy.descriptionWhenRetried = row?.description;
    await repo.resetRetryCount(id);
    if (_spy.statusAfterRetry case final status?) {
      await repo.updateRecording(
        id,
        LocalRecordingsCompanion(uploadStatus: Value(status)),
      );
    }
  }
}

class _FakeMemberNotifier extends MemberNotifier {
  @override
  MemberState build() => const MemberState();
  @override
  Future<void> fetchMembers(String projectId) async {}
}

class _FakeRoleNotifier extends RoleNotifier {
  @override
  RoleState build() => const RoleState();
  @override
  Future<void> fetchRoleForProject(String projectId) async {}
}

class _FakeStatsNotifier extends StatsNotifier {
  @override
  StatsState build() => const StatsState();
  @override
  Future<void> fetchGenreStats(String projectId) async {}
}

class _ListSpy {
  String? patchedTitle;
}

class _FakeListNotifier extends RecordingsListNotifier {
  _FakeListNotifier(this._spy);
  final _ListSpy _spy;
  @override
  RecordingsListState build() => const RecordingsListState();
  @override
  void patchRecordingTitle(String recordingId, String title) {
    _spy.patchedTitle = title;
  }
}

class _CacheDownloaderSpy {
  _CacheDownloaderSpy({this.path = '/cache/dl.m4a', this.error});
  final String path;
  final Object? error;
  int calls = 0;
  String? lastUrl;

  Future<String> call({required String url, required String format}) async {
    calls++;
    lastUrl = url;
    if (error != null) throw error!;
    return path;
  }
}

class _HeldDownloader implements UploadDownloader {
  final puts = <String>[];
  final putAt = <DateTime>[];
  Completer<void>? hold;

  @override
  Future<UploadResult> putChunk({
    required String taskId,
    required String url,
    required String filePath,
    required int offset,
    required int end,
    required Map<String, String> headers,
  }) async {
    puts.add(filePath);
    putAt.add(DateTime.now());
    final held = hold;
    hold = null;
    if (held != null) await held.future;
    return const UploadResult(statusCode: 200);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

class _Token implements FlutterSecureStorage {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<String?>.value('t');
}

class _Wifi implements ConnectivityService {
  @override
  Future<bool> get isOnline async => true;
  @override
  Future<bool> get isOnWifi async => true;
  @override
  Stream<bool> get onConnectivityChanged => const Stream.empty();
}

class _MobileData extends _Wifi {
  @override
  Future<bool> get isOnWifi async => false;
}

class _NoForegroundService implements UploadForegroundService {
  @override
  Future<void> start({
    required Future<String> Function() titleResolver,
    required String body,
  }) async {}
  @override
  Future<void> stop() async {}
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not expected');
}

class _IdleSession extends RecordingSessionNotifier {
  @override
  RecordingState build() => const RecordingState();
}

class _BusyEngine implements SyncEngine {
  _BusyEngine(this.repo, this.answer);
  final LocalRecordingRepository repo;
  final String answer;
  final firstPass = Completer<void>();
  final passes = <List<String>>[];

  @override
  Future<void> processQueue({
    bool deleteAfterUpload = false,
    bool wifiOnly = false,
    int maxConcurrency = 1,
    void Function(String recordingId, int bytesSent, int totalBytes)?
    onProgress,
  }) async {
    final taken = [
      for (final row in await repo.getPendingUploadsOf('u1')) row.id,
    ];
    passes.add(taken);
    if (passes.length == 1) return firstPass.future;
    for (final id in taken) {
      await repo.updateRecording(
        id,
        LocalRecordingsCompanion(uploadStatus: Value(answer)),
      );
    }
  }

  @override
  DateTime? get lastSentAt => null;
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not expected');
}

class _AnsweringEngine implements SyncEngine {
  _AnsweringEngine(this.repo, this.status, {this.answers = true});
  final LocalRecordingRepository repo;
  final String status;
  final bool answers;
  final audio = Completer<void>();

  @override
  Future<void> uploadSingle(
    String recordingId, {
    bool deleteAfterUpload = false,
    void Function(String recordingId, int bytesSent, int totalBytes)?
    onProgress,
    void Function()? onNameAnswered,
  }) async {
    await repo.updateRecording(
      recordingId,
      LocalRecordingsCompanion(uploadStatus: Value(status)),
    );
    if (answers) onNameAnswered?.call();
    if (status == 'uploading') await audio.future;
  }

  @override
  DateTime? get lastSentAt => null;
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not expected');
}

void main() {
  late AppDatabase db;
  late LocalRecordingRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = LocalRecordingRepository(db);
  });
  tearDown(() => db.close());

  Future<LocalRecordingEntity> seed({
    String genreId = 'genre-1',
    String? subcategoryId = 'sub-1',
    String? registerId = 'reg-1',
    String? secondaryGenreId,
    String? secondarySubcategoryId,
    String? secondaryRegisterId,
    String? storytellerId,
    String? serverId,
    String? userId = 'u1',
    String uploadStatus = 'local',
    String cleaningStatus = 'none',
    String description = 'initial',
    String localFilePath = '/audio/in.m4a',
    int fileSizeBytes = 1000,
    String? gcsUrl = 'https://gcs/in.m4a',
    List<ReviewFlag> reviewFlags = const [],
    DateTime? uploadedAt,
  }) async {
    await repo.insertRecording(
      LocalRecordingsCompanion(
        id: const Value(recordingId),
        projectId: const Value('proj'),
        genreId: Value(genreId),
        subcategoryId: Value(subcategoryId),
        registerId: Value(registerId),
        secondaryGenreId: Value(secondaryGenreId),
        secondarySubcategoryId: Value(secondarySubcategoryId),
        secondaryRegisterId: Value(secondaryRegisterId),
        storytellerId: Value(storytellerId),
        userId: Value(userId),
        serverId: Value(serverId),
        title: const Value('Story'),
        description: Value(description),
        durationSeconds: const Value(30),
        fileSizeBytes: Value(fileSizeBytes),
        format: const Value('m4a'),
        localFilePath: Value(localFilePath),
        gcsUrl: Value(gcsUrl),
        uploadStatus: Value(uploadStatus),
        cleaningStatus: Value(cleaningStatus),
        recordedAt: Value(DateTime.utc(2026, 5, 1)),
        reviewFlagsJson: Value(encodeReviewFlags(reviewFlags)),
        uploadedAt: Value(uploadedAt),
      ),
    );
    return localRecordingToEntity((await repo.getRecordingById(recordingId))!);
  }

  ProviderContainer makeContainer({
    bool isOnline = false,
    RecordingApiRepository? api,
    _SyncSpy? syncSpy,
    _ListSpy? listSpy,
    _CacheDownloaderSpy? cacheDownloader,
    String signedIn = 'u1',
    bool liveRow = false,
    SyncEngine? engine,
    ConnectivityService? connectivity,
    bool wifiOnly = true,
    RecordingFileImporter? importer,
  }) {
    final container = ProviderContainer(
      overrides: [
        signedInAs(signedIn),
        connectivityServiceProvider.overrideWithValue(connectivity ?? _Wifi()),
        appDatabaseProvider.overrideWithValue(db),
        localRecordingRepositoryProvider.overrideWithValue(repo),
        // Avoid the Drift watch stream's pending Timer under flutter_test.
        if (!liveRow)
          localRecordingStreamProvider(
            recordingId,
          ).overrideWith((ref) => const Stream<LocalRecordingEntity?>.empty()),
        recordingApiRepositoryProvider.overrideWithValue(api ?? _FakeApiRepo()),
        if (engine == null)
          syncNotifierProvider.overrideWith(
            () => _SyncNotifier(isOnline, syncSpy ?? _SyncSpy(), wifiOnly),
          )
        else ...[
          syncEngineProvider.overrideWithValue(engine),
          uploadForegroundServiceProvider.overrideWithValue(
            _NoForegroundService(),
          ),
          recordingSessionNotifierProvider.overrideWith(_IdleSession.new),
        ],
        memberNotifierProvider.overrideWith(_FakeMemberNotifier.new),
        roleNotifierProvider.overrideWith(_FakeRoleNotifier.new),
        statsNotifierProvider.overrideWith(_FakeStatsNotifier.new),
        recordingsListNotifierProvider.overrideWith(
          () => _FakeListNotifier(listSpy ?? _ListSpy()),
        ),
        if (importer != null)
          recordingFileImporterProvider.overrideWithValue(importer),
        if (cacheDownloader != null)
          audioCacheDownloaderProvider.overrideWithValue(cacheDownloader.call),
        storyteller_providers.storytellerApiRepositoryProvider
            .overrideWithValue(_OfflineStorytellerApi()),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  SyncEngineImpl drainTo(_FakeApiRepo api) => SyncEngineImpl(
    recordingRepo: repo,
    storytellerRepo: LocalStorytellerRepository(db),
    connectivity: _Wifi(),
    client: AuthenticatedClient(
      client: MockClient((_) async => http.Response('', 404)),
      storage: const FlutterSecureStorage(),
    ),
    recordingApi: api,
    signedInUserId: () => 'u1',
  );

  Future<void> drain(ProviderContainer c) async {
    final sync = c.read(syncNotifierProvider.notifier);
    await pumpEventQueue();
    unawaited(sync.processQueue());
    await pumpEventQueue();
  }

  RecordingDetailNotifier notifierOf(ProviderContainer c) =>
      c.read(recordingDetailProvider(recordingId).notifier);
  RecordingDetailState stateOf(ProviderContainer c) =>
      c.read(recordingDetailProvider(recordingId));

  group('load', () {
    test('resolves the local recording offline', () async {
      await seed();
      final c = makeContainer();
      await notifierOf(c).load();

      expect(stateOf(c).recording?.id, recordingId);
      expect(stateOf(c).isLoading, isFalse);
    });

    test('another person\'s unsent recording opens as not found', () async {
      await seed(userId: 'B');
      final c = makeContainer(signedIn: 'A');

      await notifierOf(c).load();

      expect(stateOf(c).recording, isNull);
      expect(stateOf(c).isLoading, isFalse);
    });

    test('another person\'s recording whose first send never finished opens as '
        'not found', () async {
      await seed(userId: 'B', serverId: 'srv-1', gcsUrl: null);
      final c = makeContainer(signedIn: 'A');

      await notifierOf(c).load();

      expect(stateOf(c).recording, isNull);
    });

    test(
      'another person\'s recording waiting to send a new audio opens',
      () async {
        await seed(userId: 'B', serverId: 'srv-1');
        final c = makeContainer(signedIn: 'A');

        await notifierOf(c).load();

        expect(stateOf(c).recording?.id, recordingId);
      },
    );

    test('another person\'s uploaded recording opens', () async {
      await seed(userId: 'B', serverId: 'srv-1', uploadStatus: 'uploaded');
      final c = makeContainer(signedIn: 'A');

      await notifierOf(c).load();

      expect(stateOf(c).recording?.id, recordingId);
    });

    test('a write after the page opened never brings back another person\'s '
        'edit mark', () async {
      await seed(userId: 'B', serverId: 'srv-1', uploadStatus: 'uploaded');
      await repo.markMetadataPending(recordingId, {
        PendingMetadataField.title,
      }, editedBy: 'B');
      final c = makeContainer(signedIn: 'A', liveRow: true);
      addTearDown(
        c.listen(recordingDetailProvider(recordingId), (_, _) {}).close,
      );
      await notifierOf(c).load();

      await repo.updateCleaningStatus(recordingId, 'needs_cleaning');
      for (
        var i = 0;
        i < 50 && stateOf(c).recording?.cleaningStatus != 'needs_cleaning';
        i++
      ) {
        await Future<void>.delayed(Duration.zero);
      }

      expect(stateOf(c).recording?.cleaningStatus, 'needs_cleaning');
      expect(
        stateOf(c).recording?.metadataSyncStatus,
        MetadataSyncStatus.synced,
      );
    });

    test('leaves recording null and stops loading when absent', () async {
      final c = makeContainer();
      await notifierOf(c).load();

      expect(stateOf(c).recording, isNull);
      expect(stateOf(c).isLoading, isFalse);
      expect(stateOf(c).isGone, isFalse);
      expect(stateOf(c).couldNotLoad, isTrue);
    });

    test('nothing held and a server error is a failed load, until a later one '
        'answers', () async {
      final api = _FakeApiRepo(
        getRecordingError: const ServerException(statusCode: 500),
      );
      final c = makeContainer(isOnline: true, api: api);
      addTearDown(
        c.listen(recordingDetailProvider(recordingId), (_, _) {}).close,
      );

      await notifierOf(c).load();

      expect(stateOf(c).isLoading, isFalse);
      expect(stateOf(c).recording, isNull);
      expect(stateOf(c).isGone, isFalse);
      expect(stateOf(c).couldNotLoad, isTrue);

      api
        ..getRecordingError = null
        ..getRecordingResult = ServerRecording(
          id: 'srv-1',
          projectId: 'proj',
          genreId: 'genre-1',
          title: 'Story',
          durationSeconds: 30,
          fileSizeBytes: 1000,
          format: 'm4a',
          uploadStatus: 'uploaded',
          cleaningStatus: 'none',
          userId: 'u1',
          recordedAt: DateTime.utc(2026, 5, 1),
        );
      await notifierOf(c).load();

      expect(stateOf(c).recording?.title, 'Story');
      expect(stateOf(c).couldNotLoad, isFalse);
    });

    test('nothing held and a 404 is gone, not a failed load', () async {
      final api = _FakeApiRepo(
        getRecordingError: const ValidationException(
          code: 'client_404',
          statusCode: 404,
        ),
      );
      final c = makeContainer(isOnline: true, api: api);

      await notifierOf(c).load();

      expect(stateOf(c).isGone, isTrue);
      expect(stateOf(c).couldNotLoad, isFalse);
    });

    group('a recording that is only on the server', () {
      ServerRecording onServer() => ServerRecording(
        id: recordingId,
        projectId: 'proj',
        genreId: 'genre-1',
        title: 'Story',
        durationSeconds: 30,
        fileSizeBytes: 1000,
        format: 'm4a',
        uploadStatus: 'uploaded',
        cleaningStatus: 'none',
        userId: 'u1',
        recordedAt: DateTime.utc(2026, 5, 1),
      );

      Future<(ProviderContainer, _FakeApiRepo)> opened({
        bool online = true,
      }) async {
        final api = _FakeApiRepo(getRecordingResult: onServer());
        final c = makeContainer(isOnline: online, api: api);
        addTearDown(
          c.listen(recordingDetailProvider(recordingId), (_, _) {}).close,
        );
        await notifierOf(c).load();
        expect(stateOf(c).recording?.title, 'Story');
        return (c, api);
      }

      test('is not held on the phone, one on the phone is', () async {
        final (server, _) = await opened();
        expect(stateOf(server).heldOnPhone, isFalse);

        await seed();
        final c = makeContainer();
        await notifierOf(c).load();
        expect(stateOf(c).heldOnPhone, isTrue);
      });

      test('a reload that fails leaves it on screen', () async {
        final (c, api) = await opened();
        api.getRecordingError = const ServerException(statusCode: 500);

        await notifierOf(c).load();

        expect(stateOf(c).recording?.title, 'Story');
        expect(stateOf(c).couldNotLoad, isFalse);
        expect(stateOf(c).isRefreshing, isFalse);
      });

      test('a reload with the phone offline leaves it on screen', () async {
        final (c, api) = await opened();
        (c.read(syncNotifierProvider.notifier) as _SyncNotifier).goOffline();
        api.getRecordingError = const ServerException(statusCode: 500);

        await notifierOf(c).load();

        expect(stateOf(c).recording?.title, 'Story');
      });

      test('a reload the server answers with 404 takes it off', () async {
        final (c, api) = await opened();
        api.getRecordingError = const ValidationException(
          code: 'client_404',
          statusCode: 404,
        );

        await notifierOf(c).load();

        expect(stateOf(c).recording, isNull);
        expect(stateOf(c).isGone, isTrue);
      });

      test('opens while the phone has not yet learned it is online', () async {
        final api = _FakeApiRepo(getRecordingResult: onServer());
        final c = makeContainer(isOnline: false, api: api);

        await notifierOf(c).load();

        expect(stateOf(c).recording?.title, 'Story');
        expect(stateOf(c).couldNotLoad, isFalse);
      });
    });

    test('a reload keeps the recording on screen while it checks', () async {
      await seed();
      final c = makeContainer();
      await notifierOf(c).load();
      final seen = <RecordingDetailState>[];
      addTearDown(
        c
            .listen(
              recordingDetailProvider(recordingId),
              (_, next) => seen.add(next),
            )
            .close,
      );

      await notifierOf(c).load();

      expect(seen.map((s) => s.recording?.id), everyElement(recordingId));
      expect(seen.map((s) => s.isLoading), everyElement(isFalse));
      expect(seen.first.isRefreshing, isTrue);
      expect(stateOf(c).isRefreshing, isFalse);
    });

    test(
      'a first open shows the device\'s row while the server is asked',
      () async {
        await seed(serverId: 'srv-1', gcsUrl: '', uploadStatus: 'uploaded');
        final api = _FakeApiRepo(
          getRecordingResult: ServerRecording(
            id: 'srv-1',
            projectId: 'proj',
            genreId: 'genre-1',
            durationSeconds: 30,
            fileSizeBytes: 1000,
            format: 'm4a',
            gcsUrl: 'https://gcs/healed.m4a',
            uploadStatus: 'verified',
            cleaningStatus: 'none',
            userId: 'u1',
            recordedAt: DateTime.utc(2026, 5, 1),
          ),
        )..holdGet = Completer<void>();
        final c = makeContainer(isOnline: true, api: api);
        addTearDown(
          c.listen(recordingDetailProvider(recordingId), (_, _) {}).close,
        );

        final loading = notifierOf(c).load();
        await waitUntil(() => api.getRecordingCalls == 1);

        expect(stateOf(c).recording?.id, recordingId);
        expect(stateOf(c).isLoading, isFalse);
        expect(stateOf(c).isRefreshing, isTrue);

        api.holdGet!.complete();
        await loading;

        expect(stateOf(c).recording?.gcsUrl, 'https://gcs/healed.m4a');
        expect(stateOf(c).isRefreshing, isFalse);
      },
    );

    ServerRecording answer({String description = 'old'}) => ServerRecording(
      id: 'srv-1',
      projectId: 'proj',
      genreId: 'genre-1',
      durationSeconds: 30,
      fileSizeBytes: 1000,
      format: 'm4a',
      gcsUrl: 'https://gcs/in.m4a',
      uploadStatus: 'uploaded',
      cleaningStatus: 'none',
      userId: 'u1',
      description: description,
      recordedAt: DateTime.utc(2026, 5, 1),
    );

    test(
      'a first open of a row without its owner waits for the server',
      () async {
        await seed(serverId: 'srv-1', userId: '', uploadStatus: 'uploaded');
        final api = _FakeApiRepo(getRecordingResult: answer())
          ..holdGet = Completer<void>();
        final c = makeContainer(isOnline: true, api: api);
        addTearDown(
          c.listen(recordingDetailProvider(recordingId), (_, _) {}).close,
        );

        final loading = notifierOf(c).load();
        await waitUntil(() => api.getRecordingCalls == 1);

        expect(stateOf(c).recording, isNull);
        expect(stateOf(c).isLoading, isTrue);

        api.holdGet!.complete();
        await loading;

        expect(stateOf(c).recording?.description, 'old');
      },
    );

    test(
      'an edit saved while a reload asks the server outlives the answer',
      () async {
        await seed(serverId: 'srv-1', userId: '', uploadStatus: 'uploaded');
        final api = _FakeApiRepo(getRecordingResult: answer());
        final c = makeContainer(api: api);
        addTearDown(
          c.listen(recordingDetailProvider(recordingId), (_, _) {}).close,
        );
        await notifierOf(c).load();
        (c.read(syncNotifierProvider.notifier) as _SyncNotifier).goOnline();
        api.holdGet = Completer<void>();

        final reloading = notifierOf(c).load();
        await waitUntil(() => api.getRecordingCalls == 1);
        await repo.updateRecording(
          recordingId,
          const LocalRecordingsCompanion(description: Value('mine')),
        );
        api.holdGet!.complete();
        await reloading;

        expect((await repo.getRecordingById(recordingId))!.description, 'mine');
        expect(stateOf(c).recording?.description, 'mine');
      },
    );

    test('a reload that finds the recording deleted on the server erases it '
        'and says it is gone', () async {
      final dir = Directory.systemTemp.createTempSync('eng3165_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File('${dir.path}/in.m4a')..writeAsStringSync('audio');
      await seed(
        serverId: 'srv-1',
        userId: '',
        uploadStatus: 'uploaded',
        localFilePath: file.path,
      );
      final api = _FakeApiRepo(
        getRecordingError: const ValidationException(
          code: 'client_404',
          statusCode: 404,
        ),
      );
      final c = makeContainer(api: api);
      addTearDown(
        c.listen(recordingDetailProvider(recordingId), (_, _) {}).close,
      );
      await notifierOf(c).load();
      (c.read(syncNotifierProvider.notifier) as _SyncNotifier).goOnline();

      await notifierOf(c).load();

      expect(await repo.getRecordingById(recordingId), isNull);
      expect(file.existsSync(), isFalse);
      expect(stateOf(c).recording, isNull);
      expect(stateOf(c).isGone, isTrue);
    });

    test(
      'a reload that fails keeps the recording and stops checking',
      () async {
        await seed();
        final c = makeContainer();
        await notifierOf(c).load();
        await db.close();

        await notifierOf(c).load();

        expect(stateOf(c).recording?.id, recordingId);
        expect(stateOf(c).isRefreshing, isFalse);
      },
    );

    test(
      'heals the gcs url from the server when online and uploaded',
      () async {
        await seed(
          serverId: 'srv-1',
          gcsUrl: '',
          uploadStatus: 'uploaded',
          userId: 'u1',
        );
        final api = _FakeApiRepo(
          getRecordingResult: ServerRecording(
            id: 'srv-1',
            projectId: 'proj',
            genreId: 'genre-1',
            durationSeconds: 30,
            fileSizeBytes: 1000,
            format: 'm4a',
            gcsUrl: 'https://gcs/healed.m4a',
            uploadStatus: 'verified',
            cleaningStatus: 'none',
            userId: 'u1',
            recordedAt: DateTime.utc(2026, 5, 1),
          ),
        );
        final c = makeContainer(isOnline: true, api: api);

        await notifierOf(c).load();

        expect(api.getRecordingCalls, 1);
        expect(api.lastGetServerId, 'srv-1');
        final row = (await repo.getRecordingById(recordingId))!;
        expect(row.gcsUrl, 'https://gcs/healed.m4a');
        expect(row.uploadStatus, 'verified');
      },
    );

    test('does not call the server when local metadata is complete', () async {
      await seed(
        serverId: 'srv-1',
        gcsUrl: 'https://gcs/in.m4a',
        uploadStatus: 'uploaded',
        userId: 'u1',
        uploadedAt: DateTime(2026, 5, 2),
      );
      final api = _FakeApiRepo();
      final c = makeContainer(isOnline: true, api: api);

      await notifierOf(c).load();

      expect(api.getRecordingCalls, 0);
      expect(
        (await repo.getRecordingById(recordingId))!.gcsUrl,
        'https://gcs/in.m4a',
      );
    });

    test(
      'does not heal while offline even if metadata is incomplete',
      () async {
        await seed(
          serverId: 'srv-1',
          gcsUrl: '',
          uploadStatus: 'uploaded',
          userId: 'u1',
        );
        final api = _FakeApiRepo();
        final c = makeContainer(api: api);

        await notifierOf(c).load();

        expect(api.getRecordingCalls, 0);
        expect((await repo.getRecordingById(recordingId))!.gcsUrl, '');
      },
    );

    test('a 404 on the metadata heal removes the uploaded row and its '
        'audio file', () async {
      final tmpDir = Directory.systemTemp.createTempSync('eng45_detail_');
      addTearDown(() {
        if (tmpDir.existsSync()) tmpDir.deleteSync(recursive: true);
      });
      final file = File('${tmpDir.path}/in.m4a')..writeAsStringSync('audio');
      await seed(
        serverId: 'srv-1',
        gcsUrl: '',
        uploadStatus: 'uploaded',
        localFilePath: file.path,
      );
      final api = _FakeApiRepo(
        getRecordingError: const ValidationException(
          code: 'client_404',
          statusCode: 404,
        ),
      );
      final c = makeContainer(isOnline: true, api: api);
      // The erase adds enough async turns for the autoDispose provider to be
      // collected mid-load; a listener keeps the notifier (and its state) alive
      // the way the screen does.
      addTearDown(
        c.listen(recordingDetailProvider(recordingId), (_, _) {}).close,
      );

      await notifierOf(c).load();

      expect(await repo.getRecordingById(recordingId), isNull);
      expect(file.existsSync(), isFalse);
      expect(stateOf(c).recording, isNull);
      expect(stateOf(c).isLoading, isFalse);
      expect(stateOf(c).isGone, isTrue);
      expect(
        api.getRecordingCalls,
        1,
        reason: 'the row is gone for good; no point re-asking as a fallback',
      );
    });

    test('a cut saved while the server answers 404 keeps the row and its '
        'audio file', () async {
      final tmpDir = Directory.systemTemp.createTempSync('eng3552_detail_');
      addTearDown(() {
        if (tmpDir.existsSync()) tmpDir.deleteSync(recursive: true);
      });
      final file = File('${tmpDir.path}/in.m4a')..writeAsStringSync('audio');
      await seed(
        serverId: 'srv-1',
        gcsUrl: '',
        uploadStatus: 'uploaded',
        localFilePath: file.path,
      );
      final api = _FakeApiRepo(
        getRecordingError: const ValidationException(
          code: 'client_404',
          statusCode: 404,
        ),
      )..holdGet = Completer<void>();
      final c = makeContainer(isOnline: true, api: api);
      addTearDown(
        c.listen(recordingDetailProvider(recordingId), (_, _) {}).close,
      );

      final loading = notifierOf(c).load();
      await waitUntil(() => api.getRecordingCalls == 1);
      await repo.replaceAudio(
        recordingId: recordingId,
        newFilePath: file.path,
        newDurationSeconds: 10,
        newFileSizeBytes: 5,
      );
      api.holdGet!.complete();
      await loading;

      expect((await repo.getRecordingById(recordingId))?.uploadStatus, 'local');
      expect(file.existsSync(), isTrue);
      expect(stateOf(c).isGone, isFalse);
      expect(stateOf(c).recording?.uploadStatus, 'local');
    });

    test('a 404 does not remove a row that never finished uploading', () async {
      // userId is what sends this row to the server, so the heal runs even
      // though the audio may exist nowhere else (PR #193).
      await seed(serverId: 'srv-1', userId: '', uploadStatus: 'failed');
      final api = _FakeApiRepo(
        getRecordingError: const ValidationException(
          code: 'client_404',
          statusCode: 404,
        ),
      );
      final c = makeContainer(isOnline: true, api: api, signedIn: '');

      await notifierOf(c).load();

      expect(api.getRecordingCalls, greaterThan(0));
      expect(await repo.getRecordingById(recordingId), isNotNull);
      expect(stateOf(c).recording?.id, recordingId);
    });

    test('a non-404 heal failure leaves the row alone', () async {
      await seed(serverId: 'srv-1', gcsUrl: '', uploadStatus: 'uploaded');
      final api = _FakeApiRepo(getRecordingError: const NetworkException());
      final c = makeContainer(isOnline: true, api: api);

      await notifierOf(c).load();

      expect(await repo.getRecordingById(recordingId), isNotNull);
      expect(stateOf(c).recording?.id, recordingId);
      expect(stateOf(c).couldNotLoad, isFalse);
    });
  });

  group('a sent recording with no send time', () {
    final sentAt = DateTime.utc(2026, 5, 2, 8);
    ServerRecording server() => ServerRecording(
      id: 'srv-1',
      projectId: 'proj',
      genreId: 'genre-1',
      durationSeconds: 30,
      fileSizeBytes: 1000,
      format: 'm4a',
      gcsUrl: 'https://gcs/in.m4a',
      uploadStatus: 'uploaded',
      cleaningStatus: 'none',
      userId: 'u1',
      recordedAt: DateTime.utc(2026, 5, 1),
      uploadedAt: sentAt,
    );
    Future<void> open(_FakeApiRepo api, {bool isOnline = true}) =>
        notifierOf(makeContainer(isOnline: isOnline, api: api)).load();

    test('asks the server once, keeps its time and never asks again', () async {
      await seed(serverId: 'srv-1', uploadStatus: 'uploaded');
      final api = _FakeApiRepo(getRecordingResult: server());

      await open(api);
      await open(api);

      expect(api.getRecordingCalls, 1);
      final row = (await repo.getRecordingById(recordingId))!;
      expect(row.uploadedAt!.toUtc(), sentAt);
    });

    for (final (name, isOnline, error) in [
      ('offline', false, null),
      ('on a failure', true, const NetworkException()),
    ]) {
      test('$name opens without it and asks on the next opening', () async {
        await seed(serverId: 'srv-1', uploadStatus: 'uploaded');
        final c = makeContainer(
          isOnline: isOnline,
          api: _FakeApiRepo(getRecordingError: error),
        );

        await notifierOf(c).load();

        expect(stateOf(c).recording?.uploadedAt, isNull);
        expect(stateOf(c).recording?.uploadStatus, 'uploaded');
        await open(_FakeApiRepo(getRecordingResult: server()));
        final row = (await repo.getRecordingById(recordingId))!;
        expect(row.uploadedAt!.toUtc(), sentAt);
      });
    }
  });

  group('setStoryteller', () {
    test('writes the storyteller id and syncs the server', () async {
      // Needs a server copy and a connection to have a server to sync with:
      // since ENG-411 the mutation gates on both, like the other five.
      final recording = await seed(serverId: 'srv-1');
      final api = _FakeApiRepo();
      final c = makeContainer(isOnline: true, api: api);

      await notifierOf(c).setStoryteller(
        recording,
        Storyteller(
          id: 'st-9',
          projectId: 'proj',
          name: 'Ana',
          sex: StorytellerSex.female,
          externalAcceptanceConfirmed: false,
          createdAt: DateTime.utc(2026, 1, 1),
        ),
      );

      expect((await repo.getRecordingById(recordingId))!.storytellerId, 'st-9');
      expect(api.lastUpdate['storytellerId'], 'st-9');
    });

    group('a storyteller still on the phone', () {
      const localId = 'stl_1795065034097_b202a0';
      const sentId = '4c038139-9d2e-4f6a-b1c4-7e2f0a9d3b51';

      Storyteller leilani({String? createdBy}) => Storyteller(
        id: localId,
        createdByUserId: createdBy,
        projectId: 'proj',
        name: 'Leilani Kahale',
        sex: StorytellerSex.female,
        externalAcceptanceConfirmed: true,
        createdAt: DateTime.utc(2026, 1, 1),
      );

      Future<void> storeStoryteller({String? sentAs}) async {
        final storytellers = LocalStorytellerRepository(db);
        await storytellers.insertLocal(leilani());
        if (sentAs != null) await storytellers.markUploaded(localId, sentAs);
      }

      test('is never sent to the server, and the link waits', () async {
        final recording = await seed(serverId: 'srv-1');
        await storeStoryteller();
        final api = _FakeApiRepo();
        final spy = _SyncSpy();
        final c = makeContainer(isOnline: true, api: api, syncSpy: spy);
        final result = await notifierOf(c).setStoryteller(recording, leilani());
        expect(result, RecordingMutationResult.success);
        expect(api.updateCalls, 0);
        final row = (await repo.getRecordingById(recordingId))!;
        expect(row.storytellerId, localId);
        expect(row.pendingMetadataJson, contains('storyteller'));
        expect(spy.processQueueCalls, 1);
      });

      test(
        'offline, is saved on the phone only and nothing is kicked',
        () async {
          final recording = await seed(serverId: 'srv-1');
          await storeStoryteller();
          final spy = _SyncSpy();
          final c = makeContainer(syncSpy: spy);

          final result = await notifierOf(
            c,
          ).setStoryteller(recording, leilani());

          expect(result, RecordingMutationResult.savedLocallyOnly);
          expect(spy.processQueueCalls, 0);
        },
      );

      test('on mobile data with Wi-Fi only, is saved on the phone only, from '
          'the picker and from the details sheet', () async {
        final recording = await seed(serverId: 'srv-1');
        await storeStoryteller();
        final spy = _SyncSpy();
        final c = makeContainer(
          isOnline: true,
          connectivity: _MobileData(),
          syncSpy: spy,
        );
        final notifier = notifierOf(c);
        final picked = await notifier.setStoryteller(recording, leilani());
        final saved = await notifier.saveDetails(
          recording,
          title: 'Story',
          description: 'initial',
          storyteller: leilani(),
        );
        expect(picked, RecordingMutationResult.savedLocallyOnly);
        expect(saved, RecordingMutationResult.savedLocallyOnly);
        expect(spy.processQueueCalls, 0);
      });

      test(
        'on mobile data with Wi-Fi only off, is kicked and not held',
        () async {
          final recording = await seed(serverId: 'srv-1');
          await storeStoryteller();
          final spy = _SyncSpy();
          final c = makeContainer(
            isOnline: true,
            connectivity: _MobileData(),
            wifiOnly: false,
            syncSpy: spy,
          );

          final result = await notifierOf(
            c,
          ).setStoryteller(recording, leilani());

          expect(result, RecordingMutationResult.success);
          expect(spy.processQueueCalls, 1);
        },
      );

      test('a details save sends the other edits and holds the link', () async {
        final recording = await seed(
          serverId: 'srv-1',
          cleaningStatus: 'needs_cleaning',
        );
        await repo.markMetadataPending(recordingId, {
          PendingMetadataField.cleaningStatus,
        }, editedBy: 'u1');
        await storeStoryteller();
        final api = _FakeApiRepo();
        final c = makeContainer(isOnline: true, api: api);

        await notifierOf(c).saveDetails(
          recording,
          title: 'Story',
          description: 'a fresh note',
          storyteller: leilani(),
        );

        expect(api.lastUpdate['cleaningStatus'], 'needs_cleaning');
        expect(api.lastUpdate['storytellerId'], isNull);
        final row = (await repo.getRecordingById(recordingId))!;
        expect(row.storytellerId, localId);
        expect(row.pendingMetadataJson, contains('storyteller'));
      });

      test(
        'on a recording only the server has, fails and sends nothing',
        () async {
          final recording = await seed(serverId: 'srv-1');
          await repo.deleteRecording(recordingId);
          await storeStoryteller();
          final api = _FakeApiRepo();
          final c = makeContainer(isOnline: true, api: api);

          final result = await notifierOf(
            c,
          ).setStoryteller(recording, leilani());

          expect(result, RecordingMutationResult.failed);
          expect(api.updateCalls, 0);
        },
      );

      group('on a recording only the server has', () {
        late LocalRecordingEntity recording;
        late List<String> posted;
        var answer = 201;

        setUp(() async {
          TestWidgetsFlutterBinding.ensureInitialized();
          SharedPreferences.setMockInitialValues({});
          recording = await seed(serverId: 'srv-1');
          await repo.deleteRecording(recordingId);
          await LocalStorytellerRepository(
            db,
          ).insertLocal(leilani(createdBy: 'u1'));
          posted = [];
          answer = 201;
        });

        SyncEngineImpl engine(_FakeApiRepo api, ConnectivityService network) =>
            SyncEngineImpl(
              recordingRepo: repo,
              storytellerRepo: LocalStorytellerRepository(db),
              connectivity: network,
              client: AuthenticatedClient(
                client: MockClient((request) async {
                  posted.add(request.url.path);
                  return http.Response(jsonEncode({'id': sentId}), answer);
                }),
                storage: _Token(),
              ),
              recordingApi: api,
              signedInUserId: () => 'u1',
            );

        Future<(RecordingMutationResult, _FakeApiRepo)> pick({
          ConnectivityService? network,
        }) async {
          final api = _FakeApiRepo();
          final on = network ?? _Wifi();
          final c = makeContainer(
            api: api,
            engine: engine(api, on),
            connectivity: on,
          );
          c.read(syncNotifierProvider);
          await pumpEventQueue();
          final result = await notifierOf(
            c,
          ).setStoryteller(recording, leilani());
          return (result, api);
        }

        test('is sent first, and the recording takes its real id', () async {
          final (result, api) = await pick();

          expect(result, RecordingMutationResult.success);
          expect(posted, ['/api/oc/projects/proj/storytellers']);
          expect(api.lastUpdate['storytellerId'], sentId);
        });

        test('refused, the recording keeps what it had', () async {
          answer = 422;
          final (result, api) = await pick();

          expect(result, RecordingMutationResult.failed);
          expect(posted, hasLength(1));
          expect(api.updateCalls, 0);
        });

        test('on mobile data with Wi-Fi only, sends nothing', () async {
          final (result, api) = await pick(network: _MobileData());

          expect(result, RecordingMutationResult.failed);
          expect(posted, isEmpty);
          expect(api.updateCalls, 0);
        });
      });

      test('once sent, goes up with its real id', () async {
        final recording = await seed(serverId: 'srv-1');
        await storeStoryteller(sentAs: sentId);
        final api = _FakeApiRepo();
        final c = makeContainer(isOnline: true, api: api);

        await notifierOf(c).setStoryteller(recording, leilani());

        expect(api.lastUpdate['storytellerId'], sentId);
        expect(
          (await repo.getRecordingById(recordingId))!.storytellerId,
          sentId,
        );
      });
    });

    test('clears the storyteller id when deselected', () async {
      final recording = await seed(storytellerId: 'st-1');
      final c = makeContainer();

      await notifierOf(c).setStoryteller(recording, null);

      expect((await repo.getRecordingById(recordingId))!.storytellerId, isNull);
    });
  });

  // ENG-379: the pendency rule reads the stored flags for any recording the
  // server knows about, so an edit that clears a pendency on the server has to
  // land in the row. Every one of these mutations already had the answer in the
  // response it threw away.
  group('review flags from the write response', () {
    Future<List<PendencyKind>> storedPendencies() async =>
        recordingPendencies((await repo.getRecordingEntityById(recordingId))!);

    test('assigning a storyteller stops the recording owing one', () async {
      final recording = await seed(
        serverId: 'srv-1',
        reviewFlags: const [
          ReviewFlag(code: 'missing_storyteller', origin: 'system'),
        ],
      );
      // Online, like its siblings below: the flags come off the write response,
      // and since ENG-411 this mutation does not write to an unreachable server.
      final c = makeContainer(
        isOnline: true,
        api: _FakeApiRepo(updateReviewFlags: const []),
      );

      await notifierOf(c).setStoryteller(
        recording,
        Storyteller(
          id: 'st-9',
          projectId: 'proj',
          name: 'Ana',
          sex: StorytellerSex.female,
          externalAcceptanceConfirmed: false,
          createdAt: DateTime.utc(2026, 1, 1),
        ),
      );

      expect(await storedPendencies(), isEmpty);
    });

    test('classifying stops the recording owing a classification', () async {
      final recording = await seed(
        serverId: 'srv-1',
        reviewFlags: const [
          ReviewFlag(code: 'missing_classification', origin: 'system'),
        ],
      );
      final c = makeContainer(
        isOnline: true,
        api: _FakeApiRepo(updateReviewFlags: const []),
      );

      await notifierOf(c).classify(
        recording,
        const ClassifyResult(
          genreId: 'genre-2',
          subcategoryId: 'sub-2',
          registerId: 'reg-2',
        ),
      );

      expect(await storedPendencies(), isEmpty);
    });

    test('moving a recording to another category stops it owing one', () async {
      final recording = await seed(
        serverId: 'srv-1',
        reviewFlags: const [
          ReviewFlag(code: 'missing_classification', origin: 'system'),
        ],
      );
      final c = makeContainer(
        isOnline: true,
        api: _FakeApiRepo(updateReviewFlags: const []),
      );

      await notifierOf(c).moveCategory(
        recording,
        const MoveCategoryResult(genreId: 'genre-2', subcategoryId: 'sub-2'),
      );

      expect(await storedPendencies(), isEmpty);
    });

    test(
      'saving a secondary classification takes the flags that came back',
      () async {
        final recording = await seed(
          serverId: 'srv-1',
          reviewFlags: const [
            ReviewFlag(code: 'missing_classification', origin: 'system'),
          ],
        );
        final c = makeContainer(
          isOnline: true,
          api: _FakeApiRepo(
            updateReviewFlags: const [
              ReviewFlag(code: 'missing_storyteller', origin: 'system'),
            ],
          ),
        );

        await notifierOf(c).saveSecondary(
          recording,
          const SecondaryValues(genreId: 'genre-3', registerId: 'reg-3'),
        );

        expect(await storedPendencies(), [PendencyKind.storyteller]);
      },
    );

    test('a server that says nothing about the flags leaves the stored ones '
        'alone', () async {
      final recording = await seed(
        serverId: 'srv-1',
        reviewFlags: const [
          ReviewFlag(code: 'missing_storyteller', origin: 'system'),
        ],
      );
      final c = makeContainer(isOnline: true, api: _FakeApiRepo());

      await notifierOf(c).classify(
        recording,
        const ClassifyResult(genreId: 'genre-2', subcategoryId: 'sub-2'),
      );

      expect(await storedPendencies(), [PendencyKind.storyteller]);
    });
  });

  group('saveDetails', () {
    test(
      'updates only the description locally when title is unchanged',
      () async {
        final recording = await seed(description: 'old');
        final api = _FakeApiRepo();
        final c = makeContainer(api: api);

        await notifierOf(
          c,
        ).saveDetails(recording, title: 'Story', description: 'a fresh note');

        expect(
          (await repo.getRecordingById(recordingId))!.description,
          'a fresh note',
        );
        // Native description edit goes through the local repo, not the API.
        expect(api.updateCalls, 0);
      },
    );

    test('saves a changed title and patches the list cache', () async {
      final recording = await seed(); // title 'Story', description 'initial'
      final listSpy = _ListSpy();
      final c = makeContainer(listSpy: listSpy);

      await notifierOf(
        c,
      ).saveDetails(recording, title: 'A New Title', description: 'initial');

      expect((await repo.getRecordingById(recordingId))!.title, 'A New Title');
      expect(listSpy.patchedTitle, 'A New Title');
    });

    test(
      'renaming a title-conflict recording puts it back in the queue',
      () async {
        final recording = await seed(uploadStatus: 'failed_conflict');
        final c = makeContainer();

        await notifierOf(
          c,
        ).saveDetails(recording, title: 'A Free Name', description: 'initial');

        final row = (await repo.getRecordingById(recordingId))!;
        expect(row.title, 'A Free Name');
        expect(row.uploadStatus, 'local');
      },
    );

    test('a rename the server also rejects reports the clash and leaves the '
        'recording recoverable', () async {
      // Second conflict: the user renamed a name-clashed recording onto
      // another title that is already taken in the project.
      final recording = await seed(
        uploadStatus: 'failed_conflict',
        serverId: 'srv-1',
      );
      final api = _FakeApiRepo(updateError: const ConflictException());
      final c = makeContainer(isOnline: true, api: api);

      final outcome = await notifierOf(
        c,
      ).saveDetails(recording, title: 'Also Taken', description: 'initial');

      expect(outcome, RecordingMutationResult.titleConflict);
      final row = (await repo.getRecordingById(recordingId))!;
      // The local row must not claim a title the server refused...
      expect(row.title, 'Story');
      // ...and the recording stays conflicted, so the rename banner is still
      // there and the user can try another name.
      expect(row.uploadStatus, 'failed_conflict');
    });

    test(
      'lengthening the description of a blocked recording requeues it',
      () async {
        // A recording that predates the create-time description rule was parked
        // in failed_description by the upload pre-flight. Fixing the
        // description is the exit; it must not stay stuck.
        final recording = await seed(uploadStatus: 'failed_description');
        final c = makeContainer();

        await notifierOf(c).saveDetails(
          recording,
          title: 'Story',
          description: 'A description with enough substance to be accepted',
        );

        final row = (await repo.getRecordingById(recordingId))!;
        expect(
          row.description,
          'A description with enough substance to be accepted',
        );
        expect(row.uploadStatus, 'local');
      },
    );

    test(
      'lengthening the description of an uploaded recording leaves its upload '
      'state alone',
      () async {
        final recording = await seed(uploadStatus: 'uploaded');
        final c = makeContainer();

        await notifierOf(c).saveDetails(
          recording,
          title: 'Story',
          description: 'A description with enough substance to be accepted',
        );

        expect(
          (await repo.getRecordingById(recordingId))!.uploadStatus,
          'uploaded',
        );
      },
    );

    test(
      'renaming an uploaded recording leaves its upload state alone',
      () async {
        final recording = await seed(uploadStatus: 'uploaded');
        final c = makeContainer();

        await notifierOf(
          c,
        ).saveDetails(recording, title: 'A New Title', description: 'initial');

        expect(
          (await repo.getRecordingById(recordingId))!.uploadStatus,
          'uploaded',
        );
      },
    );

    // ENG-399: the ENG-380 use-cases already distinguish a local-only save,
    // but saveDetails threw that answer away and reported a clean success —
    // so an offline rename looked like it had reached the server.
    test('reports a rename that never left the device', () async {
      final recording = await seed(uploadStatus: 'verified', serverId: 'srv-1');
      final api = _FakeApiRepo();
      final c = makeContainer(api: api);

      final result = await notifierOf(
        c,
      ).saveDetails(recording, title: 'A New Title', description: 'initial');

      expect(result, RecordingMutationResult.savedLocallyOnly);
      expect(api.updateCalls, 0);
      expect((await repo.getRecordingById(recordingId))!.title, 'A New Title');
    });

    test('reports a description edit that never left the device', () async {
      final recording = await seed(uploadStatus: 'verified', serverId: 'srv-1');
      final api = _FakeApiRepo();
      final c = makeContainer(api: api);

      final result = await notifierOf(
        c,
      ).saveDetails(recording, title: 'Story', description: 'a fresh note');

      expect(result, RecordingMutationResult.savedLocallyOnly);
      expect(api.updateCalls, 0);
      expect(
        (await repo.getRecordingById(recordingId))!.description,
        'a fresh note',
      );
    });

    test(
      'a recording the server does not know yet still saves cleanly offline',
      () async {
        // No serverId: title and description ride along on the upload, so
        // nothing is pending and the user must not be told otherwise.
        final recording = await seed(serverId: null);
        final c = makeContainer();

        final result = await notifierOf(
          c,
        ).saveDetails(recording, title: 'A New Title', description: 'a note');

        expect(result, RecordingMutationResult.success);
      },
    );
  });

  group('toggleCleaningStatus', () {
    test('a second tap while the mark is on its way sends it once', () async {
      final recording = await seed(
        uploadStatus: 'uploaded',
        serverId: 'srv-1',
        uploadedAt: DateTime(2026, 5, 2),
      );
      final arrives = Completer<void>();
      final api = _FakeApiRepo()..holdNext = arrives;
      final c = makeContainer(isOnline: true, api: api);
      addTearDown(
        c.listen(recordingDetailProvider(recordingId), (_, _) {}).close,
      );

      final first = notifierOf(c).toggleCleaningStatus(recording);
      final second = notifierOf(c).toggleCleaningStatus(recording);
      arrives.complete();

      expect(await first, RecordingMutationResult.success);
      expect(await second, RecordingMutationResult.success);
      expect(api.cleaningSent, ['needs_cleaning']);
    });

    test(
      'flips the status locally without an API call when not uploaded',
      () async {
        final recording = await seed(
          uploadStatus: 'local',
          cleaningStatus: 'none',
        );
        final api = _FakeApiRepo();
        final c = makeContainer(api: api);

        final result = await notifierOf(c).toggleCleaningStatus(recording);

        expect(result, RecordingMutationResult.success);
        expect(
          (await repo.getRecordingById(recordingId))!.cleaningStatus,
          'needs_cleaning',
        );
        expect(api.updateCalls, 0);
      },
    );

    test('flags a cleaned recording for cleaning again', () async {
      final recording = await seed(
        uploadStatus: 'verified',
        cleaningStatus: 'cleaned',
        serverId: 'srv-1',
      );
      final api = _FakeApiRepo();
      final c = makeContainer(isOnline: true, api: api);

      await notifierOf(c).toggleCleaningStatus(recording);

      expect(api.lastUpdate['cleaningStatus'], 'needs_cleaning');
      expect(
        (await repo.getRecordingById(recordingId))!.cleaningStatus,
        'needs_cleaning',
      );
    });

    test('calls the API when the recording was uploaded', () async {
      final recording = await seed(
        uploadStatus: 'uploaded',
        cleaningStatus: 'needs_cleaning',
        serverId: 'srv-1',
      );
      final api = _FakeApiRepo();
      final c = makeContainer(isOnline: true, api: api);

      await notifierOf(c).toggleCleaningStatus(recording);

      expect(api.lastUpdate['cleaningStatus'], 'none');
      expect(
        (await repo.getRecordingById(recordingId))!.cleaningStatus,
        'none',
      );
    });

    test('calls the API when the recording was verified', () async {
      final recording = await seed(
        uploadStatus: 'verified',
        cleaningStatus: 'none',
        serverId: 'srv-1',
      );
      final api = _FakeApiRepo();
      final c = makeContainer(isOnline: true, api: api);

      final result = await notifierOf(c).toggleCleaningStatus(recording);

      expect(result, RecordingMutationResult.success);
      expect(api.updateCalls, 1);
      expect(api.lastUpdate['cleaningStatus'], 'needs_cleaning');
      expect(
        (await repo.getRecordingById(recordingId))!.cleaningStatus,
        'needs_cleaning',
      );
    });

    // ENG-399: since ENG-376 counted `verified` as server-known, the common
    // recording takes the server path — so a plain network error used to throw
    // the edit away instead of keeping it.
    test(
      'keeps the edit on the device when the server is unreachable',
      () async {
        final recording = await seed(
          uploadStatus: 'verified',
          cleaningStatus: 'none',
          serverId: 'srv-1',
        );
        final api = _FakeApiRepo(updateError: Exception('connection failed'));
        final c = makeContainer(isOnline: true, api: api);

        final result = await notifierOf(c).toggleCleaningStatus(recording);

        expect(result, RecordingMutationResult.savedLocallyOnly);
        expect(
          (await repo.getRecordingById(recordingId))!.cleaningStatus,
          'needs_cleaning',
        );
      },
    );

    test('writes locally without trying the server while offline', () async {
      final recording = await seed(
        uploadStatus: 'verified',
        cleaningStatus: 'none',
        serverId: 'srv-1',
      );
      final api = _FakeApiRepo();
      final c = makeContainer(api: api);

      final result = await notifierOf(c).toggleCleaningStatus(recording);

      expect(result, RecordingMutationResult.savedLocallyOnly);
      expect(api.updateCalls, 0);
      expect(
        (await repo.getRecordingById(recordingId))!.cleaningStatus,
        'needs_cleaning',
      );
    });

    test('returns forbidden and leaves the row untouched on 403', () async {
      final recording = await seed(
        uploadStatus: 'verified',
        cleaningStatus: 'none',
        serverId: 'srv-1',
      );
      final api = _FakeApiRepo(updateError: const ForbiddenException());
      final c = makeContainer(isOnline: true, api: api);

      final result = await notifierOf(c).toggleCleaningStatus(recording);

      expect(result, RecordingMutationResult.forbidden);
      expect(
        (await repo.getRecordingById(recordingId))!.cleaningStatus,
        'none',
      );
    });
    test('undoing a mark sends the mark, then its undo, and leaves the '
        'recording unmarked', () async {
      final recording = await seed(
        uploadStatus: 'verified',
        cleaningStatus: 'none',
        serverId: 'srv-1',
      );
      final api = _FakeApiRepo();
      final c = makeContainer(isOnline: true, api: api);

      await notifierOf(c).toggleCleaningStatus(recording);
      final result = await notifierOf(c).undoCleaningMark();

      expect(result, RecordingMutationResult.success);
      expect(api.cleaningSent, ['needs_cleaning', 'none']);
      expect(
        (await repo.getRecordingById(recordingId))!.cleaningStatus,
        'none',
      );
    });

    test('a mark undone offline cancels it in the queue: the server never '
        'sees the mark', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({});
      final recording = await seed(
        uploadStatus: 'verified',
        cleaningStatus: 'none',
        serverId: 'srv-1',
      );
      final api = _FakeApiRepo();
      final c = makeContainer(api: api);

      await notifierOf(c).toggleCleaningStatus(recording);
      final result = await notifierOf(c).undoCleaningMark();

      expect(result, RecordingMutationResult.savedLocallyOnly);
      expect(api.updateCalls, 0);
      await drain(makeContainer(api: api, engine: drainTo(api)));

      expect(api.cleaningSent, ['none']);
      final row = (await repo.getRecordingById(recordingId))!;
      expect(row.cleaningStatus, 'none');
      expect(decodePendingMetadataFields(row.pendingMetadataJson), isEmpty);
    });

    test('undoing a mark on a cleaned recording leaves it unmarked, not '
        'cleaned', () async {
      final recording = await seed(
        uploadStatus: 'verified',
        cleaningStatus: 'cleaned',
        serverId: 'srv-1',
      );
      final api = _FakeApiRepo();
      final c = makeContainer(isOnline: true, api: api);

      await notifierOf(c).toggleCleaningStatus(recording);
      await notifierOf(c).undoCleaningMark();

      expect(api.cleaningSent, ['needs_cleaning', 'none']);
      expect(
        (await repo.getRecordingById(recordingId))!.cleaningStatus,
        'none',
      );
    });

    test('an undo while the drain is still sending the mark lands after it, '
        'so the server ends unmarked', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({});
      await seed(
        uploadStatus: 'verified',
        cleaningStatus: 'needs_cleaning',
        serverId: 'srv-1',
      );
      await repo.markMetadataPending(recordingId, {
        PendingMetadataField.cleaningStatus,
      }, editedBy: 'u1');
      final markArrives = Completer<void>();
      final api = _FakeApiRepo()..holdNext = markArrives;
      final c = makeContainer(api: api, engine: drainTo(api));
      await drain(c);
      expect(api.cleaningSent, ['needs_cleaning']);
      await notifierOf(c).load();

      final undoing = notifierOf(c).undoCleaningMark();
      markArrives.complete();
      await undoing;
      await pumpEventQueue(times: 200);

      expect(api.serverCleaning, 'none');
      final row = (await repo.getRecordingById(recordingId))!;
      expect(row.cleaningStatus, 'none');
      expect(decodePendingMetadataFields(row.pendingMetadataJson), isEmpty);
    });
  });

  group('moveCategory', () {
    test(
      'updates the primary category and clears secondary on success',
      () async {
        final recording = await seed(secondaryGenreId: 'sg-old');
        final api = _FakeApiRepo();
        final c = makeContainer(isOnline: true, api: api);

        final result = await notifierOf(c).moveCategory(
          recording,
          const MoveCategoryResult(
            genreId: 'genre-2',
            subcategoryId: 'sub-2',
            clearSecondary: true,
          ),
        );

        expect(result, RecordingMutationResult.success);
        final row = (await repo.getRecordingById(recordingId))!;
        expect(row.genreId, 'genre-2');
        expect(row.secondaryGenreId, isNull);
        expect(api.lastUpdate['clearSecondary'], true);
      },
    );

    test('a move with no kind clears the kind on the server too', () async {
      final recording = await seed(genreId: 'genre-1');
      final api = _FakeApiRepo();
      final c = makeContainer(isOnline: true, api: api);

      await notifierOf(
        c,
      ).moveCategory(recording, const MoveCategoryResult(genreId: 'genre-2'));

      expect(api.lastUpdate['subcategoryId'], kUnclassifiedSubcategoryId);
      expect((await repo.getRecordingById(recordingId))!.subcategoryId, null);
    });

    test('returns forbidden and leaves the row untouched on 403', () async {
      final recording = await seed(genreId: 'genre-1');
      final api = _FakeApiRepo(updateError: const ForbiddenException());
      final c = makeContainer(isOnline: true, api: api);

      final result = await notifierOf(c).moveCategory(
        recording,
        const MoveCategoryResult(
          genreId: 'genre-2',
          subcategoryId: 'sub-2',
          clearSecondary: false,
        ),
      );

      expect(result, RecordingMutationResult.forbidden);
      expect((await repo.getRecordingById(recordingId))!.genreId, 'genre-1');
    });

    test('returns failed when the API reports no success', () async {
      final recording = await seed();
      final api = _FakeApiRepo(updateResult: false);
      final c = makeContainer(isOnline: true, api: api);

      final result = await notifierOf(c).moveCategory(
        recording,
        const MoveCategoryResult(
          genreId: 'genre-2',
          subcategoryId: 'sub-2',
          clearSecondary: false,
        ),
      );

      expect(result, RecordingMutationResult.failed);
    });

    // ENG-399: same shape as toggleCleaningStatus — a network error used to
    // discard the move instead of keeping it on the device.
    test(
      'keeps the move on the device when the server is unreachable',
      () async {
        final recording = await seed(
          genreId: 'genre-1',
          uploadStatus: 'verified',
          serverId: 'srv-1',
        );
        final api = _FakeApiRepo(updateError: Exception('connection failed'));
        final c = makeContainer(isOnline: true, api: api);

        final result = await notifierOf(c).moveCategory(
          recording,
          const MoveCategoryResult(
            genreId: 'genre-2',
            subcategoryId: 'sub-2',
            clearSecondary: false,
          ),
        );

        expect(result, RecordingMutationResult.savedLocallyOnly);
        expect((await repo.getRecordingById(recordingId))!.genreId, 'genre-2');
      },
    );

    test('writes locally without trying the server while offline', () async {
      final recording = await seed(
        genreId: 'genre-1',
        uploadStatus: 'verified',
        serverId: 'srv-1',
      );
      final api = _FakeApiRepo();
      final c = makeContainer(api: api);

      final result = await notifierOf(c).moveCategory(
        recording,
        const MoveCategoryResult(
          genreId: 'genre-2',
          subcategoryId: 'sub-2',
          clearSecondary: false,
        ),
      );

      expect(result, RecordingMutationResult.savedLocallyOnly);
      expect(api.updateCalls, 0);
      expect((await repo.getRecordingById(recordingId))!.genreId, 'genre-2');
    });

    test('choosing a new register on a recording classified Informal saves it '
        'locally and sends it as register_id', () async {
      final recording = await seed(
        registerId: 'casual',
        uploadStatus: 'verified',
        serverId: 'srv-1',
      );
      final api = _FakeApiRepo();
      final c = makeContainer(isOnline: true, api: api);

      await notifierOf(c).moveCategory(
        recording,
        const MoveCategoryResult(
          genreId: 'genre-1',
          subcategoryId: 'sub-1',
          registerId: 'formal',
        ),
      );

      expect((await repo.getRecordingById(recordingId))!.registerId, 'formal');
      expect(api.lastUpdate['registerId'], 'formal');
    });

    test('moving to a register that completes the secondary triple sends the '
        'secondary without subcategory as an explicit null', () async {
      final recording = await seed(
        registerId: 'casual',
        secondaryGenreId: 'genre-1',
        secondarySubcategoryId: 'sub-1',
        secondaryRegisterId: 'formal',
        uploadStatus: 'verified',
        serverId: 'srv-1',
      );
      final api = _FakeApiRepo();
      final c = makeContainer(isOnline: true, api: api);

      await notifierOf(c).moveCategory(
        recording,
        const MoveCategoryResult(
          genreId: 'genre-1',
          subcategoryId: 'sub-1',
          registerId: 'formal',
          secondaryGenreId: 'genre-1',
          secondaryRegisterId: 'formal',
        ),
      );

      expect(api.lastBody, containsPair('register_id', 'formal'));
      expect(api.lastBody, containsPair('secondary_subcategory_id', null));
    });

    test('moving without touching the register keeps the current register and '
        'sends no register_id', () async {
      final recording = await seed(
        registerId: 'casual',
        uploadStatus: 'verified',
        serverId: 'srv-1',
      );
      final api = _FakeApiRepo();
      final c = makeContainer(isOnline: true, api: api);

      await notifierOf(c).moveCategory(
        recording,
        const MoveCategoryResult(genreId: 'genre-2', subcategoryId: 'sub-2'),
      );

      expect((await repo.getRecordingById(recordingId))!.registerId, 'casual');
      expect(api.lastUpdate['registerId'], isNull);
    });

    test(
      'changing only the secondary classification sends no register_id',
      () async {
        final recording = await seed(
          registerId: 'casual',
          uploadStatus: 'verified',
          serverId: 'srv-1',
        );
        final api = _FakeApiRepo();
        final c = makeContainer(isOnline: true, api: api);

        await notifierOf(c).moveCategory(
          recording,
          const MoveCategoryResult(
            genreId: 'genre-1',
            subcategoryId: 'sub-1',
            secondaryGenreId: 'genre-3',
            secondaryRegisterId: 'formal',
          ),
        );

        expect(api.lastUpdate['registerId'], isNull);
        expect(api.lastUpdate['genreId'], 'genre-1');
        expect(api.lastUpdate['subcategoryId'], 'sub-1');
        expect(api.lastUpdate['secondaryGenreId'], 'genre-3');
        expect(api.lastUpdate['secondaryRegisterId'], 'formal');
      },
    );
  });

  group('saveClassification', () {
    test('a reclassify keeps the second classification and sends the way '
        'only when it changed', () async {
      await seed(
        serverId: 'srv-1',
        secondaryGenreId: 'genre-3',
        secondaryRegisterId: 'reg-3',
      );
      final api = _FakeApiRepo();
      final c = makeContainer(isOnline: true, api: api);
      await notifierOf(c).load();

      await notifierOf(c).saveClassification(
        const ClassifyResult(genreId: 'genre-2', registerId: 'reg-1'),
        reclassify: true,
      );
      expect(
        (api.lastUpdate['registerId'], api.lastUpdate['secondaryGenreId']),
        (null, null),
      );
      expect(
        (await repo.getRecordingById(recordingId))!.secondaryGenreId,
        'genre-3',
      );

      await notifierOf(c).saveClassification(
        const ClassifyResult(genreId: 'genre-2', registerId: 'reg-2'),
        reclassify: true,
      );
      expect(api.lastUpdate['registerId'], 'reg-2');
      expect((await repo.getRecordingById(recordingId))!.registerId, 'reg-2');
    });

    test('a ficha completion sends the answer as it is', () async {
      await seed(serverId: 'srv-1');
      final api = _FakeApiRepo();
      final c = makeContainer(isOnline: true, api: api);
      await notifierOf(c).load();

      await notifierOf(c).saveClassification(
        const ClassifyResult(genreId: 'genre-2', registerId: 'reg-1'),
        reclassify: false,
      );

      expect(api.lastUpdate['registerId'], 'reg-1');
    });

    test('fails with no recording loaded', () async {
      await seed(serverId: 'srv-1');
      final c = makeContainer(isOnline: true, api: _FakeApiRepo());

      expect(
        await notifierOf(c).saveClassification(
          const ClassifyResult(genreId: 'genre-2'),
          reclassify: true,
        ),
        RecordingMutationResult.failed,
      );
    });
  });

  group('classify', () {
    test('a classification from a copy older than the phone\'s keeps the '
        'second classification the phone holds', () async {
      final opened = await seed(
        serverId: 'srv-1',
        secondaryGenreId: 'sg-older',
        secondaryRegisterId: 'sr-1',
      );
      await repo.updateSecondaryClassification(
        recordingId,
        genreId: 'sg-newer',
        registerId: 'sr-1',
      );
      final c = makeContainer();

      await notifierOf(c).classify(
        opened,
        const ClassifyResult(
          genreId: 'genre-2',
          secondaryGenreId: 'sg-older',
          secondaryRegisterId: 'sr-1',
        ),
      );
      await notifierOf(c).moveCategory(
        opened,
        const MoveCategoryResult(
          genreId: 'genre-3',
          subcategoryId: 'sub-3',
          secondaryGenreId: 'sg-older',
          secondaryRegisterId: 'sr-1',
        ),
      );

      final row = (await repo.getRecordingById(recordingId))!;
      expect((row.genreId, row.secondaryGenreId), ('genre-3', 'sg-newer'));
    });

    test('does not send the second classification the person left alone, '
        'which the server may hold newer', () async {
      final recording = await seed(
        serverId: 'srv-1',
        secondaryGenreId: 'sg-stale',
        secondaryRegisterId: 'sr-stale',
      );
      final api = _FakeApiRepo();
      final c = makeContainer(isOnline: true, api: api);

      await notifierOf(c).classify(
        recording,
        const ClassifyResult(
          genreId: 'genre-2',
          subcategoryId: 'sub-2',
          secondaryGenreId: 'sg-stale',
          secondaryRegisterId: 'sr-stale',
        ),
      );

      expect(api.lastBody['genre_id'], 'genre-2');
      expect(
        api.lastBody.keys.where((k) => k.startsWith('secondary_')),
        isEmpty,
      );
    });

    test('a genre without a kind sends the no-kind sentinel', () async {
      final recording = await seed(subcategoryId: 'sub-1', serverId: 'srv-1');
      final api = _FakeApiRepo();
      final c = makeContainer(isOnline: true, api: api);

      await notifierOf(c).classify(
        recording,
        const ClassifyResult(genreId: 'genre-2', registerId: 'reg-1'),
      );

      expect(
        api.lastBody,
        containsPair('subcategory_id', kUnclassifiedSubcategoryId),
      );
      expect((await repo.getRecordingById(recordingId))!.subcategoryId, isNull);
    });

    test('preserves the existing register when registerId is null', () async {
      // Unclassified-by-register seed; classifying without a register must NOT
      // wipe the stored one (Value.absent semantics through the typed write).
      final recording = await seed(registerId: 'reg-keep', serverId: 'srv-1');
      final c = makeContainer(api: _FakeApiRepo());

      await notifierOf(c).classify(
        recording,
        const ClassifyResult(genreId: 'genre-2', subcategoryId: 'sub-2'),
      );

      expect(
        (await repo.getRecordingById(recordingId))!.registerId,
        'reg-keep',
      );
    });

    test(
      'triggers the upload queue when offline-saved without a server id',
      () async {
        final recording = await seed(serverId: null);
        final spy = _SyncSpy();
        final c = makeContainer(isOnline: true, syncSpy: spy);

        await notifierOf(c).classify(
          recording,
          const ClassifyResult(genreId: 'genre-2', subcategoryId: 'sub-2'),
        );

        expect(spy.processQueueCalls, 1);
      },
    );

    test(
      'does not trigger the queue when the recording has a server id',
      () async {
        final recording = await seed(serverId: 'srv-1');
        final spy = _SyncSpy();
        final c = makeContainer(isOnline: true, syncSpy: spy);

        await notifierOf(c).classify(
          recording,
          const ClassifyResult(genreId: 'genre-2', subcategoryId: 'sub-2'),
        );

        expect(spy.processQueueCalls, 0);
      },
    );

    // ENG-399: classify gates the server call on having a serverId rather than
    // on uploadStatus, but the offline hole underneath is the same one.
    test('writes locally without trying the server while offline', () async {
      final recording = await seed(
        genreId: 'genre-1',
        uploadStatus: 'verified',
        serverId: 'srv-1',
      );
      final api = _FakeApiRepo();
      final c = makeContainer(api: api);

      final result = await notifierOf(c).classify(
        recording,
        const ClassifyResult(genreId: 'genre-2', subcategoryId: 'sub-2'),
      );

      expect(result, RecordingMutationResult.savedLocallyOnly);
      expect(api.updateCalls, 0);
      expect((await repo.getRecordingById(recordingId))!.genreId, 'genre-2');
    });

    test('keeps the classification when the server is unreachable', () async {
      final recording = await seed(
        genreId: 'genre-1',
        uploadStatus: 'verified',
        serverId: 'srv-1',
      );
      final api = _FakeApiRepo(updateError: Exception('connection failed'));
      final c = makeContainer(isOnline: true, api: api);

      final result = await notifierOf(c).classify(
        recording,
        const ClassifyResult(genreId: 'genre-2', subcategoryId: 'sub-2'),
      );

      expect(result, RecordingMutationResult.savedLocallyOnly);
      expect((await repo.getRecordingById(recordingId))!.genreId, 'genre-2');
    });

    test('returns forbidden and leaves the row untouched on 403', () async {
      final recording = await seed(genreId: 'genre-1', serverId: 'srv-1');
      final api = _FakeApiRepo(updateError: const ForbiddenException());
      final c = makeContainer(isOnline: true, api: api);

      final result = await notifierOf(c).classify(
        recording,
        const ClassifyResult(genreId: 'genre-2', subcategoryId: 'sub-2'),
      );

      expect(result, RecordingMutationResult.forbidden);
      expect((await repo.getRecordingById(recordingId))!.genreId, 'genre-1');
    });

    test(
      'a recording the server does not know yet still saves cleanly offline',
      () async {
        // No serverId: there is nothing to tell the server about, the
        // classification rides along on the eventual upload. That is not a
        // pending edit and must not be reported as one.
        final recording = await seed(serverId: null);
        final api = _FakeApiRepo();
        final c = makeContainer(api: api);

        final result = await notifierOf(c).classify(
          recording,
          const ClassifyResult(genreId: 'genre-2', subcategoryId: 'sub-2'),
        );

        expect(result, RecordingMutationResult.success);
        expect(api.updateCalls, 0);
        expect((await repo.getRecordingById(recordingId))!.genreId, 'genre-2');
      },
    );
  });

  test('a later second classification waits for the one still going, and goes '
      'though the page is left', () async {
    final recording = await seed(uploadStatus: 'verified', serverId: 'srv-1');
    final held = Completer<void>();
    final api = _FakeApiRepo()..holdNext = held;
    final c = makeContainer(isOnline: true, api: api);
    final page = c.listen(recordingDetailProvider(recordingId), (_, _) {});
    Future<RecordingMutationResult> save(String genre) =>
        notifierOf(c).saveSecondary(
          recording,
          SecondaryValues(genreId: genre, registerId: 'sr-1'),
        );

    final saves = [save('older'), save('newer')];
    page.close();
    await pumpEventQueue();
    expect(api.updateCalls, 1);
    held.complete();
    await Future.wait(saves);

    expect(api.lastUpdate['secondaryGenreId'], 'newer');
    expect(
      (await repo.getRecordingById(recordingId))!.secondaryGenreId,
      'newer',
    );
  });

  group('an answer given as the page closes is kept', () {
    Future<void> closeThePageWhileSending(
      ProviderContainer c,
      Completer<void> held,
      Future<RecordingMutationResult> Function() answer,
    ) async {
      final page = c.listen(recordingDetailProvider(recordingId), (_, _) {});
      final saving = answer();
      await pumpEventQueue();
      page.close();
      await pumpEventQueue();
      held.complete();
      expect(await saving, RecordingMutationResult.success);
    }

    test('a classification', () async {
      final recording = await seed(uploadStatus: 'verified', serverId: 'srv-1');
      final held = Completer<void>();
      final api = _FakeApiRepo()..holdNext = held;
      final c = makeContainer(isOnline: true, api: api);

      await closeThePageWhileSending(
        c,
        held,
        () => notifierOf(c).classify(
          recording,
          const ClassifyResult(genreId: 'genre-2', subcategoryId: 'sub-2'),
        ),
      );

      final row = (await repo.getRecordingById(recordingId))!;
      expect((row.genreId, row.subcategoryId), ('genre-2', 'sub-2'));
      expect(api.lastUpdate['genreId'], 'genre-2');
    });

    test('a cleaning mark', () async {
      final recording = await seed(uploadStatus: 'verified', serverId: 'srv-1');
      final held = Completer<void>();
      final api = _FakeApiRepo()..holdNext = held;
      final c = makeContainer(isOnline: true, api: api);

      await closeThePageWhileSending(
        c,
        held,
        () => notifierOf(c).toggleCleaningStatus(recording),
      );
      expect(api.cleaningSent, ['needs_cleaning']);

      expect(
        (await repo.getRecordingById(recordingId))!.cleaningStatus,
        'needs_cleaning',
      );
    });
  });

  group('an edit made while the queue is sending is what the server keeps', () {
    setUp(() {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({});
    });

    const longer = 'a description with enough letters to be kept';
    final storyteller = Storyteller(
      id: 'st-newer',
      projectId: 'proj',
      name: 'Ana',
      sex: StorytellerSex.female,
      externalAcceptanceConfirmed: false,
      createdAt: DateTime.utc(2026, 1, 1),
    );

    Future<void> owe(
      String id,
      LocalRecordingsCompanion older,
      Set<PendingMetadataField> fields,
    ) async {
      await repo.updateRecording(id, older);
      await repo.markMetadataPending(id, fields, editedBy: 'u1');
    }

    Future<LocalRecordingEntity> now() async =>
        (await repo.getRecordingEntityById(recordingId))!;

    final cases =
        <
          (
            String,
            String,
            Object,
            LocalRecordingsCompanion,
            Set<PendingMetadataField>,
            Future<void> Function(
              RecordingDetailNotifier,
              LocalRecordingEntity,
            ),
          )
        >[
          (
            'title',
            'title',
            'Newer',
            const LocalRecordingsCompanion(title: Value('Older')),
            {PendingMetadataField.title},
            (n, r) => n.saveDetails(r, title: 'Newer', description: 'initial'),
          ),
          (
            'description',
            'description',
            longer,
            const LocalRecordingsCompanion(description: Value('older words')),
            {PendingMetadataField.description},
            (n, r) => n.saveDetails(r, title: 'Story', description: longer),
          ),
          (
            'storyteller',
            'storyteller_id',
            'st-newer',
            const LocalRecordingsCompanion(storytellerId: Value('st-older')),
            {PendingMetadataField.storyteller},
            (n, r) => n.setStoryteller(r, storyteller),
          ),
          (
            'genre',
            'genre_id',
            'genre-newer',
            const LocalRecordingsCompanion(genreId: Value('genre-older')),
            {PendingMetadataField.genre},
            (n, r) => n.classify(
              r,
              const ClassifyResult(
                genreId: 'genre-newer',
                subcategoryId: 'sub-1',
              ),
            ),
          ),
          (
            'second classification',
            'secondary_genre_id',
            'sg-newer',
            const LocalRecordingsCompanion(secondaryGenreId: Value('sg-older')),
            {PendingMetadataField.secondary},
            (n, r) => n.saveSecondary(
              r,
              const SecondaryValues(genreId: 'sg-newer', registerId: 'sr-1'),
            ),
          ),
        ];

    for (final (name, key, newer, older, fields, edit) in cases) {
      test(name, () async {
        await seed(uploadStatus: 'verified', serverId: 'srv-1');
        await owe(recordingId, older, fields);
        final held = Completer<void>();
        final api = _FakeApiRepo()..holdNext = held;
        final c = makeContainer(isOnline: true, api: api, engine: drainTo(api));
        await drain(c);
        expect(api.updateCalls, 1);

        final editing = edit(notifierOf(c), await now());
        await pumpEventQueue();
        held.complete();
        await editing;
        await pumpEventQueue();

        expect(api.server['srv-1']![key], newer);
      });
    }

    test('an edit to a recording still waiting in the queue is not '
        'overwritten by the copy the queue read', () async {
      await seed(uploadStatus: 'verified', serverId: 'srv-1');
      await owe(
        recordingId,
        const LocalRecordingsCompanion(title: Value('Older')),
        {PendingMetadataField.title},
      );
      await repo.insertRecording(
        LocalRecordingsCompanion(
          id: const Value('rec-0'),
          projectId: const Value('proj'),
          genreId: const Value('genre-1'),
          userId: const Value('u1'),
          serverId: const Value('srv-0'),
          title: const Value('First in line'),
          durationSeconds: const Value(30),
          fileSizeBytes: const Value(1000),
          format: const Value('m4a'),
          localFilePath: const Value('/audio/rec-0.m4a'),
          uploadStatus: const Value('verified'),
          recordedAt: Value(DateTime.utc(2026, 5, 1)),
          createdAt: Value(DateTime.utc(2000)),
        ),
      );
      await repo.markMetadataPending('rec-0', {
        PendingMetadataField.cleaningStatus,
      }, editedBy: 'u1');
      final held = Completer<void>();
      final api = _FakeApiRepo()..holdNext = held;
      final c = makeContainer(isOnline: true, api: api, engine: drainTo(api));
      await drain(c);
      expect(api.server, isEmpty);

      await notifierOf(
        c,
      ).saveDetails(await now(), title: 'Newer', description: 'initial');
      held.complete();
      await waitUntil(() => api.server.containsKey('srv-0'));
      await pumpEventQueue();

      expect(api.server['srv-1']!['title'], 'Newer');
    });
  });

  group('saveSecondary', () {
    test('clears the secondary classification when values are null', () async {
      final recording = await seed(
        secondaryGenreId: 'sg-1',
        secondaryRegisterId: 'sr-1',
      );
      final c = makeContainer();

      await notifierOf(c).saveSecondary(recording, null);

      final row = (await repo.getRecordingById(recordingId))!;
      expect(row.secondaryGenreId, isNull);
      expect(row.secondaryRegisterId, isNull);
    });

    test(
      'writes the secondary classification when values are provided',
      () async {
        final recording = await seed();
        final c = makeContainer();

        await notifierOf(c).saveSecondary(
          recording,
          const SecondaryValues(genreId: 'sg-2', subcategoryId: 'ss-2'),
        );

        expect(
          (await repo.getRecordingById(recordingId))!.secondaryGenreId,
          'sg-2',
        );
      },
    );

    test('writes locally without trying the server while offline', () async {
      final recording = await seed(uploadStatus: 'verified', serverId: 'srv-1');
      final api = _FakeApiRepo();
      final c = makeContainer(api: api);

      final result = await notifierOf(c).saveSecondary(
        recording,
        const SecondaryValues(genreId: 'sg-2', subcategoryId: 'ss-2'),
      );

      expect(result, RecordingMutationResult.savedLocallyOnly);
      expect(api.updateCalls, 0);
      expect(
        (await repo.getRecordingById(recordingId))!.secondaryGenreId,
        'sg-2',
      );
    });

    test('keeps the secondary when the server is unreachable', () async {
      final recording = await seed(uploadStatus: 'verified', serverId: 'srv-1');
      final api = _FakeApiRepo(updateError: Exception('connection failed'));
      final c = makeContainer(isOnline: true, api: api);

      final result = await notifierOf(c).saveSecondary(
        recording,
        const SecondaryValues(genreId: 'sg-2', subcategoryId: 'ss-2'),
      );

      expect(result, RecordingMutationResult.savedLocallyOnly);
      expect(
        (await repo.getRecordingById(recordingId))!.secondaryGenreId,
        'sg-2',
      );
    });

    test('returns forbidden and leaves the row untouched on 403', () async {
      final recording = await seed(
        secondaryGenreId: 'sg-old',
        serverId: 'srv-1',
      );
      final api = _FakeApiRepo(updateError: const ForbiddenException());
      final c = makeContainer(isOnline: true, api: api);

      final result = await notifierOf(c).saveSecondary(
        recording,
        const SecondaryValues(genreId: 'sg-2', subcategoryId: 'ss-2'),
      );

      expect(result, RecordingMutationResult.forbidden);
      expect(
        (await repo.getRecordingById(recordingId))!.secondaryGenreId,
        'sg-old',
      );
    });
  });

  group('downloadAndCache', () {
    test('caches the downloaded file path', () async {
      final recording = await seed(localFilePath: '');
      final dl = _CacheDownloaderSpy(path: '/cache/got.m4a');
      final c = makeContainer(cacheDownloader: dl);

      await notifierOf(c).downloadAndCache(recording);

      expect(dl.calls, 1);
      expect(
        (await repo.getRecordingById(recordingId))!.localFilePath,
        '/cache/got.m4a',
      );
    });

    test('rethrows and does not cache when the download fails', () async {
      final recording = await seed(localFilePath: '');
      final dl = _CacheDownloaderSpy(error: Exception('boom'));
      final c = makeContainer(cacheDownloader: dl);

      await expectLater(
        notifierOf(c).downloadAndCache(recording),
        throwsA(isA<Exception>()),
      );
      expect((await repo.getRecordingById(recordingId))!.localFilePath, '');
    });
  });

  group('replaceAudio', () {
    late Directory docs;
    late String oldPath;
    late String pickedPath;

    setUp(() {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({});
      docs = Directory.systemTemp.createTempSync('replace_audio_');
      const channel = MethodChannel('plugins.flutter.io/path_provider');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (_) async => docs.path);
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      addTearDown(() => docs.deleteSync(recursive: true));
      Directory('${docs.path}/recordings').createSync();
      oldPath = '${docs.path}/recordings/old.m4a';
      File(oldPath).writeAsBytesSync([1, 2, 3]);
      pickedPath = '${docs.path}/picked.m4a';
      File(pickedPath).writeAsBytesSync([4, 5, 6, 7, 8]);
    });

    List<List<int>> trashedAudio() {
      final trash = Directory('${docs.path}/.trash')..createSync();
      return [
        for (final f in trash.listSync().whereType<File>())
          if (!f.path.endsWith('.json')) f.readAsBytesSync(),
      ];
    }

    Future<LocalRecordingEntity> seedSent() => seed(
      uploadStatus: 'uploaded',
      serverId: 'srv-1',
      localFilePath: oldPath,
    );

    Future<ReplaceAudioOutcome> replace(
      ProviderContainer c,
      LocalRecordingEntity recording, {
      String fileName = 'picked.m4a',
      double seconds = 42.0,
      Future<bool> Function()? confirmForGood,
    }) {
      c.listen(recordingDetailProvider(recordingId), (_, _) {});
      return notifierOf(c).replaceAudio(
        recording,
        sourcePath: pickedPath,
        fileName: fileName,
        durationOf: () async => seconds,
        confirmForGood:
            confirmForGood ?? () async => fail('asked about a replace'),
      );
    }

    test('a recording only on the phone points to the new audio and its old '
        'audio waits in the trash', () async {
      final recording = await seed(localFilePath: oldPath);
      final c = makeContainer();

      final outcome = await replace(c, recording);

      expect(outcome, isA<AudioReplaced>());
      final row = (await repo.getRecordingById(recordingId))!;
      expect(File(row.localFilePath).readAsBytesSync(), [4, 5, 6, 7, 8]);
      expect(row.durationSeconds, 42.0);
      expect(row.fileSizeBytes, 5);
      expect(File(oldPath).existsSync(), isFalse);
      expect(trashedAudio(), [
        [1, 2, 3],
      ]);
    });

    test('«Desfazer» of the last replace while the next one reads its file '
        'leaves the old audio undoable', () async {
      final recording = await seed(localFilePath: oldPath);
      final c = makeContainer();
      final first = await replace(c, recording) as AudioReplaced;
      final afterFirst = localRecordingToEntity(
        (await repo.getRecordingById(recordingId))!,
      );

      final second = await notifierOf(c).replaceAudio(
        afterFirst,
        sourcePath: pickedPath,
        fileName: 'picked.m4a',
        durationOf: () async {
          expect(await notifierOf(c).undoReplaceAudio(first), isTrue);
          return 50.0;
        },
        confirmForGood: () async => fail('asked about a replace'),
      );

      final undoable = second as AudioReplaced;
      expect(undoable.oldPath, oldPath);
      expect(File(undoable.trashedPath!).readAsBytesSync(), [1, 2, 3]);
    });

    test('«Desfazer» of the last replace while the next one copies its file '
        'waits for it, and then changes nothing', () async {
      final recording = await seed(localFilePath: oldPath);
      late Future<bool> undone;
      late AudioReplaced first;
      late ProviderContainer c;
      var copies = 0;
      c = makeContainer(
        importer:
            ({
              required sourcePath,
              required fileName,
              required oldPath,
              required recordingId,
              required format,
            }) {
              if (++copies == 2) undone = notifierOf(c).undoReplaceAudio(first);
              return importRecordingFile(
                sourcePath: sourcePath,
                fileName: fileName,
                oldPath: oldPath,
                recordingId: recordingId,
                format: format,
              );
            },
      );
      first = await replace(c, recording) as AudioReplaced;
      final second = await replace(c, recording) as AudioReplaced;

      expect(await undone, isFalse);
      final row = (await repo.getRecordingById(recordingId))!;
      expect(row.localFilePath, second.newPath);
      expect(File(first.trashedPath!).readAsBytesSync(), [1, 2, 3]);
    });

    test(
      '«Desfazer» of an earlier replace after a later one changes nothing',
      () async {
        final recording = await seed(localFilePath: oldPath);
        final c = makeContainer();
        final first = await replace(c, recording) as AudioReplaced;
        final second = await replace(c, recording) as AudioReplaced;

        expect(await notifierOf(c).undoReplaceAudio(first), isFalse);
        final row = (await repo.getRecordingById(recordingId))!;
        expect(row.localFilePath, second.newPath);
      },
    );

    test('undone, the row points again to the old audio and the new one is '
        'gone', () async {
      final recording = await seed(localFilePath: oldPath);
      final c = makeContainer();
      final replaced = await replace(c, recording) as AudioReplaced;
      final newPath = (await repo.getRecordingById(recordingId))!.localFilePath;

      final undone = await notifierOf(c).undoReplaceAudio(replaced);

      expect(undone, isTrue);
      final row = (await repo.getRecordingById(recordingId))!;
      expect(File(row.localFilePath).readAsBytesSync(), [1, 2, 3]);
      expect(row.durationSeconds, 30);
      expect(row.fileSizeBytes, 1000);
      expect(File(newPath).existsSync(), isFalse);
    });

    test('a sent recording sends the new audio, and undone sends the old '
        'audio back', () async {
      final recording = await seedSent();
      final api = _FakeApiRepo();
      final c = makeContainer(api: api);

      final replaced = await replace(c, recording, seconds: 7.0);
      await drainTo(api).processQueue();

      expect(api.lastUpdate['durationSeconds'], 7.0);
      expect(api.lastUpdate['fileSizeBytes'], 5);
      expect(
        [for (final r in await repo.getPendingMetadataSyncsOf('u1')) r.id],
        [recordingId],
      );

      final undone = await notifierOf(
        c,
      ).undoReplaceAudio(replaced as AudioReplaced);
      await drainTo(api).processQueue();

      expect(undone, isTrue);
      final row = (await repo.getRecordingById(recordingId))!;
      expect(File(row.localFilePath).readAsBytesSync(), [1, 2, 3]);
      expect(api.lastUpdate['durationSeconds'], 30);
      expect(api.lastUpdate['fileSizeBytes'], 1000);
      expect(
        [for (final r in await repo.getPendingMetadataSyncsOf('u1')) r.id],
        [recordingId],
      );
    });

    test('a recording with no row on the phone is refused and leaves no '
        'copy', () async {
      final recording = await seed(localFilePath: '');
      await repo.deleteRecording(recordingId);
      final c = makeContainer();

      final outcome = await replace(c, recording);

      expect((outcome as AudioRefused).reason, AudioRefusal.failed);
      expect(
        [
          for (final f in Directory('${docs.path}/recordings').listSync())
            f.path,
        ],
        [oldPath],
      );
    });

    test('undone while the new audio is still going up, the server ends '
        'with the old audio', () async {
      final recording = await seed(
        uploadStatus: 'uploaded',
        serverId: 'srv-1',
        localFilePath: oldPath,
        fileSizeBytes: 3,
      );
      var serverSize = 3;
      final gate = Completer<void>();
      final up = _HeldDownloader()..hold = gate;
      final client = AuthenticatedClient(
        storage: _Token(),
        client: MockClient((request) async {
          final path = request.url.path;
          if (request.method == 'PATCH') {
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            serverSize = body['file_size_bytes'] as int? ?? serverSize;
            return http.Response(jsonEncode({'id': 'srv-1'}), 200);
          }
          if (path.endsWith('/confirm-upload')) {
            return File(up.puts.last).lengthSync() == serverSize
                ? http.Response(jsonEncode({'gcs_url': 'gs://b'}), 200)
                : http.Response('size mismatch', 400);
          }
          return http.Response(
            jsonEncode({
              'upload_url': 'https://storage.googleapis.com/t',
              'content_type': 'audio/mp4',
            }),
            200,
          );
        }),
      );
      final api = apiRepoFor(client);
      final engine = SyncEngineImpl(
        recordingRepo: repo,
        storytellerRepo: LocalStorytellerRepository(db),
        connectivity: _Wifi(),
        client: client,
        recordingApi: api,
        signedInUserId: () => 'u1',
        uploadDownloader: up,
      );
      final c = makeContainer(isOnline: true, api: api, engine: engine);
      final passesEnded = <DateTime>[];
      c.listen(syncNotifierProvider, (before, now) {
        if (now.lastSyncAt != before?.lastSyncAt) {
          passesEnded.add(DateTime.now());
        }
      });
      await drain(c);

      final replaced = await replace(c, recording) as AudioReplaced;
      await waitUntil(() => up.puts.isNotEmpty);
      final undone = notifierOf(c).undoReplaceAudio(replaced);
      await Future<void>.delayed(const Duration(milliseconds: 200));
      gate.complete();
      expect(await undone, isTrue);
      await waitUntil(() {
        final sentA = up.puts.lastIndexOf(oldPath);
        return sentA >= 0 &&
            passesEnded.any((end) => end.isAfter(up.putAt[sentA]));
      });

      expect(up.puts.last, oldPath);
      expect(serverSize, 3);
      final row = (await repo.getRecordingById(recordingId))!;
      expect((row.localFilePath, row.uploadStatus), (oldPath, 'uploaded'));
    });

    test(
      'a recording whose stored path went stale can still be undone',
      () async {
        final recording = await seed(
          localFilePath: '/gone/Documents/recordings/old.m4a',
        );
        final c = makeContainer();
        final replaced = await replace(c, recording) as AudioReplaced;

        expect(await notifierOf(c).undoReplaceAudio(replaced), isTrue);
        final row = (await repo.getRecordingById(recordingId))!;
        expect(File(row.localFilePath).readAsBytesSync(), [1, 2, 3]);
      },
    );

    test('undone after the recording was deleted, the old audio stays in '
        'the trash', () async {
      final recording = await seed(localFilePath: oldPath);
      final c = makeContainer();
      final replaced = await replace(c, recording) as AudioReplaced;
      await repo.deleteRecording(recordingId);

      expect(await notifierOf(c).undoReplaceAudio(replaced), isFalse);
      expect(File(oldPath).existsSync(), isFalse);
      expect(trashedAudio(), [
        [1, 2, 3],
      ]);
    });

    test('undone when the new file cannot go to the trash, the page shows '
        'the old audio', () async {
      final recording = await seed(localFilePath: oldPath);
      final c = makeContainer();
      final replaced =
          await replace(c, recording, fileName: '${'x' * 231}.m4a')
              as AudioReplaced;

      expect(await notifierOf(c).undoReplaceAudio(replaced), isTrue);
      expect(stateOf(c).recording?.localFilePath, oldPath);
      expect(File(oldPath).readAsBytesSync(), [1, 2, 3]);
    });

    test(
      'a sent recording whose old audio is on the phone can be undone',
      () async {
        await seedSent();
        final c = makeContainer();

        expect(await notifierOf(c).replaceCannotBeUndone(recordingId), isFalse);
      },
    );

    test(
      'a sent recording whose old audio left the phone cannot be undone',
      () async {
        await seedSent();
        File(oldPath).deleteSync();
        final c = makeContainer();

        expect(await notifierOf(c).replaceCannotBeUndone(recordingId), isTrue);
      },
    );

    test('a recording only on the phone whose file is lost has nothing to '
        'lose', () async {
      await seed(localFilePath: oldPath);
      File(oldPath).deleteSync();
      final c = makeContainer();

      expect(await notifierOf(c).replaceCannotBeUndone(recordingId), isFalse);
    });

    Future<LocalRecordingEntity> sentWhilePicking() async {
      final recording = await seed(
        uploadStatus: 'uploading',
        serverId: 'srv-1',
        localFilePath: oldPath,
      );
      await repo.updateRecording(
        recordingId,
        const LocalRecordingsCompanion(uploadStatus: Value('uploaded')),
      );
      File(oldPath).deleteSync();
      return recording;
    }

    test('a recording sent and cleared while the file was picked asks first, '
        'and «Cancelar» changes nothing', () async {
      final recording = await sentWhilePicking();
      final c = makeContainer();

      final outcome = await replace(
        c,
        recording,
        confirmForGood: () async => false,
      );

      expect((outcome as AudioRefused).reason, AudioRefusal.declined);
      expect(
        (await repo.getRecordingById(recordingId))!.localFilePath,
        oldPath,
      );
      expect(Directory('${docs.path}/recordings').listSync(), isEmpty);
      expect(await repo.getPendingMetadataSyncsOf('u1'), isEmpty);
    });

    test('a recording sent and cleared while the file was picked is replaced '
        'for good once confirmed', () async {
      final recording = await sentWhilePicking();
      final c = makeContainer();
      var asked = 0;

      final outcome = await replace(
        c,
        recording,
        confirmForGood: () async => ++asked > 0,
      );

      expect(asked, 1);
      expect((outcome as AudioReplaced).trashedPath, isNull);
      expect(
        [for (final r in await repo.getPendingMetadataSyncsOf('u1')) r.id],
        [recordingId],
      );
    });

    test('a recording sent and cleared while the new file is read asks '
        'before it is replaced, and «Cancelar» leaves no copy', () async {
      final recording = await seed(
        uploadStatus: 'uploading',
        serverId: 'srv-1',
        localFilePath: oldPath,
      );
      final c = makeContainer();
      c.listen(recordingDetailProvider(recordingId), (_, _) {});
      var asked = 0;

      final outcome = await notifierOf(c).replaceAudio(
        recording,
        sourcePath: pickedPath,
        fileName: 'picked.m4a',
        durationOf: () async {
          await repo.updateRecording(
            recordingId,
            const LocalRecordingsCompanion(uploadStatus: Value('uploaded')),
          );
          File(oldPath).deleteSync();
          return 42.0;
        },
        confirmForGood: () async {
          asked++;
          return false;
        },
      );

      expect(
        (asked, (outcome as AudioRefused).reason),
        (1, AudioRefusal.declined),
      );
      expect(
        (await repo.getRecordingById(recordingId))!.localFilePath,
        oldPath,
      );
      expect(Directory('${docs.path}/recordings').listSync(), isEmpty);
      expect(await repo.getPendingMetadataSyncsOf('u1'), isEmpty);
    });

    test('a recording sent and cleared while the new file is copied asks '
        'before it is replaced', () async {
      final recording = await seed(
        uploadStatus: 'uploading',
        serverId: 'srv-1',
        localFilePath: oldPath,
      );
      final c = makeContainer(
        importer:
            ({
              required sourcePath,
              required fileName,
              required oldPath,
              required recordingId,
              required format,
            }) async {
              await repo.updateRecording(
                recordingId,
                const LocalRecordingsCompanion(uploadStatus: Value('uploaded')),
              );
              File(oldPath!).deleteSync();
              return importRecordingFile(
                sourcePath: sourcePath,
                fileName: fileName,
                oldPath: oldPath,
                recordingId: recordingId,
                format: format,
              );
            },
      );
      c.listen(recordingDetailProvider(recordingId), (_, _) {});
      var asked = 0;

      final outcome = await notifierOf(c).replaceAudio(
        recording,
        sourcePath: pickedPath,
        fileName: 'picked.m4a',
        durationOf: () async => 42.0,
        confirmForGood: () async {
          asked++;
          return false;
        },
      );

      expect(
        (asked, (outcome as AudioRefused).reason),
        (1, AudioRefusal.declined),
      );
      expect(Directory('${docs.path}/recordings').listSync(), isEmpty);
    });

    test('a file of another format changes nothing', () async {
      final recording = await seed(localFilePath: oldPath);
      final c = makeContainer();

      final outcome = await replace(c, recording, fileName: 'picked.wav');

      expect(outcome, isA<AudioRefused>());
      expect((outcome as AudioRefused).reason, AudioRefusal.otherFormat);
      final row = (await repo.getRecordingById(recordingId))!;
      expect(row.localFilePath, oldPath);
      expect(row.durationSeconds, 30);
      expect(row.fileSizeBytes, 1000);
      expect(File(oldPath).readAsBytesSync(), [1, 2, 3]);
      expect(trashedAudio(), isEmpty);
      expect(
        [
          for (final f in Directory('${docs.path}/recordings').listSync())
            f.path,
        ],
        [oldPath],
      );
    });
  });

  group('a save from the details sheet sends every field still owed', () {
    const longer = 'Uma história contada à beira do rio, de manhã.';

    Future<LocalRecordingEntity> seedOwing({
      String status = MetadataSyncStatus.failedExhausted,
      Set<PendingMetadataField> owed = const {
        PendingMetadataField.genre,
        PendingMetadataField.description,
      },
    }) async {
      await seed(serverId: 'srv-1', uploadStatus: 'uploaded');
      await repo.updateRecording(
        recordingId,
        LocalRecordingsCompanion(
          pendingMetadataJson: Value(encodePendingMetadataFields(owed)),
          metadataSyncStatus: Value(status),
        ),
      );
      return localRecordingToEntity(
        (await repo.getRecordingById(recordingId))!,
      );
    }

    Future<LocalRecordingEntity> stored() async =>
        localRecordingToEntity((await repo.getRecordingById(recordingId))!);

    test('changing only the description sends the genre too, and the reason '
        'leaves', () async {
      final api = _FakeApiRepo();
      final c = makeContainer(isOnline: true, api: api);
      final recording = await seedOwing();

      await notifierOf(
        c,
      ).saveDetails(recording, title: 'Story', description: longer);

      expect(api.lastUpdate['genreId'], 'genre-1');
      expect(recordingNeeds(await stored()), isEmpty);
    });

    test('changing nothing sends every field still owed, and the reason '
        'leaves', () async {
      final api = _FakeApiRepo();
      final c = makeContainer(isOnline: true, api: api);
      final recording = await seedOwing();

      await notifierOf(
        c,
      ).saveDetails(recording, title: 'Story', description: 'initial');

      expect(api.updateCalls, 1);
      expect(
        (api.lastUpdate['genreId'], api.lastUpdate['description']),
        ('genre-1', 'initial'),
      );
      expect((await stored()).metadataSyncStatus, MetadataSyncStatus.synced);
      expect(recordingNeeds(await stored()), isEmpty);
    });

    for (final (refusal, reason, answer) in [
      (
        const ConflictException() as Object,
        RecordingNeed.nameTaken,
        RecordingMutationResult.titleConflict,
      ),
      (
        const ForbiddenException(),
        RecordingNeed.detailsForbidden,
        RecordingMutationResult.forbidden,
      ),
    ]) {
      test(
        'a ${refusal.runtimeType} keeps the reason, as the server said',
        () async {
          final api = _FakeApiRepo(updateError: refusal);
          final c = makeContainer(isOnline: true, api: api);
          final recording = await seedOwing();

          final result = await notifierOf(
            c,
          ).saveDetails(recording, title: 'Story', description: 'initial');

          expect(result, answer);
          expect(recordingNeeds(await stored()), [reason]);
        },
      );
    }

    test('a server that does not take it keeps the reason', () async {
      final api = _FakeApiRepo(updateResult: false);
      final c = makeContainer(isOnline: true, api: api);
      final recording = await seedOwing();

      final result = await notifierOf(
        c,
      ).saveDetails(recording, title: 'Story', description: 'initial');

      expect(result, RecordingMutationResult.failed);
      expect(recordingNeeds(await stored()), [RecordingNeed.detailsNotSent]);
    });

    test('a rejected change is not hidden by an owed field left on the '
        'device', () async {
      final api = _FakeApiRepo(
        updateResult: false,
        laterError: const NetworkException(),
      );
      final c = makeContainer(isOnline: true, api: api);
      final recording = await seedOwing(owed: {PendingMetadataField.genre});

      final result = await notifierOf(
        c,
      ).saveDetails(recording, title: 'A New Title', description: 'initial');

      expect(result, RecordingMutationResult.failed);
      expect(api.updateCalls, 2);
    });

    Future<void> expectOwedForTheQueue() async {
      final row = (await repo.getRecordingById(recordingId))!;
      expect(row.metadataSyncStatus, MetadataSyncStatus.pending);
      expect(decodePendingMetadataFields(row.pendingMetadataJson), {
        PendingMetadataField.genre,
        PendingMetadataField.description,
      });
    }

    for (final (name, error) in [
      ('does not get through', const NetworkException() as Object),
      (
        'meets a session the server did not accept',
        const UnauthorizedException(),
      ),
    ]) {
      test('a send that $name leaves the fields owed for the queue, with a '
          'fresh budget', () async {
        final api = _FakeApiRepo(updateError: error);
        final c = makeContainer(isOnline: true, api: api);
        final recording = await seedOwing();

        final result = await notifierOf(
          c,
        ).saveDetails(recording, title: 'Story', description: 'initial');

        expect(result, RecordingMutationResult.savedLocallyOnly);
        await expectOwedForTheQueue();
      });
    }

    test(
      'offline, a save that changes nothing queues every field still owed',
      () async {
        final api = _FakeApiRepo();
        final c = makeContainer(api: api);
        final recording = await seedOwing();

        final result = await notifierOf(
          c,
        ).saveDetails(recording, title: 'Story', description: 'initial');

        expect(result, RecordingMutationResult.savedLocallyOnly);
        expect(api.updateCalls, 0);
        await expectOwedForTheQueue();
        expect(recordingNeeds(await stored()), isEmpty);
      },
    );

    test('nothing owed and nothing changed sends nothing', () async {
      final api = _FakeApiRepo();
      final c = makeContainer(isOnline: true, api: api);
      final recording = await seed(serverId: 'srv-1', uploadStatus: 'uploaded');

      await notifierOf(
        c,
      ).saveDetails(recording, title: 'Story', description: 'initial');

      expect(api.updateCalls, 0);
    });
  });

  group('a save from the details sheet with a new storyteller', () {
    final ana = Storyteller(
      id: 'st-9',
      projectId: 'proj',
      name: 'Ana',
      sex: StorytellerSex.female,
      externalAcceptanceConfirmed: false,
      createdAt: DateTime.utc(2026, 1, 1),
    );

    Future<RecordingMutationResult> save(
      ProviderContainer c,
      LocalRecordingEntity recording, {
      String title = 'Story',
    }) => notifierOf(c).saveDetails(
      recording,
      title: title,
      description: 'initial',
      storyteller: ana,
    );

    Future<LocalRecording> row() async =>
        (await repo.getRecordingById(recordingId))!;

    for (final (online, answer) in [
      (true, RecordingMutationResult.success),
      (false, RecordingMutationResult.savedLocallyOnly),
    ]) {
      test('writes it to the row, online: $online', () async {
        final recording = await seed(
          serverId: 'srv-1',
          uploadStatus: 'uploaded',
        );
        final api = _FakeApiRepo();
        final c = makeContainer(isOnline: online, api: api);

        expect(await save(c, recording), answer);
        expect((await row()).storytellerId, 'st-9');
        expect(api.updateCalls, online ? 1 : 0);
        expect(api.lastUpdate['storytellerId'], online ? 'st-9' : null);
        expect(
          decodePendingMetadataFields((await row()).pendingMetadataJson),
          online ? isEmpty : {PendingMetadataField.storyteller},
        );
      });
    }

    for (final (error, answer) in [
      (
        const ConflictException() as Object,
        RecordingMutationResult.titleConflict,
      ),
      (const ForbiddenException(), RecordingMutationResult.forbidden),
    ]) {
      test('a name refused with ${error.runtimeType} writes nothing', () async {
        final recording = await seed(
          serverId: 'srv-1',
          uploadStatus: 'uploaded',
        );
        final api = _FakeApiRepo(updateError: error);
        final c = makeContainer(isOnline: true, api: api);

        expect(await save(c, recording, title: 'Taken'), answer);
        expect(api.updateCalls, 1);
        expect((await row()).title, 'Story');
        expect((await row()).storytellerId, isNull);
      });
    }

    for (final (title, description) in [
      ('A New Title', 'initial'),
      ('Story', 'a new note'),
    ]) {
      test('a rejected "$title" / "$description" is reported, and kept on '
          'the device', () async {
        final recording = await seed(
          serverId: 'srv-1',
          uploadStatus: 'uploaded',
        );
        final api = _FakeApiRepo(updateResult: false);
        final c = makeContainer(isOnline: true, api: api);

        final result = await notifierOf(
          c,
        ).saveDetails(recording, title: title, description: description);

        expect(result, RecordingMutationResult.failed);
        expect(
          ((await row()).title, (await row()).description),
          (title, description),
        );
      });
    }

    test('a server that does not take it is reported', () async {
      final recording = await seed(serverId: 'srv-1', uploadStatus: 'uploaded');
      final api = _FakeApiRepo(updateResult: false);
      final c = makeContainer(isOnline: true, api: api);

      expect(await save(c, recording), RecordingMutationResult.failed);
      expect((await row()).storytellerId, isNull);
    });

    test('and a new description are on the row before a taken name goes back '
        'to the queue', () async {
      final recording = await seed(uploadStatus: 'failed_conflict');
      final spy = _SyncSpy();
      final c = makeContainer(isOnline: true, syncSpy: spy);

      await notifierOf(c).saveDetails(
        recording,
        title: 'A Free Name',
        description: 'a new note',
        storyteller: ana,
      );

      expect(
        (spy.storytellerWhenRetried, spy.descriptionWhenRetried),
        ('st-9', 'a new note'),
      );
      expect(spy.resetAndRetryCalls, 1);
    });
  });

  for (final (after, answer) in [
    ('failed_conflict', RecordingMutationResult.titleConflict),
    ('uploaded', RecordingMutationResult.success),
    ('failed', RecordingMutationResult.success),
  ]) {
    test('a never-sent recording renamed after a taken name, sent back as '
        '$after, answers ${answer.name}', () async {
      final recording = await seed(uploadStatus: 'failed_conflict');
      final spy = _SyncSpy()..statusAfterRetry = after;
      final c = makeContainer(isOnline: true, syncSpy: spy);

      final result = await notifierOf(
        c,
      ).saveDetails(recording, title: 'Also Taken', description: 'initial');

      expect(result, answer);
      expect((await repo.getRecordingById(recordingId))!.title, 'Also Taken');
    });
  }

  for (final answer in ['uploaded', 'failed_conflict']) {
    test('a stopped recording renamed while the queue is busy waits, goes in '
        'the next pass and ends $answer', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({});
      final recording = await seed(uploadStatus: 'failed_conflict');
      final engine = _BusyEngine(repo, answer);
      final c = makeContainer(engine: engine);
      final sync = c.read(syncNotifierProvider.notifier);
      await pumpEventQueue();
      final busy = sync.processQueue();
      await pumpEventQueue();

      final result = await notifierOf(
        c,
      ).saveDetails(recording, title: 'A Free Name', description: 'initial');

      expect(result, RecordingMutationResult.success);
      expect((await repo.getRecordingById(recordingId))!.uploadStatus, 'local');
      engine.firstPass.complete();
      await busy;
      expect(engine.passes, [
        <String>[],
        [recordingId],
      ]);
      expect((await repo.getRecordingById(recordingId))!.uploadStatus, answer);
    });
  }

  group('saving a parked recording never waits for its audio', () {
    Future<(RecordingMutationResult, _AnsweringEngine)> saveWith(
      String parked,
      String status, {
      bool answers = true,
      String title = 'A Free Name',
      String description = 'a long enough new description',
    }) async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({});
      final recording = await seed(uploadStatus: parked);
      final engine = _AnsweringEngine(repo, status, answers: answers);
      final c = makeContainer(engine: engine);
      await pumpEventQueue();
      final result = await notifierOf(
        c,
      ).saveDetails(recording, title: title, description: description);
      return (result, engine);
    }

    test(
      'a description saved answers success while the audio still goes',
      () async {
        final (result, engine) = await saveWith(
          'failed_description',
          'uploading',
          title: 'Story',
        );

        expect(result, RecordingMutationResult.success);
        expect(engine.audio.isCompleted, isFalse);
        expect(
          (await repo.getRecordingById(recordingId))!.uploadStatus,
          'uploading',
        );
      },
    );

    test(
      'a name the server took answers success while the audio still goes',
      () async {
        final (result, engine) = await saveWith('failed_conflict', 'uploading');

        expect(result, RecordingMutationResult.success);
        expect(engine.audio.isCompleted, isFalse);
      },
    );

    test('a name still taken is told, without any audio', () async {
      final (result, _) = await saveWith('failed_conflict', 'failed_conflict');

      expect(result, RecordingMutationResult.titleConflict);
    });

    test(
      'no answer about the name keeps the details and shows the send',
      () async {
        final (result, _) = await saveWith(
          'failed_conflict',
          'failed',
          answers: false,
        );

        expect(result, RecordingMutationResult.success);
        final row = (await repo.getRecordingById(recordingId))!;
        expect((row.title, row.uploadStatus), ('A Free Name', 'failed'));
      },
    );
  });

  test('saving the name already refused, not retyped, saves the rest and sends '
      'nothing', () async {
    final recording = await seed(uploadStatus: 'failed_conflict');
    final spy = _SyncSpy()..statusAfterRetry = 'failed_conflict';
    final c = makeContainer(isOnline: true, syncSpy: spy);

    final result = await notifierOf(
      c,
    ).saveDetails(recording, title: 'Story', description: 'a new note');

    expect(result, RecordingMutationResult.success);
    expect(
      (await repo.getRecordingById(recordingId))!.description,
      'a new note',
    );
    expect(spy.resetAndRetryCalls, 0);
  });

  test('typing the refused name back writes it and sends it again', () async {
    final recording = await seed(uploadStatus: 'failed_conflict');
    final spy = _SyncSpy()..statusAfterRetry = 'failed_conflict';
    final c = makeContainer(isOnline: true, syncSpy: spy);
    final tried = <PendingMetadataField>{};
    Future<RecordingMutationResult> rename(String title) =>
        notifierOf(c).saveDetails(
          recording,
          title: title,
          description: 'initial',
          tried: tried,
        );
    await rename('Also Taken');

    final result = await rename('Story');

    expect(result, RecordingMutationResult.titleConflict);
    expect((await repo.getRecordingById(recordingId))!.title, 'Story');
    expect(spy.resetAndRetryCalls, 2);
  });

  test(
    'typing the old description back after a rejected one sends it',
    () async {
      final recording = await seed(serverId: 'srv-1', uploadStatus: 'uploaded');
      final api = _FakeApiRepo(updateResult: false);
      final c = makeContainer(isOnline: true, api: api);
      final tried = <PendingMetadataField>{};
      Future<RecordingMutationResult> describe(String description) =>
          notifierOf(c).saveDetails(
            recording,
            title: 'Story',
            description: description,
            tried: tried,
          );
      await describe('a new note');
      api.updateResult = true;

      final result = await describe('initial');

      expect(result, RecordingMutationResult.success);
      expect(api.lastUpdate['description'], 'initial');
      expect(
        (await repo.getRecordingById(recordingId))!.description,
        'initial',
      );
    },
  );

  for (final (name, title, description, storytellerId) in [
    ('name', 'A New Title', 'initial', null),
    ('description', 'Story', 'a new note', null),
    ('storyteller', 'Story', 'initial', 'st-9'),
  ]) {
    test('offline, a new $name on a recording opened by its server id is kept '
        'on the device', () async {
      await seed(serverId: 'srv-1', uploadStatus: 'uploaded');
      final c = makeContainer(isOnline: false);
      final opened = recordingDetailProvider('srv-1');
      addTearDown(c.listen(opened, (_, _) {}).close);
      await c.read(opened.notifier).load();

      final result = await c
          .read(opened.notifier)
          .saveDetails(
            c.read(opened).recording!,
            title: title,
            description: description,
            storyteller: storytellerId == null
                ? null
                : Storyteller(
                    id: storytellerId,
                    projectId: 'proj',
                    name: 'Ana',
                    sex: StorytellerSex.female,
                    externalAcceptanceConfirmed: false,
                    createdAt: DateTime.utc(2026, 1, 1),
                  ),
          );

      expect(result, RecordingMutationResult.savedLocallyOnly);
      final row = (await repo.getRecordingById(recordingId))!;
      expect(
        (row.title, row.description, row.storytellerId),
        (title, description, storytellerId),
      );
    });
  }

  test(
    'a name the queue changed under the sheet is not written back',
    () async {
      await seed();
      await repo.updateRecording(
        recordingId,
        const LocalRecordingsCompanion(automaticTitle: Value('Story')),
      );
      final opened = localRecordingToEntity(
        (await repo.getRecordingById(recordingId))!,
      );
      await repo.renameAutomaticTitle(recordingId, 'Story 2');
      final c = makeContainer();

      await notifierOf(
        c,
      ).saveDetails(opened, title: 'Story', description: 'a new note');

      expect((await repo.getRecordingById(recordingId))!.title, 'Story 2');
    },
  );

  for (final (name, picks, written) in [
    ('the storyteller it already has is not written', ['st-1'], <String>[]),
    (
      'picking the opening storyteller back is written',
      ['st-9', 'st-1'],
      ['st-9', 'st-1'],
    ),
  ]) {
    test(name, () async {
      final recording = await seed(
        serverId: 'srv-1',
        uploadStatus: 'uploaded',
        storytellerId: 'st-1',
      );
      final api = _FakeApiRepo();
      final c = makeContainer(isOnline: true, api: api);
      final tried = <PendingMetadataField>{};
      final sent = <Object?>[];

      for (final id in picks) {
        final calls = api.updateCalls;
        await notifierOf(c).saveDetails(
          recording,
          title: 'Story',
          description: 'initial',
          storyteller: Storyteller(
            id: id,
            projectId: 'proj',
            name: 'Ana',
            sex: StorytellerSex.female,
            externalAcceptanceConfirmed: false,
            createdAt: DateTime.utc(2026, 1, 1),
          ),
          tried: tried,
        );
        if (api.updateCalls > calls) sent.add(api.lastUpdate['storytellerId']);
      }

      expect(sent, written);
    });
  }

  group('a recording only on the server', () {
    final server = ServerRecording(
      id: 'srv-1',
      projectId: 'proj',
      genreId: 'genre-1',
      subcategoryId: 'sub-1',
      registerId: 'reg-1',
      title: 'Story',
      description: 'initial',
      durationSeconds: 30,
      fileSizeBytes: 1000,
      format: 'm4a',
      gcsUrl: 'https://gcs/in.m4a',
      uploadStatus: 'uploaded',
      cleaningStatus: 'none',
      userId: 'u1',
      recordedAt: DateTime.utc(2026, 5, 1),
    );
    final ana = Storyteller(
      id: 'st-9',
      projectId: 'proj',
      name: 'Ana',
      sex: StorytellerSex.female,
      externalAcceptanceConfirmed: false,
      createdAt: DateTime.utc(2026, 1, 1),
    );

    for (final (name, title, description, storyteller) in [
      ('name', 'A New Title', 'initial', null),
      ('description', 'Story', 'a new note', null),
      ('storyteller', 'Story', 'initial', ana),
    ]) {
      test('out of reach, a new $name fails and the page keeps it', () async {
        final api = _FakeApiRepo(getRecordingResult: server);
        final list = _ListSpy();
        final c = makeContainer(isOnline: true, api: api, listSpy: list);
        addTearDown(
          c.listen(recordingDetailProvider(recordingId), (_, _) {}).close,
        );
        await notifierOf(c).load();
        api
          ..updateError = const NetworkException()
          ..getRecordingResult = null
          ..getRecordingError = const NetworkException();

        final result = await notifierOf(c).saveDetails(
          stateOf(c).recording!,
          title: title,
          description: description,
          storyteller: storyteller,
        );

        expect(result, RecordingMutationResult.failed);
        expect(stateOf(c).recording?.title, 'Story');
        expect(list.patchedTitle, isNull);
      });

      test('offline, a new $name fails and writes nothing', () async {
        final api = _FakeApiRepo();
        final c = makeContainer(api: api);

        final result = await notifierOf(c).saveDetails(
          serverRecordingToEntity(server),
          title: title,
          description: description,
          storyteller: storyteller,
        );

        expect(result, RecordingMutationResult.failed);
        expect(api.updateCalls, 0);
        expect(await repo.getRecordingById(recordingId), isNull);
      });
    }

    test('offline, a classification fails and writes nothing', () async {
      final c = makeContainer(api: _FakeApiRepo());

      final result = await notifierOf(c).classify(
        serverRecordingToEntity(server),
        const ClassifyResult(genreId: 'genre-2', registerId: 'reg-1'),
      );

      expect(result, RecordingMutationResult.failed);
      expect(await repo.getRecordingById(recordingId), isNull);
    });

    const moved = ClassifyResult(genreId: 'genre-2', registerId: 'reg-1');

    test('out of reach, a changed classification fails and the page keeps '
        'it', () async {
      final api = _FakeApiRepo(getRecordingResult: server);
      final c = makeContainer(isOnline: true, api: api);
      addTearDown(
        c.listen(recordingDetailProvider(recordingId), (_, _) {}).close,
      );
      await notifierOf(c).load();
      api
        ..updateError = const NetworkException()
        ..getRecordingResult = null
        ..getRecordingError = const NetworkException();

      final result = await notifierOf(
        c,
      ).saveClassification(moved, reclassify: true);

      expect(result, RecordingMutationResult.failed);
      expect(stateOf(c).recording?.genreId, 'genre-1');
    });

    test('in reach, a changed classification is saved', () async {
      final api = _FakeApiRepo(getRecordingResult: server);
      final c = makeContainer(isOnline: true, api: api);
      addTearDown(
        c.listen(recordingDetailProvider(recordingId), (_, _) {}).close,
      );
      await notifierOf(c).load();

      final result = await notifierOf(
        c,
      ).saveClassification(moved, reclassify: true);

      expect(result, RecordingMutationResult.success);
      expect(api.lastUpdate['genreId'], 'genre-2');
    });

    test('a name the server took stays on the page when the description does '
        'not get there', () async {
      final api = _FakeApiRepo(
        getRecordingResult: server,
        laterError: const NetworkException(),
      );
      final c = makeContainer(isOnline: true, api: api);
      addTearDown(
        c.listen(recordingDetailProvider(recordingId), (_, _) {}).close,
      );
      await notifierOf(c).load();

      final result = await notifierOf(c).saveDetails(
        stateOf(c).recording!,
        title: 'A New Title',
        description: 'a new note',
      );

      expect(result, RecordingMutationResult.failed);
      expect(stateOf(c).recording?.title, 'A New Title');
    });
  });
}
