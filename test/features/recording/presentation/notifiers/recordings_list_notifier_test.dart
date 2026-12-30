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
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/errors/app_exception.dart';
import 'package:oral_collector/core/network/authenticated_client.dart';
import 'package:oral_collector/core/observability/error_reporter.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_notifier.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_state.dart';
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/data/repositories/local_recording_repository.dart';
import 'package:oral_collector/features/recording/data/repositories/recording_api_repository_impl.dart';
import 'package:oral_collector/features/recording/domain/entities/local_recording_entity.dart';
import 'package:oral_collector/features/recording/domain/entities/pending_metadata_field.dart';
import 'package:oral_collector/features/recording/domain/entities/recording_filter.dart';
import 'package:oral_collector/features/recording/domain/entities/server_recording.dart';
import 'package:oral_collector/features/recording/domain/repositories/recording_api_repository.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recordings_list_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recordings_list_state.dart';
import 'package:oral_collector/features/storyteller/data/repositories/local_storyteller_repository.dart';
import 'package:oral_collector/features/sync/data/providers.dart';
import 'package:oral_collector/features/sync/data/repositories/sync_engine.dart';
import 'package:oral_collector/features/sync/domain/repositories/connectivity_service.dart';
import 'package:oral_collector/features/sync/domain/repositories/sync_engine.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../support/signed_in.dart';

class _MockApi extends Mock implements RecordingApiRepository {}

class _MockLocal extends Mock implements LocalRecordingRepository {}

class _MockClient extends Mock implements AuthenticatedClient {}

class _StillEngine extends Mock implements SyncEngine {}

class _Storage extends Mock implements FlutterSecureStorage {}

class _Online implements ConnectivityService {
  @override
  Future<bool> get isOnline async => true;

  @override
  Future<bool> get isOnWifi async => true;

  @override
  Stream<bool> get onConnectivityChanged => const Stream.empty();
}

class _Offline implements ConnectivityService {
  @override
  Future<bool> get isOnline async => false;

  @override
  Future<bool> get isOnWifi async => false;

  @override
  Stream<bool> get onConnectivityChanged => const Stream.empty();
}

class _RecordingReporter implements ErrorReporter {
  final List<Object> reported = [];
  final List<StackTrace?> stackTraces = [];

  @override
  void reportError(
    Object error,
    StackTrace? stackTrace, {
    Map<String, String>? tags,
    Map<String, Object?>? context,
    ErrorLevel level = ErrorLevel.error,
  }) {
    reported.add(error);
    stackTraces.add(stackTrace);
  }

  @override
  void addBreadcrumb(
    String message, {
    String? category,
    ErrorLevel level = ErrorLevel.info,
    Map<String, Object?>? data,
  }) {}

  @override
  void setUser({
    String? id,
    String? username,
    String? email,
    Map<String, Object?>? data,
  }) {}

  @override
  void clearUser() {}

  @override
  void setTag(String key, String value) {}
}

class _FakeSyncNotifier extends SyncNotifier {
  _FakeSyncNotifier({required bool initialOnline})
    : _initialOnline = initialOnline;

  final bool _initialOnline;
  int _processQueueCalls = 0;

  @override
  SyncState build() => SyncState(isOnline: _initialOnline);

  void setOnline(bool online) {
    state = state.copyWith(isOnline: online);
  }

  @override
  Future<void> processQueue() async {
    _processQueueCalls++;
  }

  int processQueueCallCount() => _processQueueCalls;
}

class _FakeProjectNotifier extends ProjectNotifier {
  _FakeProjectNotifier(this._state);

  final ProjectState _state;

  @override
  ProjectState build() => _state;
}

class _SwitchableProjectNotifier extends ProjectNotifier {
  _SwitchableProjectNotifier(this._initial);

  final ProjectState _initial;

  @override
  ProjectState build() => _initial;

  void switchTo(Project project) {
    state = ProjectState(activeProject: project);
  }
}

LocalRecording _makeRecording(String id) => LocalRecording(
  id: id,
  userId: 'A',
  reviewFlagsJson: '[]',
  // The metadata outbox defaults (ENG-403): this row owes the server no edit.
  metadataSyncStatus: 'synced',
  pendingMetadataJson: '[]',
  metadataRetryCount: 0,
  projectId: 'proj-1',
  genreId: 'genre-1',
  title: 'Recording $id',
  durationSeconds: 30.0,
  fileSizeBytes: 1024,
  format: 'm4a',
  localFilePath: '/tmp/$id.m4a',
  uploadStatus: 'local',
  cleaningStatus: 'none',
  recordedAt: DateTime(2026, 1, 1),
  createdAt: DateTime(2026, 1, 1),
  retryCount: 0,
  uploadedBytes: 0,
);

ServerRecording _makeServerRecording(String id) => ServerRecording(
  id: id,
  projectId: 'proj-1',
  genreId: 'genre-1',
  title: 'Server $id',
  durationSeconds: 30.0,
  fileSizeBytes: 2048,
  format: 'm4a',
  uploadStatus: 'uploaded',
  cleaningStatus: 'none',
  recordedAt: DateTime(2026, 2, 1),
  storytellerName: 'Dona Iraci',
);

RecordingFilter _by({String? userId, String? storytellerId}) => (
  genreId: null,
  subcategoryId: null,
  storytellerId: storytellerId,
  userId: userId,
  onlyNeedsCleaning: false,
);

/// Pumps the event loop until [done], failing fast instead of hanging until the
/// suite timeout when a regression means it never will.
Future<void> pumpUntil(bool Function() done, {int maxTurns = 200}) async {
  for (var turn = 0; turn < maxTurns && !done(); turn++) {
    await Future<void>.delayed(Duration.zero);
  }
  if (!done()) fail('condition still false after $maxTurns event-loop turns');
}

void main() {
  setUpAll(() => registerFallbackValue(noRecordingFilter));

  late _MockApi api;
  late _MockLocal local;
  late _RecordingReporter reporter;

  final activeProject = const Project(
    id: 'proj-1',
    name: 'Test',
    languageId: 'en',
  );

  ProviderContainer makeContainer({
    required bool online,
    ProjectNotifier? projects,
    LocalRecordingRepository? device,
    bool web = false,
    String signedIn = 'A',
  }) => ProviderContainer(
    overrides: [
      isWebPlatformProvider.overrideWithValue(web),
      recordingApiRepositoryProvider.overrideWithValue(api),
      localRecordingRepositoryProvider.overrideWithValue(device ?? local),
      projectNotifierProvider.overrideWith(
        () =>
            projects ??
            _FakeProjectNotifier(ProjectState(activeProject: activeProject)),
      ),
      syncNotifierProvider.overrideWith(
        () => _FakeSyncNotifier(initialOnline: online),
      ),
      errorReporterProvider.overrideWithValue(reporter),
      signedInAs(signedIn),
    ],
  );

  setUp(() {
    api = _MockApi();
    local = _MockLocal();
    reporter = _RecordingReporter();
    // Nothing in this file is about the metadata outbox, but the notifier
    // follows it from `build` (ENG-405). An empty answer is the honest one for
    // these fixtures — none of them owes an edit — and stubbing it keeps the
    // provider out of an error state that would only be swallowed.
    when(
      () => local.watchMetadataOutbox(any()),
    ).thenAnswer((_) => Stream.value(const {}));
    when(
      () => api.countRecordings(any(), anyReviewFlag: true),
    ).thenAnswer((_) async => 0);
    when(() => api.countRecordings(any())).thenAnswer((_) async => 0);
  });

  group('RecordingsListNotifier.fetchRecordings — offline', () {
    test(
      'offline renders local recordings, no API call, not loading',
      () async {
        final localRecs = [_makeRecording('r1'), _makeRecording('r2')];
        when(
          () => local.getAllRecordings('proj-1'),
        ).thenAnswer((_) async => localRecs);

        final container = makeContainer(online: false);
        addTearDown(container.dispose);

        await container
            .read(recordingsListNotifierProvider.notifier)
            .fetchRecordings();

        final state = container.read(recordingsListNotifierProvider);
        expect(state.recordings.map((r) => r.id), ['r1', 'r2']);
        expect(state.isLoading, isFalse);
        verifyNever(
          () => api.listRecordings(
            any(),
            offset: any(named: 'offset'),
            limit: any(named: 'limit'),
            filter: any(named: 'filter'),
          ),
        );
      },
    );

    test('offline never turns refreshing on, even with rows held', () async {
      when(
        () => local.getAllRecordings('proj-1'),
      ).thenAnswer((_) async => [_makeRecording('r1')]);
      final container = makeContainer(online: false);
      addTearDown(container.dispose);
      final notifier = container.read(recordingsListNotifierProvider.notifier);
      await notifier.fetchRecordings();
      final seen = <RecordingsListState>[];
      container.listen(recordingsListNotifierProvider, (_, s) => seen.add(s));

      await notifier.fetchRecordings();

      expect(seen.any((s) => s.isRefreshing), isFalse);
      expect(seen.every((s) => s.recordings.isNotEmpty), isTrue);
      expect(seen.last.recordings.map((r) => r.id), ['r1']);
    });
  });

  group('RecordingsListNotifier.loadMore — offline', () {
    test(
      'offline skips the page request, isLoadingMore returns to false',
      () async {
        // Load a full first page online so the list is paginatable
        // (isLoading false, hasMore true), then drop offline before paginating —
        // loadMore only reaches its offline branch once a load has completed.
        when(
          () => api.listRecordings(
            'proj-1',
            offset: 0,
            limit: any(named: 'limit'),
            filter: any(named: 'filter'),
          ),
        ).thenAnswer(
          (_) async => List.generate(50, (i) => _makeServerRecording('s$i')),
        );
        when(
          () => local.getAllRecordings('proj-1'),
        ).thenAnswer((_) async => const []);

        final fakeSync = _FakeSyncNotifier(initialOnline: true);
        final container = ProviderContainer(
          overrides: [
            recordingApiRepositoryProvider.overrideWithValue(api),
            localRecordingRepositoryProvider.overrideWithValue(local),
            projectNotifierProvider.overrideWith(
              () => _FakeProjectNotifier(
                ProjectState(activeProject: activeProject),
              ),
            ),
            syncNotifierProvider.overrideWith(() => fakeSync),
          ],
        );
        addTearDown(container.dispose);

        final notifier = container.read(
          recordingsListNotifierProvider.notifier,
        );
        await notifier
            .fetchRecordings(); // isLoading false, hasMore true, offset 50
        fakeSync.setOnline(false);

        await notifier.loadMore();

        final state = container.read(recordingsListNotifierProvider);
        expect(state.isLoadingMore, isFalse);
        verifyNever(
          () => api.listRecordings(
            'proj-1',
            offset: 50,
            limit: any(named: 'limit'),
            filter: any(named: 'filter'),
          ),
        );
      },
    );
  });

  group('RecordingsListNotifier.retryFailedUploads', () {
    ProviderContainer makeRetryContainer(
      _FakeSyncNotifier sync, {
      LocalRecordingRepository? device,
    }) {
      when(
        () => local.getAllRecordings('proj-1'),
      ).thenAnswer((_) async => const []);
      when(
        () => api.listRecordings(
          'proj-1',
          offset: any(named: 'offset'),
          limit: any(named: 'limit'),
          filter: any(named: 'filter'),
        ),
      ).thenAnswer((_) async => const []);
      return ProviderContainer(
        overrides: [
          recordingApiRepositoryProvider.overrideWithValue(api),
          localRecordingRepositoryProvider.overrideWithValue(device ?? local),
          projectNotifierProvider.overrideWith(
            () => _FakeProjectNotifier(
              ProjectState(activeProject: activeProject),
            ),
          ),
          syncNotifierProvider.overrideWith(() => sync),
          errorReporterProvider.overrideWithValue(reporter),
          signedInAs('A'),
        ],
      );
    }

    test('requeues the whole batch with a single drain', () async {
      // resetAndRetry-per-row would be N drains fighting SyncNotifier's
      // _isProcessing guard, so all but the first would be dropped.
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final device = LocalRecordingRepository(db);
      for (final (id, owner) in [('a1', 'A'), ('a2', 'A'), ('b1', 'B')]) {
        await device.insertRecording(
          LocalRecordingsCompanion(
            id: Value(id),
            projectId: const Value('proj-1'),
            genreId: const Value('genre-1'),
            localFilePath: Value('/tmp/$id.m4a'),
            uploadStatus: const Value('failed'),
            userId: Value(owner),
            recordedAt: Value(DateTime(2026, 1, 1)),
          ),
        );
      }
      final sync = _FakeSyncNotifier(initialOnline: true);
      final container = makeRetryContainer(sync, device: device);
      addTearDown(container.dispose);

      final requeued = await container
          .read(recordingsListNotifierProvider.notifier)
          .retryFailedUploads();

      expect(requeued, 2);
      expect(
        [
          for (final id in ['a1', 'a2', 'b1'])
            (await device.getRecordingById(id))!.uploadStatus,
        ],
        ['local', 'local', 'failed'],
      );
      expect(sync.processQueueCallCount(), 1);
    });

    test('deletes nothing, locally or on the server', () async {
      when(
        () => local.requeueFailedUploads('proj-1', 'A'),
      ).thenAnswer((_) async => 2);
      final container = makeRetryContainer(
        _FakeSyncNotifier(initialOnline: true),
      );
      addTearDown(container.dispose);

      await container
          .read(recordingsListNotifierProvider.notifier)
          .retryFailedUploads();

      verifyNever(() => local.deleteRecording(any()));
      verifyNever(() => api.deleteRecording(any()));
    });
  });

  group('RecordingsListNotifier.fetchRecordings — online', () {
    test(
      'online merges server + local-only recordings, ordered by recordedAt desc',
      () async {
        when(
          () => api.listRecordings(
            'proj-1',
            offset: 0,
            limit: any(named: 'limit'),
            filter: any(named: 'filter'),
          ),
        ).thenAnswer((_) async => [_makeServerRecording('srv-1')]);
        when(() => local.getAllRecordings('proj-1')).thenAnswer(
          (_) async => [_makeRecording('local-1')], // older, no serverId
        );

        final container = makeContainer(online: true);
        addTearDown(container.dispose);

        await container
            .read(recordingsListNotifierProvider.notifier)
            .fetchRecordings();

        final state = container.read(recordingsListNotifierProvider);
        expect(state.isLoading, isFalse);
        // server recording is from 2026-02-01, local from 2026-01-01 → server first
        expect(state.recordings.map((r) => r.id), ['srv-1', 'local-1']);
        expect(state.recordings.first.storytellerName, 'Dona Iraci');
        verify(
          () => api.listRecordings(
            'proj-1',
            offset: 0,
            limit: any(named: 'limit'),
            filter: any(named: 'filter'),
          ),
        ).called(1);
      },
    );
  });

  group('RecordingsListNotifier.fetchRecordings — refreshing', () {
    var asked = false;
    void serve(Future<List<ServerRecording>> Function() answer) {
      when(
        () => api.listRecordings(
          any(),
          offset: any(named: 'offset'),
          limit: any(named: 'limit'),
          filter: any(named: 'filter'),
        ),
      ).thenAnswer((_) {
        asked = true;
        return answer();
      });
    }

    Completer<List<ServerRecording>> hold() {
      final gate = Completer<List<ServerRecording>>();
      asked = false;
      serve(() => gate.future);
      return gate;
    }

    RecordingsListState read(ProviderContainer c) =>
        c.read(recordingsListNotifierProvider);

    Future<ProviderContainer> holdingRows() async {
      serve(() async => [_makeServerRecording('srv-1')]);
      when(
        () => local.getAllRecordings(any()),
      ).thenAnswer((_) async => const []);
      final container = makeContainer(online: true);
      addTearDown(container.dispose);
      await container
          .read(recordingsListNotifierProvider.notifier)
          .fetchRecordings();
      return container;
    }

    test(
      'rows held: a reload keeps them and only refreshing is true',
      () async {
        final container = await holdingRows();
        final notifier = container.read(
          recordingsListNotifierProvider.notifier,
        );
        final seen = <RecordingsListState>[];
        container.listen(recordingsListNotifierProvider, (_, s) => seen.add(s));
        final gate = hold();

        final reload = notifier.fetchRecordings();
        await pumpUntil(() => asked);

        expect(read(container).recordings.map((r) => r.id), ['srv-1']);
        expect(read(container).isLoading, isFalse);
        expect(read(container).isRefreshing, isTrue);

        gate.complete([_makeServerRecording('srv-1')]);
        await reload;

        expect(read(container).isRefreshing, isFalse);
        expect(seen.every((s) => s.recordings.isNotEmpty), isTrue);
      },
    );

    test('nothing in memory: the device rows show before the server '
        'answers', () async {
      when(() => local.getAllRecordings('proj-1')).thenAnswer(
        (_) async => [_makeRecording('local-1'), _makeRecording('local-2')],
      );
      final gate = hold();
      final container = makeContainer(online: true);
      addTearDown(container.dispose);

      final fetch = container
          .read(recordingsListNotifierProvider.notifier)
          .fetchRecordings();
      await pumpUntil(() => read(container).recordings.isNotEmpty);

      expect(read(container).recordings.map((r) => r.id), [
        'local-1',
        'local-2',
      ]);
      expect(read(container).isLoading, isFalse);
      expect(read(container).isRefreshing, isTrue);

      gate.complete(const []);
      await fetch;
      expect(read(container).isRefreshing, isFalse);
    });

    test('a reload while the device rows show keeps them', () async {
      when(
        () => local.getAllRecordings('proj-1'),
      ).thenAnswer((_) async => [_makeRecording('local-1')]);
      final gate = hold();
      final container = makeContainer(online: true);
      addTearDown(container.dispose);
      final notifier = container.read(recordingsListNotifierProvider.notifier);
      final first = notifier.fetchRecordings();
      await pumpUntil(() => read(container).recordings.isNotEmpty);
      final seen = <RecordingsListState>[];
      container.listen(recordingsListNotifierProvider, (_, s) => seen.add(s));

      final second = notifier.fetchRecordings();
      gate.complete(const []);
      await Future.wait([first, second]);

      expect(seen.every((s) => s.recordings.isNotEmpty), isTrue);
      expect(read(container).isRefreshing, isFalse);
    });

    test('a device read slower than the server is dropped', () async {
      final slow = Completer<List<LocalRecording>>();
      var reads = 0;
      when(
        () => local.getAllRecordings('proj-1'),
      ).thenAnswer((_) => ++reads == 1 ? slow.future : Future.value(const []));
      serve(() async => [_makeServerRecording('srv-1')]);
      final container = makeContainer(online: true);
      addTearDown(container.dispose);
      await container
          .read(recordingsListNotifierProvider.notifier)
          .fetchRecordings();

      slow.complete([_makeRecording('stale')]);
      await pumpEventQueue();

      expect(read(container).recordings.map((r) => r.id), ['srv-1']);
      expect(read(container).isRefreshing, isFalse);
    });

    test('the list follows the active project without being asked', () async {
      final projects = _SwitchableProjectNotifier(
        ProjectState(activeProject: activeProject),
      );
      when(
        () => local.getAllRecordings('proj-1'),
      ).thenAnswer((_) async => const []);
      when(
        () => local.getAllRecordings('proj-2'),
      ).thenAnswer((_) async => [_makeRecording('in-proj-2')]);
      final container = makeContainer(online: false, projects: projects);
      addTearDown(container.dispose);
      await container
          .read(recordingsListNotifierProvider.notifier)
          .fetchRecordings();

      projects.switchTo(
        const Project(id: 'proj-2', name: 'Other', languageId: 'en'),
      );
      await pumpEventQueue();

      expect(read(container).recordings.map((r) => r.id), ['in-proj-2']);
    });

    test('a device read of the old project never reaches the new', () async {
      final slowA = Completer<List<LocalRecording>>();
      final projects = _SwitchableProjectNotifier(
        ProjectState(activeProject: activeProject),
      );
      when(
        () => local.getAllRecordings('proj-1'),
      ).thenAnswer((_) => slowA.future);
      when(
        () => local.getAllRecordings('proj-2'),
      ).thenAnswer((_) async => const []);
      final gate = hold();
      final container = makeContainer(online: true, projects: projects);
      addTearDown(container.dispose);
      final notifier = container.read(recordingsListNotifierProvider.notifier);
      final first = notifier.fetchRecordings();
      projects.switchTo(
        const Project(id: 'proj-2', name: 'Other', languageId: 'en'),
      );
      final second = notifier.fetchRecordings();

      slowA.complete([_makeRecording('a-row')]);
      await pumpEventQueue();

      expect(read(container).recordings, isEmpty);
      gate.complete(const []);
      await Future.wait([first, second]);
    });

    final noDeviceRows =
        <String, Future<void> Function(RecordingsListNotifier)>{
          'a filter change after the first answer': (n) async {
            serve(() async => const []);
            await n.fetchRecordings();
            hold();
            unawaited(n.setStorytellerFilter('s-1'));
          },
        };
    for (final entry in noDeviceRows.entries) {
      test('${entry.key} shows no device rows', () async {
        when(
          () => local.getAllRecordings('proj-1'),
        ).thenAnswer((_) async => [_makeRecording('local-1')]);
        final container = makeContainer(online: true);
        addTearDown(container.dispose);

        await entry.value(
          container.read(recordingsListNotifierProvider.notifier),
        );
        await pumpUntil(() => asked);
        await pumpEventQueue();

        expect(read(container).recordings, isEmpty);
        expect(read(container).isLoading, isTrue);
      });
    }

    group('another project', () {
      late _SwitchableProjectNotifier projects;
      late ProviderContainer container;
      final seen = <RecordingsListState>[];

      setUp(() async {
        seen.clear();
        projects = _SwitchableProjectNotifier(
          ProjectState(activeProject: activeProject),
        );
        serve(() async => [_makeServerRecording('srv-a')]);
        when(
          () => local.getAllRecordings('proj-1'),
        ).thenAnswer((_) async => const []);
        container = makeContainer(online: true, projects: projects);
        addTearDown(container.dispose);
        await container
            .read(recordingsListNotifierProvider.notifier)
            .fetchRecordings();
        container.listen(recordingsListNotifierProvider, (_, s) => seen.add(s));
      });

      Future<void> switchAndHold(List<LocalRecording> device) async {
        when(
          () => local.getAllRecordings('proj-2'),
        ).thenAnswer((_) async => device);
        final gate = hold();
        projects.switchTo(
          const Project(id: 'proj-2', name: 'Other', languageId: 'en'),
        );
        final fetch = container
            .read(recordingsListNotifierProvider.notifier)
            .fetchRecordings();
        await pumpUntil(() => asked);
        gate.complete(const []);
        await fetch;
      }

      test('shows its own device rows, never the old project\'s', () async {
        await switchAndHold([
          _makeRecording('local-b').copyWith(projectId: 'proj-2'),
        ]);

        expect(seen.expand((s) => s.recordings).map((r) => r.id).toSet(), {
          'local-b',
        });
        expect(seen.any((s) => s.isRefreshing && !s.isLoading), isTrue);
      });

      test('with nothing on the device it loads empty', () async {
        await switchAndHold(const []);

        expect(seen.expand((s) => s.recordings), isEmpty);
        expect(seen.first.isLoading, isTrue);
      });
    });

    test('nothing in memory: loading, not refreshing', () async {
      when(
        () => local.getAllRecordings('proj-1'),
      ).thenAnswer((_) async => const []);
      final gate = hold();
      final container = makeContainer(online: true);
      addTearDown(container.dispose);

      final fetch = container
          .read(recordingsListNotifierProvider.notifier)
          .fetchRecordings();
      await pumpUntil(() => asked);

      expect(read(container).recordings, isEmpty);
      expect(read(container).isLoading, isTrue);
      expect(read(container).isRefreshing, isFalse);

      gate.complete(const []);
      await fetch;
    });

    final questionChanges =
        <String, Future<void> Function(RecordingsListNotifier)>{
          'user filter': (n) => n.setUserFilter('u-1'),
          'storyteller filter': (n) => n.setStorytellerFilter('s-1'),
          'filters cleared': (n) => n.clearAllFilters(),
        };
    final askedBefore = <String, Future<void> Function(RecordingsListNotifier)>{
      'filters cleared': (n) => n.setUserFilter('u-1'),
    };
    for (final entry in questionChanges.entries) {
      test('${entry.key}: the list empties and loads', () async {
        final container = await holdingRows();
        final notifier = container.read(
          recordingsListNotifierProvider.notifier,
        );
        await askedBefore[entry.key]?.call(notifier);
        expect(read(container).recordings, isNotEmpty);
        final gate = hold();

        final change = entry.value(notifier);
        await pumpUntil(() => asked);

        expect(read(container).recordings, isEmpty);
        expect(read(container).isLoading, isTrue);
        expect(read(container).isRefreshing, isFalse);

        gate.complete(const []);
        await change;
      });
    }

    test('loadMore asks the server nothing while a refresh runs', () async {
      final container = await holdingRows();
      final notifier = container.read(recordingsListNotifierProvider.notifier);
      serve(
        () async => List.generate(50, (i) => _makeServerRecording('p0-$i')),
      );
      await notifier.fetchRecordings();
      final gate = hold();
      final reload = notifier.fetchRecordings();
      await pumpUntil(() => asked);

      await notifier.loadMore();

      verifyNever(
        () => api.listRecordings(
          any(),
          offset: 50,
          limit: any(named: 'limit'),
          filter: any(named: 'filter'),
        ),
      );
      gate.complete(const []);
      await reload;
    });

    test('a failed refresh ends with refreshing off and fetchFailed', () async {
      final container = await holdingRows();
      final notifier = container.read(recordingsListNotifierProvider.notifier);
      when(
        () => local.getAllRecordings(any()),
      ).thenAnswer((_) async => [_makeRecording('l-1')]);
      serve(() async => throw Exception('boom'));

      await notifier.fetchRecordings();

      expect(read(container).isRefreshing, isFalse);
      expect(read(container).fetchFailed, isTrue);
      expect(
        read(container).recordings.map((r) => r.id),
        unorderedEquals(['srv-1', 'l-1']),
      );
    });
  });

  group('RecordingsListNotifier.patchRecordingTitle', () {
    test(
      'renames only the targeted recording, preserving its other fields',
      () async {
        when(
          () => local.getAllRecordings('proj-1'),
        ).thenAnswer((_) async => [_makeRecording('r1'), _makeRecording('r2')]);

        final container = makeContainer(online: false);
        addTearDown(container.dispose);
        final notifier = container.read(
          recordingsListNotifierProvider.notifier,
        );
        await notifier.fetchRecordings();

        notifier.patchRecordingTitle('r1', 'Renamed');

        final recordings = container
            .read(recordingsListNotifierProvider)
            .recordings;
        final r1 = recordings.firstWhere((r) => r.id == 'r1');
        final r2 = recordings.firstWhere((r) => r.id == 'r2');
        expect(r1.title, 'Renamed');
        expect(r1.uploadStatus, 'local', reason: 'other fields are preserved');
        expect(r2.title, 'Recording r2', reason: 'siblings are untouched');
      },
    );
  });

  group(
    'RecordingsListNotifier.fetchRecordings — offline → online transition',
    () {
      test(
        'first fetch offline falls back to local; second fetch (post-flip) hits the API',
        () async {
          when(
            () => local.getAllRecordings('proj-1'),
          ).thenAnswer((_) async => [_makeRecording('local-1')]);
          when(
            () => api.listRecordings(
              'proj-1',
              offset: 0,
              limit: any(named: 'limit'),
              filter: any(named: 'filter'),
            ),
          ).thenAnswer((_) async => [_makeServerRecording('srv-1')]);

          final fakeSync = _FakeSyncNotifier(initialOnline: false);
          final container = ProviderContainer(
            overrides: [
              recordingApiRepositoryProvider.overrideWithValue(api),
              localRecordingRepositoryProvider.overrideWithValue(local),
              projectNotifierProvider.overrideWith(
                () => _FakeProjectNotifier(
                  ProjectState(activeProject: activeProject),
                ),
              ),
              syncNotifierProvider.overrideWith(() => fakeSync),
              signedInAs('A'),
            ],
          );
          addTearDown(container.dispose);

          final notifier = container.read(
            recordingsListNotifierProvider.notifier,
          );

          // Offline: fallback to local.
          await notifier.fetchRecordings();
          expect(
            container
                .read(recordingsListNotifierProvider)
                .recordings
                .map((r) => r.id),
            ['local-1'],
          );
          verifyNever(
            () => api.listRecordings(
              any(),
              offset: any(named: 'offset'),
              limit: any(named: 'limit'),
              filter: any(named: 'filter'),
            ),
          );

          fakeSync.setOnline(true);
          await notifier.fetchRecordings();

          verify(
            () => api.listRecordings(
              'proj-1',
              offset: 0,
              limit: any(named: 'limit'),
              filter: any(named: 'filter'),
            ),
          ).called(1);
          final state = container.read(recordingsListNotifierProvider);
          expect(state.recordings.any((r) => r.id == 'srv-1'), isTrue);
        },
      );
    },
  );

  group('race guards', () {
    test('a stale fetch does not overwrite a newer fetch', () async {
      final fetchAGate = Completer<List<ServerRecording>>();
      final fetchBGate = Completer<List<ServerRecording>>();
      when(
        () => api.listRecordings(
          'proj-1',
          offset: 0,
          limit: any(named: 'limit'),
          filter: _by(userId: 'A'),
        ),
      ).thenAnswer((_) => fetchAGate.future);
      when(
        () => api.listRecordings(
          'proj-1',
          offset: 0,
          limit: any(named: 'limit'),
          filter: _by(userId: 'B'),
        ),
      ).thenAnswer((_) => fetchBGate.future);
      when(
        () => local.getAllRecordings('proj-1'),
      ).thenAnswer((_) async => const []);

      final container = makeContainer(online: true);
      addTearDown(container.dispose);
      final notifier = container.read(recordingsListNotifierProvider.notifier);

      final fetchA = notifier.setUserFilter('A');
      final fetchB = notifier.setUserFilter('B');

      // B is the latest request; it resolves first, then the stale A resolves.
      fetchBGate.complete([_makeServerRecording('srv-B')]);
      await fetchB;
      fetchAGate.complete([_makeServerRecording('srv-A')]);
      await fetchA;

      final state = container.read(recordingsListNotifierProvider);
      expect(state.recordings.map((r) => r.id), contains('srv-B'));
      expect(state.recordings.map((r) => r.id), isNot(contains('srv-A')));
      expect(state.selectedUserId, 'B');
      expect(state.isLoading, isFalse);
    });

    test('an in-flight loadMore is discarded by a superseding fetch', () async {
      when(
        () => api.listRecordings(
          'proj-1',
          offset: 0,
          limit: any(named: 'limit'),
          filter: any(named: 'filter'),
        ),
      ).thenAnswer(
        (_) async => List.generate(50, (i) => _makeServerRecording('p0-$i')),
      );
      when(
        () => local.getAllRecordings('proj-1'),
      ).thenAnswer((_) async => const []);

      final container = makeContainer(online: true);
      addTearDown(container.dispose);
      final notifier = container.read(recordingsListNotifierProvider.notifier);

      await notifier.fetchRecordings();

      final loadMoreGate = Completer<List<ServerRecording>>();
      when(
        () => api.listRecordings(
          'proj-1',
          offset: 50,
          limit: any(named: 'limit'),
          filter: any(named: 'filter'),
        ),
      ).thenAnswer((_) => loadMoreGate.future);
      final loadMore = notifier.loadMore();

      final fetchGate = Completer<List<ServerRecording>>();
      when(
        () => api.listRecordings(
          'proj-1',
          offset: 0,
          limit: any(named: 'limit'),
          filter: any(named: 'filter'),
        ),
      ).thenAnswer((_) => fetchGate.future);
      final fetch = notifier.fetchRecordings();

      // The fresh fetch resolves and applies first.
      fetchGate.complete([
        _makeServerRecording('new-0'),
        _makeServerRecording('new-1'),
      ]);
      await fetch;
      // The superseded loadMore resolves last; its stale page must be dropped.
      loadMoreGate.complete(
        List.generate(50, (i) => _makeServerRecording('p1-$i')),
      );
      await loadMore;

      final state = container.read(recordingsListNotifierProvider);
      expect(
        state.recordings.map((r) => r.id),
        unorderedEquals(['new-0', 'new-1']),
      );
      expect(state.recordings.any((r) => r.id.startsWith('p1-')), isFalse);
      expect(state.hasMore, isFalse);
      expect(state.isLoadingMore, isFalse);
    });

    test(
      'fetchRecordings clears isLoadingMore left by a superseded loadMore',
      () async {
        when(
          () => api.listRecordings(
            'proj-1',
            offset: 0,
            limit: any(named: 'limit'),
            filter: any(named: 'filter'),
          ),
        ).thenAnswer(
          (_) async => List.generate(50, (i) => _makeServerRecording('p0-$i')),
        );
        when(
          () => local.getAllRecordings('proj-1'),
        ).thenAnswer((_) async => const []);

        final container = makeContainer(online: true);
        addTearDown(container.dispose);
        final notifier = container.read(
          recordingsListNotifierProvider.notifier,
        );

        await notifier.fetchRecordings();

        final loadMoreGate = Completer<List<ServerRecording>>();
        when(
          () => api.listRecordings(
            'proj-1',
            offset: 50,
            limit: any(named: 'limit'),
            filter: any(named: 'filter'),
          ),
        ).thenAnswer((_) => loadMoreGate.future);
        final loadMore = notifier.loadMore();

        expect(
          container.read(recordingsListNotifierProvider).isLoadingMore,
          isTrue,
        );

        final fetchGate = Completer<List<ServerRecording>>();
        when(
          () => api.listRecordings(
            'proj-1',
            offset: 0,
            limit: any(named: 'limit'),
            filter: any(named: 'filter'),
          ),
        ).thenAnswer((_) => fetchGate.future);
        final fetch = notifier.fetchRecordings();

        expect(
          container.read(recordingsListNotifierProvider).isLoadingMore,
          isFalse,
        );

        fetchGate.complete(const []);
        await fetch;
        loadMoreGate.complete(const []);
        await loadMore;
      },
    );

    test(
      'loadMore does not start while a fetchRecordings is in flight',
      () async {
        when(
          () => api.listRecordings(
            'proj-1',
            offset: 0,
            limit: any(named: 'limit'),
            filter: any(named: 'filter'),
          ),
        ).thenAnswer(
          (_) async => List.generate(50, (i) => _makeServerRecording('p0-$i')),
        );
        when(
          () => local.getAllRecordings('proj-1'),
        ).thenAnswer((_) async => const []);
        // If loadMore wrongly proceeds it hits this page-2 stub against the
        // soon-to-be-reset offset; the assertion below catches that.
        when(
          () => api.listRecordings(
            'proj-1',
            offset: 50,
            limit: any(named: 'limit'),
            filter: any(named: 'filter'),
          ),
        ).thenAnswer((_) async => const []);

        final container = makeContainer(online: true);
        addTearDown(container.dispose);
        final notifier = container.read(
          recordingsListNotifierProvider.notifier,
        );

        await notifier
            .fetchRecordings(); // isLoading false, hasMore true, offset 50

        // A fresh fetch is in flight (isLoading true) but has not applied yet.
        final fetchGate = Completer<List<ServerRecording>>();
        when(
          () => api.listRecordings(
            'proj-1',
            offset: 0,
            limit: any(named: 'limit'),
            filter: any(named: 'filter'),
          ),
        ).thenAnswer((_) => fetchGate.future);
        final fetch = notifier.fetchRecordings();

        await notifier.loadMore();
        verifyNever(
          () => api.listRecordings(
            'proj-1',
            offset: 50,
            limit: any(named: 'limit'),
            filter: any(named: 'filter'),
          ),
        );

        fetchGate.complete([_makeServerRecording('new-0')]);
        await fetch;
      },
    );
  });

  group('RecordingsListNotifier.deleteRecording', () {
    late Directory tmpDir;
    late AppDatabase db;
    late LocalRecordingRepository realLocal;

    setUp(() {
      tmpDir = Directory.systemTemp.createTempSync('eng120_del_');
      db = AppDatabase.forTesting(NativeDatabase.memory());
      realLocal = LocalRecordingRepository(db);
      const channel = MethodChannel('plugins.flutter.io/path_provider');
      final messenger =
          TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (_) async => tmpDir.path);
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    });

    tearDown(() async {
      await db.close();
      if (tmpDir.existsSync()) tmpDir.deleteSync(recursive: true);
    });

    // Real Drift repo (in-memory) + mock API: exercises the actual row lookup
    // and delete, so an id/serverId mismatch surfaces instead of being mocked
    // away.
    ProviderContainer realContainer({
      RecordingApiRepository? apiRepo,
      LocalRecordingRepository? local,
      SyncEngine? engine,
    }) => ProviderContainer(
      overrides: [
        recordingApiRepositoryProvider.overrideWithValue(apiRepo ?? api),
        localRecordingRepositoryProvider.overrideWithValue(local ?? realLocal),
        syncEngineProvider.overrideWithValue(engine ?? _StillEngine()),
        projectNotifierProvider.overrideWith(
          () =>
              _FakeProjectNotifier(ProjectState(activeProject: activeProject)),
        ),
        syncNotifierProvider.overrideWith(
          () => _FakeSyncNotifier(initialOnline: true),
        ),
        errorReporterProvider.overrideWithValue(reporter),
        signedInAs('A'),
      ],
    );

    File seedFile(String name) =>
        File('${tmpDir.path}/$name')..writeAsStringSync('audio-bytes');

    List<String> trashedAudio() => [
      if (Directory('${tmpDir.path}/.trash').existsSync())
        for (final f in Directory('${tmpDir.path}/.trash').listSync())
          if (f is File && !f.path.endsWith('.json')) f.readAsStringSync(),
    ];

    Future<void> insertRow({
      required String id,
      String? serverId,
      required String localFilePath,
    }) {
      return realLocal.insertRecording(
        LocalRecordingsCompanion.insert(
          id: id,
          projectId: 'proj-1',
          genreId: 'genre-1',
          localFilePath: localFilePath,
          recordedAt: DateTime(2026, 1, 1),
          userId: const Value('A'),
          serverId: Value(serverId),
          uploadStatus: Value(serverId == null ? 'local' : 'uploaded'),
        ),
      );
    }

    Future<RecordingsListNotifier> seeded(
      ProviderContainer container,
      List<ServerRecording> server,
    ) async {
      when(
        () => api.listRecordings(
          'proj-1',
          offset: 0,
          limit: any(named: 'limit'),
          filter: any(named: 'filter'),
        ),
      ).thenAnswer((_) async => server);
      final notifier = container.read(recordingsListNotifierProvider.notifier);
      await notifier.fetchRecordings();
      return notifier;
    }

    void serveAgain(Future<List<ServerRecording>> Function() answer) {
      when(
        () => api.listRecordings(
          'proj-1',
          offset: 0,
          limit: any(named: 'limit'),
          filter: any(named: 'filter'),
        ),
      ).thenAnswer((_) => answer());
    }

    test('before the server answers: marked as leaving, one fewer shown, '
        'nothing deleted yet', () async {
      final file = seedFile('rec.m4a');
      await insertRow(id: 'srv-1', serverId: 'srv-1', localFilePath: file.path);
      final answer = Completer<void>();
      when(() => api.deleteRecording('srv-1')).thenAnswer((_) => answer.future);

      final container = realContainer();
      addTearDown(container.dispose);
      final notifier = await seeded(container, [
        _makeServerRecording('srv-1'),
        _makeServerRecording('srv-2'),
      ]);
      final listed = container
          .read(recordingsListNotifierProvider)
          .recordings
          .firstWhere((r) => r.id == 'srv-1');

      final delete = notifier.deleteRecording(listed);

      final state = container.read(recordingsListNotifierProvider);
      expect(state.isLeaving(listed), isTrue);
      expect(state.shownRecordings.map((r) => r.id), ['srv-2']);
      expect(file.existsSync(), isTrue);
      answer.complete();
      expect(await delete, DeleteRecordingResult.ok);
    });

    test('a reload answered while the delete waits keeps the mark', () async {
      await insertRow(id: 'srv-1', serverId: 'srv-1', localFilePath: '');
      final answer = Completer<void>();
      when(() => api.deleteRecording('srv-1')).thenAnswer((_) => answer.future);

      final container = realContainer();
      addTearDown(container.dispose);
      final page = [
        _makeServerRecording('srv-1'),
        _makeServerRecording('srv-2'),
      ];
      final notifier = await seeded(container, page);
      final listed = container
          .read(recordingsListNotifierProvider)
          .recordings
          .firstWhere((r) => r.id == 'srv-1');

      final delete = notifier.deleteRecording(listed);
      serveAgain(() async => page);
      await notifier.fetchRecordings();

      final state = container.read(recordingsListNotifierProvider);
      expect(state.isLeaving(listed), isTrue);
      expect(state.shownRecordings.map((r) => r.id), ['srv-2']);
      answer.complete();
      await delete;
    });

    test('a reload that started before the server accepted and lands after '
        'does not bring the recording back', () async {
      await insertRow(id: 'srv-1', serverId: 'srv-1', localFilePath: '');
      when(() => api.deleteRecording('srv-1')).thenAnswer((_) async {});

      final container = realContainer();
      addTearDown(container.dispose);
      final page = [
        _makeServerRecording('srv-1'),
        _makeServerRecording('srv-2'),
      ];
      final notifier = await seeded(container, page);
      final listed = container
          .read(recordingsListNotifierProvider)
          .recordings
          .firstWhere((r) => r.id == 'srv-1');
      final stalePage = Completer<List<ServerRecording>>();
      serveAgain(() => stalePage.future);

      final reload = notifier.fetchRecordings();
      expect(await notifier.deleteRecording(listed), DeleteRecordingResult.ok);
      stalePage.complete(page);
      await reload;

      expect(
        container
            .read(recordingsListNotifierProvider)
            .recordings
            .map((r) => r.id),
        ['srv-2'],
      );
    });

    test('a reload begun after the server accepted and answered after the '
        'device steps does not bring the recording back', () async {
      final gated = _GatedLocal(db);
      await insertRow(id: 'srv-1', serverId: 'srv-1', localFilePath: '');
      when(() => api.deleteRecording('srv-1')).thenAnswer((_) async {});
      final container = realContainer(local: gated);
      addTearDown(container.dispose);
      final notifier = await seeded(container, [
        _makeServerRecording('srv-1'),
        _makeServerRecording('srv-2'),
      ]);
      final listed = container
          .read(recordingsListNotifierProvider)
          .recordings
          .firstWhere((r) => r.id == 'srv-1');

      final delete = notifier.deleteRecording(listed);
      await gated.entered.future;
      final page = Completer<List<ServerRecording>>();
      serveAgain(() => page.future);
      final reload = notifier.fetchRecordings();
      gated.gate.complete();

      expect(await delete, DeleteRecordingResult.ok);
      expect(
        container
            .read(recordingsListNotifierProvider)
            .shownRecordings
            .map((r) => r.id),
        ['srv-2'],
      );
      page.complete([_makeServerRecording('srv-2')]);
      await reload;
    });

    test('a reload begun after the server accepted and answered before the '
        'device steps does not bring the recording back', () async {
      final gated = _GatedLocal(db);
      await insertRow(id: 'srv-1', serverId: 'srv-1', localFilePath: '');
      when(() => api.deleteRecording('srv-1')).thenAnswer((_) async {});
      final container = realContainer(local: gated);
      addTearDown(container.dispose);
      final notifier = await seeded(container, [
        for (var i = 1; i <= 50; i++) _makeServerRecording('srv-$i'),
      ]);
      final listed = container
          .read(recordingsListNotifierProvider)
          .recordings
          .firstWhere((r) => r.id == 'srv-1');

      final delete = notifier.deleteRecording(listed);
      await gated.entered.future;
      serveAgain(
        () async => [
          for (var i = 2; i <= 51; i++) _makeServerRecording('srv-$i'),
        ],
      );
      await notifier.fetchRecordings();
      gated.gate.complete();

      expect(await delete, DeleteRecordingResult.ok);
      expect(await db.select(db.localRecordings).get(), isEmpty);
      expect(
        container
            .read(recordingsListNotifierProvider)
            .shownRecordings
            .map((r) => r.id),
        isNot(contains('srv-1')),
      );
    });

    test('a device step that throws after the server accepted lifts the mark '
        'and surfaces the error', () async {
      final gated = _GatedLocal(db);
      await insertRow(id: 'srv-1', serverId: 'srv-1', localFilePath: '');
      when(() => api.deleteRecording('srv-1')).thenAnswer((_) async {});
      final container = realContainer(local: gated);
      addTearDown(container.dispose);
      final notifier = await seeded(container, [
        _makeServerRecording('srv-1'),
        _makeServerRecording('srv-2'),
      ]);
      final listed = container
          .read(recordingsListNotifierProvider)
          .recordings
          .firstWhere((r) => r.id == 'srv-1');
      final disk = StateError('disk');

      final delete = notifier.deleteRecording(listed);
      await gated.entered.future;
      gated.gate.completeError(disk);

      await expectLater(delete, throwsA(same(disk)));

      final state = container.read(recordingsListNotifierProvider);
      expect(state.isLeaving(listed), isFalse);
      expect(state.shownRecordings.map((r) => r.id), ['srv-1', 'srv-2']);
    });

    test(
      'synced from the list (local id differs from serverId): deletes the real '
      'row and its audio file, no resurrection',
      () async {
        final file = seedFile('rec.m4a');
        // A locally-created+uploaded row keeps its local uuid; serverId is the
        // server's id. The list shows the server copy (id == serverId, empty
        // localFilePath).
        await insertRow(
          id: 'local-uuid',
          serverId: 'srv-1',
          localFilePath: file.path,
        );
        when(() => api.deleteRecording('srv-1')).thenAnswer((_) async {});

        final container = realContainer();
        addTearDown(container.dispose);
        final notifier = await seeded(container, [
          _makeServerRecording('srv-1'),
        ]);
        final listed = container
            .read(recordingsListNotifierProvider)
            .recordings
            .single;
        expect(listed.id, 'srv-1');
        expect(listed.localFilePath, isEmpty);

        final result = await notifier.deleteRecording(listed);

        expect(result, DeleteRecordingResult.ok);
        verify(() => api.deleteRecording('srv-1')).called(1);
        expect(file.existsSync(), isFalse);
        expect(await realLocal.getRecordingByServerId('srv-1'), isNull);
        expect(await realLocal.getAllRecordings('proj-1'), isEmpty);
        expect(
          container.read(recordingsListNotifierProvider).recordings,
          isEmpty,
        );
        expect(
          container.read(recordingsListNotifierProvider).isLeaving(listed),
          isFalse,
        );
      },
    );

    test('only on the phone: skips the API, deletes the row, the audio goes to '
        'the trash', () async {
      final file = seedFile('local.m4a');
      await insertRow(id: 'loc-1', localFilePath: file.path);

      final container = realContainer();
      addTearDown(container.dispose);
      final notifier = await seeded(container, const []);
      final listed = container
          .read(recordingsListNotifierProvider)
          .recordings
          .single;
      final marks = <bool>[];
      container.listen(
        recordingsListNotifierProvider,
        (_, next) => marks.add(next.isLeaving(listed)),
      );

      final result = await notifier.deleteRecording(listed);

      expect(marks.first, isTrue);
      expect(marks.last, isFalse);

      expect(result, DeleteRecordingResult.ok);
      verifyNever(() => api.deleteRecording(any()));
      expect(file.existsSync(), isFalse);
      expect(trashedAudio(), ['audio-bytes']);
      expect(await realLocal.getAllRecordings('proj-1'), isEmpty);
      expect(
        container.read(recordingsListNotifierProvider).recordings,
        isEmpty,
      );
    });

    test('two deletes of one recording at once: one puts it in the trash, '
        'the other finds it gone', () async {
      await insertRow(id: 'loc-t', localFilePath: seedFile('t.m4a').path);
      final container = realContainer();
      addTearDown(container.dispose);
      final notifier = await seeded(container, const []);
      final listed = container
          .read(recordingsListNotifierProvider)
          .recordings
          .single;

      final results = await Future.wait([
        notifier.deleteRecording(listed),
        notifier.deleteRecording(listed),
      ]);

      expect(results, [
        DeleteRecordingResult.ok,
        DeleteRecordingResult.alreadyGone,
      ]);
      expect(trashedAudio(), ['audio-bytes']);
      expect(
        await notifier.deleteRecording(listed),
        DeleteRecordingResult.alreadyGone,
      );
    });

    List<String> shownIn(ProviderContainer container) => [
      for (final r
          in container.read(recordingsListNotifierProvider).shownRecordings)
        r.id,
    ];

    Future<void> recordedOn(String id, DateTime at) => realLocal
        .updateRecording(id, LocalRecordingsCompanion(recordedAt: Value(at)));

    test('«Desfazer» after a switch from «Esperando» to «Todas» shows the '
        'recording in «Todas»', () async {
      final container = realContainer();
      addTearDown(container.dispose);
      final notifier = await seeded(container, const []);
      await notifier.setView(RecordingsView.waiting);
      await insertRow(id: 'loc-n', localFilePath: seedFile('n.m4a').path);
      await notifier.fetchRecordings();
      await pumpEventQueue();
      final listed = container
          .read(recordingsListNotifierProvider)
          .shownRecordings
          .single;

      await notifier.deleteRecording(listed);
      await pumpEventQueue();
      await notifier.setView(RecordingsView.all);
      await notifier.undoDelete(listed.id);
      await pumpEventQueue();

      expect(shownIn(container), ['loc-n']);
    });

    test('«Desfazer» after a reload puts the recording back in date '
        'order', () async {
      await insertRow(id: 'newer', localFilePath: '');
      await recordedOn('newer', DateTime(2026, 3, 1));
      await insertRow(id: 'loc-2', localFilePath: seedFile('2.m4a').path);
      await recordedOn('loc-2', DateTime(2026, 2, 1));
      await insertRow(id: 'older', localFilePath: '');
      final container = realContainer();
      addTearDown(container.dispose);
      final notifier = await seeded(container, const []);
      final listed = container
          .read(recordingsListNotifierProvider)
          .recordings
          .firstWhere((r) => r.id == 'loc-2');

      await notifier.deleteRecording(listed);
      await insertRow(id: 'newest', localFilePath: '');
      await recordedOn('newest', DateTime(2026, 4, 1));
      await notifier.fetchRecordings();
      await notifier.undoDelete(listed.id);
      await pumpEventQueue();

      expect(shownIn(container), ['newest', 'newer', 'loc-2', 'older']);
    });

    test('a trash that cannot be written leaves the recording as it was, '
        'and the delete fails', () async {
      final file = seedFile('kept.m4a');
      await insertRow(id: 'loc-f', localFilePath: file.path);
      File('${tmpDir.path}/.trash').writeAsStringSync('not a folder');
      final before = await realLocal.getRecordingById('loc-f');
      final container = realContainer();
      addTearDown(container.dispose);
      final notifier = await seeded(container, const []);
      final listed = container
          .read(recordingsListNotifierProvider)
          .recordings
          .single;

      final result = await notifier.deleteRecording(listed);

      expect(result, DeleteRecordingResult.failed);
      expect(await realLocal.getRecordingById('loc-f'), before);
      expect(file.readAsStringSync(), 'audio-bytes');
      expect(shownIn(container), ['loc-f']);
    });

    test('a second tap on «Excluir» waits for the first and answers after '
        'it', () async {
      await insertRow(id: 'loc-d', localFilePath: seedFile('d.m4a').path);
      final container = realContainer();
      addTearDown(container.dispose);
      final notifier = await seeded(container, const []);
      final listed = container
          .read(recordingsListNotifierProvider)
          .recordings
          .single;
      final answers = <DeleteRecordingResult>[];

      await Future.wait([
        notifier.deleteRecording(listed).then(answers.add),
        notifier.deleteRecording(listed).then(answers.add),
      ]);

      expect(answers, [
        DeleteRecordingResult.ok,
        DeleteRecordingResult.alreadyGone,
      ]);
    });

    test('two deletes at once that cannot reach the trash both fail and the '
        'recording stays', () async {
      await insertRow(id: 'loc-k', localFilePath: seedFile('k.m4a').path);
      File('${tmpDir.path}/.trash').writeAsStringSync('not a folder');
      final container = realContainer();
      addTearDown(container.dispose);
      final notifier = await seeded(container, const []);
      final listed = container
          .read(recordingsListNotifierProvider)
          .recordings
          .single;

      final results = await Future.wait([
        notifier.deleteRecording(listed),
        notifier.deleteRecording(listed),
      ]);

      expect(results, [
        DeleteRecordingResult.failed,
        DeleteRecordingResult.failed,
      ]);
      expect(await realLocal.getRecordingById('loc-k'), isNotNull);
      expect(shownIn(container), ['loc-k']);
    });

    test(
      'online, «Desfazer» shows the recording before the server answers',
      () async {
        await insertRow(id: 'keep', localFilePath: '');
        await insertRow(id: 'loc-s', localFilePath: seedFile('s.m4a').path);
        final container = realContainer();
        addTearDown(container.dispose);
        final notifier = await seeded(container, const []);
        final listed = container
            .read(recordingsListNotifierProvider)
            .recordings
            .firstWhere((r) => r.id == 'loc-s');
        await notifier.deleteRecording(listed);
        final slow = Completer<List<ServerRecording>>();
        serveAgain(() => slow.future);

        final undone = notifier.undoDelete('loc-s');
        await Future.any([
          undone,
          Future<void>.delayed(const Duration(seconds: 2)),
        ]);
        final before = shownIn(container);
        slow.complete(const []);
        await undone;
        await pumpEventQueue();

        expect(before.toSet(), {'keep', 'loc-s'});
      },
    );

    test('«Desfazer» in «Esperando» shows the recording again', () async {
      await insertRow(id: 'loc-w', localFilePath: seedFile('w.m4a').path);
      final container = realContainer();
      addTearDown(container.dispose);
      final notifier = await seeded(container, const []);
      await notifier.setView(RecordingsView.waiting);
      List<String> shown() => [
        for (final r
            in container.read(recordingsListNotifierProvider).shownRecordings)
          r.id,
      ];
      final listed = container
          .read(recordingsListNotifierProvider)
          .shownRecordings
          .single;

      await notifier.deleteRecording(listed);
      await pumpEventQueue();
      expect(shown(), isEmpty);
      await notifier.undoDelete(listed.id);
      await pumpEventQueue();

      expect(shown(), ['loc-w']);
    });

    test('«Desfazer» gives back the row as it was, its audio byte for byte, '
        'in its old place in the list', () async {
      final file = seedFile('kept.m4a');
      await insertRow(id: 'newer', localFilePath: '');
      await realLocal.updateRecording(
        'newer',
        LocalRecordingsCompanion(recordedAt: Value(DateTime(2026, 3, 1))),
      );
      await realLocal.insertRecording(
        LocalRecordingsCompanion.insert(
          id: 'loc-2',
          projectId: 'proj-1',
          genreId: 'genre-1',
          localFilePath: file.path,
          recordedAt: DateTime(2026, 2, 1),
          userId: const Value('A'),
          title: const Value('Ruth at the well'),
          storytellerId: const Value('st-1'),
          subcategoryId: const Value('sub-1'),
          registerId: const Value('reg-1'),
          description: const Value('Ruth 1:4, told aloud.'),
          durationSeconds: const Value(42.5),
          uploadStatus: const Value('failed'),
          retryCount: const Value(1),
        ),
      );
      await insertRow(id: 'older', localFilePath: '');
      final before = await realLocal.getRecordingById('loc-2');

      final container = realContainer();
      addTearDown(container.dispose);
      final notifier = await seeded(container, const []);
      List<String> shown() => [
        for (final r
            in container.read(recordingsListNotifierProvider).recordings)
          r.id,
      ];
      final order = shown();
      final listed = container
          .read(recordingsListNotifierProvider)
          .recordings
          .firstWhere((r) => r.id == 'loc-2');

      await notifier.deleteRecording(listed);
      final given = await notifier.undoDelete(listed.id);
      await pumpEventQueue();

      expect(given, isTrue);
      expect(await realLocal.getRecordingById('loc-2'), before);
      expect(file.readAsStringSync(), 'audio-bytes');
      expect(trashedAudio(), isEmpty);
      expect(order, ['newer', 'loc-2', 'older']);
      expect(shown(), order);
    });

    test(
      'a send whose create is on the wire stops before the row goes: no '
      'create after the delete, and «Desfazer» puts it back in the queue',
      () async {
        SharedPreferences.setMockInitialValues({});
        final file = seedFile('sending.m4a');
        await realLocal.insertRecording(
          LocalRecordingsCompanion.insert(
            id: 'loc-9',
            projectId: 'proj-1',
            genreId: 'genre-1',
            localFilePath: file.path,
            recordedAt: DateTime(2026, 1, 1),
            userId: const Value('A'),
            description: const Value('Ruth 1:4, told aloud in Hawaiian.'),
            fileSizeBytes: const Value(11),
          ),
        );
        final asked = <String>[];
        final arrived = Completer<void>();
        final answer = Completer<void>();
        final server = MockClient((request) async {
          asked.add('${request.method} ${request.url.path}');
          if (request.url.path != '/api/oc/recordings') {
            return http.Response('Not Found', 404);
          }
          arrived.complete();
          await answer.future;
          return http.Response(
            jsonEncode({
              ...jsonDecode(request.body) as Map<String, dynamic>,
              'id': 'srv-9',
              'user_id': 'A',
              'upload_status': 'local',
              'cleaning_status': 'pending',
            }),
            201,
          );
        });
        final storage = _Storage();
        when(
          () => storage.read(key: any(named: 'key')),
        ).thenAnswer((_) async => 'token');
        final engine = SyncEngineImpl(
          recordingRepo: realLocal,
          storytellerRepo: LocalStorytellerRepository(db),
          connectivity: _Online(),
          client: AuthenticatedClient(client: server, storage: storage),
          recordingApi: api,
          signedInUserId: () => 'A',
        );
        final container = realContainer(engine: engine);
        addTearDown(container.dispose);
        final notifier = await seeded(container, const []);
        final listed = container
            .read(recordingsListNotifierProvider)
            .recordings
            .single;
        final sending = engine.processQueue();
        await arrived.future;

        final result = await notifier.deleteRecording(listed);
        answer.complete();
        await sending;

        expect(result, DeleteRecordingResult.ok);
        expect(asked, ['POST /api/oc/recordings']);
        expect(await realLocal.getRecordingById('loc-9'), isNull);
        expect(trashedAudio(), ['audio-bytes']);

        expect(await notifier.undoDelete(listed.id), isTrue);
        final back = await realLocal.getRecordingById('loc-9');
        expect((back!.uploadStatus, back.serverId), ('local', null));
        expect((await realLocal.getPendingUploadsOf('A')).map((r) => r.id), [
          'loc-9',
        ]);
        expect(file.existsSync(), isTrue);
      },
    );

    test('forbidden: keeps the row, the file, and the list item', () async {
      final file = seedFile('rec.m4a');
      await insertRow(id: 'srv-3', serverId: 'srv-3', localFilePath: file.path);
      when(
        () => api.deleteRecording('srv-3'),
      ).thenThrow(const ForbiddenException());

      final container = realContainer();
      addTearDown(container.dispose);
      final notifier = await seeded(container, [_makeServerRecording('srv-3')]);
      final listed = container
          .read(recordingsListNotifierProvider)
          .recordings
          .single;

      final result = await notifier.deleteRecording(listed);

      expect(result, DeleteRecordingResult.forbidden);
      expect(file.existsSync(), isTrue);
      expect(await realLocal.getRecordingByServerId('srv-3'), isNotNull);
      final state = container.read(recordingsListNotifierProvider);
      expect(state.isLeaving(listed), isFalse);
      expect(state.shownRecordings.map((r) => r.id), ['srv-3']);
    });

    test(
      'remote failure: keeps the row, the file, and the list item',
      () async {
        final file = seedFile('rec.m4a');
        await insertRow(
          id: 'srv-4',
          serverId: 'srv-4',
          localFilePath: file.path,
        );
        const serverErr = ServerException(statusCode: 500, code: 'server_500');
        when(() => api.deleteRecording('srv-4')).thenThrow(serverErr);

        final container = realContainer();
        addTearDown(container.dispose);
        final notifier = await seeded(container, [
          _makeServerRecording('srv-4'),
        ]);
        final listed = container
            .read(recordingsListNotifierProvider)
            .recordings
            .single;

        final result = await notifier.deleteRecording(listed);

        expect(result, DeleteRecordingResult.failed);
        expect(file.existsSync(), isTrue);
        expect(await realLocal.getRecordingByServerId('srv-4'), isNotNull);
        expect(reporter.reported, contains(serverErr));
        final state = container.read(recordingsListNotifierProvider);
        expect(state.isLeaving(listed), isFalse);
        expect(state.shownRecordings.map((r) => r.id), ['srv-4']);
      },
    );

    test('server answers 500: failed, and the row, the file and the list item '
        'are kept', () async {
      final file = seedFile('rec.m4a');
      await insertRow(id: 'srv-6', serverId: 'srv-6', localFilePath: file.path);
      final client = _MockClient();
      when(() => client.get(any())).thenAnswer(
        (_) async => http.Response(
          jsonEncode([
            {
              'id': 'srv-6',
              'project_id': 'proj-1',
              'genre_id': 'genre-1',
              'title': 'Server srv-6',
              'duration_seconds': 30.0,
              'file_size_bytes': 2048,
              'format': 'm4a',
              'upload_status': 'uploaded',
              'cleaning_status': 'none',
              'recorded_at': '2026-02-01T00:00:00Z',
            },
          ]),
          200,
        ),
      );
      when(
        () => client.delete('/api/oc/recordings/srv-6'),
      ).thenAnswer((_) async => http.Response('', 500));

      final container = realContainer(
        apiRepo: RecordingApiRepositoryImpl(
          client: client,
          reporter: const NoopErrorReporter(),
        ),
      );
      addTearDown(container.dispose);
      final notifier = container.read(recordingsListNotifierProvider.notifier);
      await notifier.fetchRecordings();
      final listed = container
          .read(recordingsListNotifierProvider)
          .recordings
          .single;

      final result = await notifier.deleteRecording(listed);

      expect(result, DeleteRecordingResult.failed);
      expect(file.existsSync(), isTrue);
      expect(await realLocal.getRecordingByServerId('srv-6'), isNotNull);
      expect(
        container
            .read(recordingsListNotifierProvider)
            .recordings
            .map((r) => r.id),
        ['srv-6'],
      );
    });

    test(
      'missing audio file path: the file delete is a no-op, the row is still '
      'deleted',
      () async {
        await insertRow(
          id: 'loc-5',
          localFilePath: '${tmpDir.path}/never-created.m4a',
        );

        final container = realContainer();
        addTearDown(container.dispose);
        final notifier = await seeded(container, const []);
        final listed = container
            .read(recordingsListNotifierProvider)
            .recordings
            .single;

        final result = await notifier.deleteRecording(listed);

        expect(result, DeleteRecordingResult.ok);
        expect(await realLocal.getAllRecordings('proj-1'), isEmpty);
      },
    );

    group('the waiting count, offline', () {
      Future<(ProviderContainer, LocalRecordingEntity)> oneWaiting({
        String? serverId,
      }) async {
        SharedPreferences.setMockInitialValues({});
        await realLocal.insertRecording(
          LocalRecordingsCompanion.insert(
            id: 'waiting',
            projectId: 'proj-1',
            genreId: 'genre-1',
            localFilePath: seedFile('waiting.m4a').path,
            recordedAt: DateTime(2026, 1, 1),
            serverId: Value(serverId),
            userId: const Value('u1'),
          ),
        );
        final container = ProviderContainer(
          overrides: [
            signedInAs('u1'),
            recordingApiRepositoryProvider.overrideWithValue(api),
            localRecordingRepositoryProvider.overrideWithValue(realLocal),
            connectivityServiceProvider.overrideWithValue(_Offline()),
            projectNotifierProvider.overrideWith(
              () => _FakeProjectNotifier(
                ProjectState(activeProject: activeProject),
              ),
            ),
            errorReporterProvider.overrideWithValue(reporter),
          ],
        );
        addTearDown(container.dispose);
        container.listen(syncNotifierProvider, (_, _) {});
        await pumpEventQueue();
        expect(container.read(syncNotifierProvider).pendingUploadCount, 1);
        final entity = await realLocal.getRecordingEntityById('waiting');
        return (container, entity!);
      }

      test('a delete counts the recording out', () async {
        final (container, waiting) = await oneWaiting();

        await container
            .read(recordingsListNotifierProvider.notifier)
            .deleteRecording(waiting);
        await pumpEventQueue();

        expect(container.read(syncNotifierProvider).pendingUploadCount, 0);
      });

      for (final refusal in [
        const ForbiddenException(),
        const ServerException(statusCode: 500, code: 'server_500'),
      ]) {
        test('a delete the server refuses (${refusal.runtimeType}) keeps it '
            'counted', () async {
          when(() => api.deleteRecording('srv-w')).thenThrow(refusal);
          final (container, waiting) = await oneWaiting(serverId: 'srv-w');

          await container
              .read(recordingsListNotifierProvider.notifier)
              .deleteRecording(waiting);
          await pumpEventQueue();

          expect(container.read(syncNotifierProvider).pendingUploadCount, 1);
        });
      }
    });
  });

  group('RecordingsListNotifier.fetchRecordings — server-side deletion', () {
    late Directory tmpDir;
    late AppDatabase db;
    late LocalRecordingRepository realLocal;

    setUp(() {
      tmpDir = Directory.systemTemp.createTempSync('eng45_heal_');
      db = AppDatabase.forTesting(NativeDatabase.memory());
      realLocal = LocalRecordingRepository(db);
    });

    tearDown(() async {
      await db.close();
      if (tmpDir.existsSync()) tmpDir.deleteSync(recursive: true);
    });

    // Real Drift repo (in-memory): the reconciliation has to hit the actual row
    // and its audio file, which a mocked repo would only pretend to do.
    ProviderContainer realContainer() => ProviderContainer(
      overrides: [
        recordingApiRepositoryProvider.overrideWithValue(api),
        localRecordingRepositoryProvider.overrideWithValue(realLocal),
        projectNotifierProvider.overrideWith(
          () =>
              _FakeProjectNotifier(ProjectState(activeProject: activeProject)),
        ),
        syncNotifierProvider.overrideWith(
          () => _FakeSyncNotifier(initialOnline: true),
        ),
        errorReporterProvider.overrideWithValue(reporter),
        signedInAs('A'),
      ],
    );

    Future<File> insertRow({
      required String id,
      required String? serverId,
      required String uploadStatus,
      String owner = 'A',
      String? gcsUrl,
    }) async {
      final file = File('${tmpDir.path}/$id.m4a')
        ..writeAsStringSync('audio-bytes');
      await realLocal.insertRecording(
        LocalRecordingsCompanion.insert(
          id: id,
          projectId: 'proj-1',
          genreId: 'genre-1',
          localFilePath: file.path,
          recordedAt: DateTime(2026, 1, 1),
          userId: Value(owner),
          gcsUrl: Value(gcsUrl),
          serverId: Value(serverId),
          uploadStatus: Value(uploadStatus),
        ),
      );
      return file;
    }

    void stubServerPage(List<ServerRecording> page) {
      when(
        () => api.listRecordings(
          'proj-1',
          offset: 0,
          limit: any(named: 'limit'),
          filter: any(named: 'filter'),
        ),
      ).thenAnswer((_) async => page);
    }

    // Absence from a listing only makes a row a candidate; the direct read is
    // what condemns it. Each test stubs the answer its story implies, so no row
    // survives merely because the confirmation was never set up.
    void stubServerDropped(String serverId) {
      when(
        () => api.getRecording(serverId),
      ).thenThrow(const ValidationException(statusCode: 404));
    }

    void stubServerStillHas(String serverId) {
      when(
        () => api.getRecording(serverId),
      ).thenAnswer((_) async => _makeServerRecording(serverId));
    }

    test(
      'a complete unfiltered sweep drops an uploaded row the server no longer '
      'has, row and audio file included',
      () async {
        final file = await insertRow(
          id: 'local-uuid',
          serverId: 'srv-gone',
          uploadStatus: 'uploaded',
        );
        stubServerPage([_makeServerRecording('srv-live')]);
        stubServerDropped('srv-gone');

        final container = realContainer();
        addTearDown(container.dispose);
        await container
            .read(recordingsListNotifierProvider.notifier)
            .fetchRecordings();

        expect(
          container
              .read(recordingsListNotifierProvider)
              .recordings
              .map((r) => r.id),
          ['srv-live'],
        );
        expect(await realLocal.getRecordingById('local-uuid'), isNull);
        expect(file.existsSync(), isFalse);
      },
    );

    test('a cut saved after the server answers 404 keeps the row, its audio '
        'file and its place in the list', () async {
      realLocal = _CutBeforeDelete(db);
      final file = await insertRow(
        id: 'local-uuid',
        serverId: 'srv-gone',
        uploadStatus: 'uploaded',
      );
      stubServerPage([_makeServerRecording('srv-live')]);
      stubServerDropped('srv-gone');

      final container = realContainer();
      addTearDown(container.dispose);
      await container
          .read(recordingsListNotifierProvider.notifier)
          .fetchRecordings();

      expect(
        container
            .read(recordingsListNotifierProvider)
            .recordings
            .map((r) => r.id),
        contains('local-uuid'),
      );
      expect(
        (await realLocal.getRecordingById('local-uuid'))?.uploadStatus,
        'local',
      );
      expect(file.existsSync(), isTrue);
    });

    test('another person\'s new audio waiting to resend survives the sweep '
        'of a recording the server deleted', () async {
      final file = await insertRow(
        id: 'resend-of-b',
        serverId: 'srv-gone',
        uploadStatus: 'local',
        owner: 'B',
        gcsUrl: 'gs://bucket/srv-gone.m4a',
      );
      stubServerPage([_makeServerRecording('srv-live')]);
      stubServerDropped('srv-gone');

      final container = realContainer();
      addTearDown(container.dispose);
      await container
          .read(recordingsListNotifierProvider.notifier)
          .fetchRecordings();

      expect(await realLocal.getRecordingById('resend-of-b'), isNotNull);
      expect(file.existsSync(), isTrue);
    });

    test(
      'a row that never finished uploading survives the same sweep',
      () async {
        // serverId + a non-uploaded status is the shape a reset/retry leaves
        // behind; this device may hold the only copy of the audio (PR #193).
        final file = await insertRow(
          id: 'never-landed',
          serverId: 'srv-gone',
          uploadStatus: 'failed',
        );
        stubServerPage([_makeServerRecording('srv-live')]);
        stubServerDropped('srv-gone');

        final container = realContainer();
        addTearDown(container.dispose);
        await container
            .read(recordingsListNotifierProvider.notifier)
            .fetchRecordings();

        expect(
          container
              .read(recordingsListNotifierProvider)
              .recordings
              .map((r) => r.id),
          contains('never-landed'),
        );
        expect(await realLocal.getRecordingById('never-landed'), isNotNull);
        expect(file.existsSync(), isTrue);
      },
    );

    test(
      'a full page means the sweep is partial: nothing is dropped',
      () async {
        final file = await insertRow(
          id: 'local-uuid',
          serverId: 'srv-gone',
          uploadStatus: 'uploaded',
        );
        stubServerPage(List.generate(50, (i) => _makeServerRecording('s$i')));
        stubServerDropped('srv-gone');

        final container = realContainer();
        addTearDown(container.dispose);
        await container
            .read(recordingsListNotifierProvider.notifier)
            .fetchRecordings();

        final state = container.read(recordingsListNotifierProvider);
        expect(state.hasMore, isTrue);
        expect(state.recordings.map((r) => r.id), contains('local-uuid'));
        expect(await realLocal.getRecordingById('local-uuid'), isNotNull);
        expect(file.existsSync(), isTrue);
      },
    );

    test('an empty server answer is too ambiguous to erase anything', () async {
      // A 200 with an empty list looks the same whether the project is really
      // empty, the caller lost access, or the backend scoped the query wrong.
      final file = await insertRow(
        id: 'local-uuid',
        serverId: 'srv-gone',
        uploadStatus: 'uploaded',
      );
      stubServerPage(const []);
      stubServerDropped('srv-gone');

      final container = realContainer();
      addTearDown(container.dispose);
      await container
          .read(recordingsListNotifierProvider.notifier)
          .fetchRecordings();

      expect(
        container
            .read(recordingsListNotifierProvider)
            .recordings
            .map((r) => r.id),
        contains('local-uuid'),
      );
      expect(await realLocal.getRecordingById('local-uuid'), isNotNull);
      expect(file.existsSync(), isTrue);
    });

    test('a filtered answer that lands after the filter was cleared erases '
        'nothing', () async {
      // The user filters, changes their mind and clears on a slow link. The
      // narrow response arrives last: judged against the filters in state by
      // then (none) it would read as a complete sweep, and the recording it
      // merely excluded would be erased — while still on the server.
      final file = await insertRow(
        id: 'local-uuid',
        serverId: 'srv-gone',
        uploadStatus: 'uploaded',
      );

      final filteredGate = Completer<List<ServerRecording>>();
      when(
        () => api.listRecordings(
          'proj-1',
          offset: 0,
          limit: any(named: 'limit'),
          filter: _by(storytellerId: 'st-1'),
        ),
      ).thenAnswer((_) => filteredGate.future);
      when(
        () => api.listRecordings(
          'proj-1',
          offset: 0,
          limit: any(named: 'limit'),
          filter: noRecordingFilter,
        ),
      ).thenAnswer((_) async => [_makeServerRecording('srv-gone')]);
      stubServerStillHas('srv-gone');

      final container = realContainer();
      addTearDown(container.dispose);
      final notifier = container.read(recordingsListNotifierProvider.notifier);

      final filtered = notifier.setStorytellerFilter('st-1');
      final cleared = notifier.setStorytellerFilter(null);
      await cleared;
      // The stale filtered page resolves last, with no filter left in state.
      filteredGate.complete([_makeServerRecording('srv-other')]);
      await filtered;

      expect(await realLocal.getRecordingById('local-uuid'), isNotNull);
      expect(file.existsSync(), isTrue);
      // The stale filtered page never put the row on trial in the first place.
      verifyNever(() => api.getRecording(any()));
      expect(
        container
            .read(recordingsListNotifierProvider)
            .recordings
            .map((r) => r.id),
        ['srv-gone'],
      );
    });

    test('an active filter narrows the answer: nothing is dropped', () async {
      final file = await insertRow(
        id: 'local-uuid',
        serverId: 'srv-gone',
        uploadStatus: 'uploaded',
      );
      stubServerPage([_makeServerRecording('srv-live')]);
      stubServerStillHas('srv-gone');

      final container = realContainer();
      addTearDown(container.dispose);
      await container
          .read(recordingsListNotifierProvider.notifier)
          .setStorytellerFilter('st-1');

      expect(await realLocal.getRecordingById('local-uuid'), isNotNull);
      expect(file.existsSync(), isTrue);
      // A filtered answer does not even put the rows it excluded on trial.
      verifyNever(() => api.getRecording(any()));
    });
  });

  group('RecordingsListNotifier — paginated server-side deletion', () {
    late Directory tmpDir;
    late AppDatabase db;
    late LocalRecordingRepository realLocal;
    late _SwitchableProjectNotifier projects;

    setUp(() {
      tmpDir = Directory.systemTemp.createTempSync('eng400_heal_');
      db = AppDatabase.forTesting(NativeDatabase.memory());
      realLocal = LocalRecordingRepository(db);
      projects = _SwitchableProjectNotifier(
        ProjectState(activeProject: activeProject),
      );
    });

    tearDown(() async {
      await db.close();
      if (tmpDir.existsSync()) tmpDir.deleteSync(recursive: true);
    });

    // Real Drift repo (in-memory): the reconciliation has to hit the actual row
    // and its audio file, which a mocked repo would only pretend to do.
    ProviderContainer realContainer() => ProviderContainer(
      overrides: [
        recordingApiRepositoryProvider.overrideWithValue(api),
        localRecordingRepositoryProvider.overrideWithValue(realLocal),
        projectNotifierProvider.overrideWith(() => projects),
        syncNotifierProvider.overrideWith(
          () => _FakeSyncNotifier(initialOnline: true),
        ),
        errorReporterProvider.overrideWithValue(reporter),
        signedInAs('A'),
      ],
    );

    Future<File> insertRow({
      required String id,
      required String? serverId,
      required String uploadStatus,
      String projectId = 'proj-1',
    }) async {
      final file = File('${tmpDir.path}/$id.m4a')
        ..writeAsStringSync('audio-bytes');
      await realLocal.insertRecording(
        LocalRecordingsCompanion.insert(
          id: id,
          projectId: projectId,
          genreId: 'genre-1',
          localFilePath: file.path,
          recordedAt: DateTime(2026, 1, 1),
          userId: const Value('A'),
          serverId: Value(serverId),
          uploadStatus: Value(uploadStatus),
        ),
      );
      return file;
    }

    List<ServerRecording> fullPage(String prefix) =>
        List.generate(50, (i) => _makeServerRecording('$prefix$i'));

    void stubPage(
      int offset,
      Future<List<ServerRecording>> Function() answer, {
      String projectId = 'proj-1',
    }) {
      when(
        () => api.listRecordings(
          projectId,
          offset: offset,
          limit: any(named: 'limit'),
          filter: any(named: 'filter'),
        ),
      ).thenAnswer((_) => answer());
    }

    // The sweep only suspects; the direct read is what decides. Every test here
    // stubs it, so a row that survives does so because a guard held, not
    // because the confirmation happened to be unstubbed.
    void stubServerDropped(String serverId) {
      when(
        () => api.getRecording(serverId),
      ).thenThrow(const ValidationException(statusCode: 404));
    }

    void stubServerStillHas(String serverId) {
      when(
        () => api.getRecording(serverId),
      ).thenAnswer((_) async => _makeServerRecording(serverId));
    }

    for (final paged in [false, true]) {
      final pass = paged ? 'loadMore' : 'fetchRecordings';
      test('$pass keeps a first send that ended while it asked about a '
          'deletion', () async {
        await insertRow(
          id: 'first',
          serverId: 'srv-first',
          uploadStatus: 'uploading',
        );
        await insertRow(
          id: 'old',
          serverId: 'srv-old',
          uploadStatus: 'uploaded',
        );
        stubPage(0, () async => fullPage('s').sublist(paged ? 0 : 40));
        stubPage(50, () async => [_makeServerRecording('s50')]);
        final answer = Completer<ServerRecording>();
        var asked = false;
        when(() => api.getRecording('srv-old')).thenAnswer((_) {
          asked = true;
          return answer.future;
        });
        final c = realContainer();
        addTearDown(c.dispose);
        final notifier = c.read(recordingsListNotifierProvider.notifier);
        String? first() => c
            .read(recordingsListNotifierProvider)
            .recordings
            .where((r) => r.id == 'first')
            .firstOrNull
            ?.uploadStatus;
        if (paged) await notifier.fetchRecordings();
        final pending = paged
            ? notifier.loadMore()
            : notifier.fetchRecordings();
        await pumpUntil(() => asked && first() == 'uploading');

        await realLocal.markAsUploaded('first', 'srv-first', null, DateTime(2));
        await pumpUntil(() => first() == 'uploaded');
        answer.complete(_makeServerRecording('srv-old'));
        await pending;

        expect(first(), 'uploaded');
      });
    }

    test(
      'pagination to the last page erases an uploaded row no page showed',
      () async {
        final file = await insertRow(
          id: 'local-uuid',
          serverId: 'srv-gone',
          uploadStatus: 'uploaded',
        );
        stubPage(0, () async => fullPage('s'));
        stubPage(
          50,
          () async =>
              List.generate(10, (i) => _makeServerRecording('s${50 + i}')),
        );
        stubServerDropped('srv-gone');

        final container = realContainer();
        addTearDown(container.dispose);
        final notifier = container.read(
          recordingsListNotifierProvider.notifier,
        );

        await notifier.fetchRecordings();
        await notifier.loadMore();

        expect(await realLocal.getRecordingById('local-uuid'), isNull);
        expect(file.existsSync(), isFalse);
        // A confirmed delete is the feature working, not a failure to report.
        expect(reporter.reported, isEmpty);
        expect(
          container
              .read(recordingsListNotifierProvider)
              .recordings
              .map((r) => r.id),
          isNot(contains('local-uuid')),
        );
      },
    );

    test(
      'a full page mid-pagination erases nothing: more pages may hold it',
      () async {
        final file = await insertRow(
          id: 'local-uuid',
          serverId: 'srv-gone',
          uploadStatus: 'uploaded',
        );
        stubPage(0, () async => fullPage('s'));
        stubPage(50, () async => fullPage('t'));
        stubServerDropped('srv-gone');

        final container = realContainer();
        addTearDown(container.dispose);
        final notifier = container.read(
          recordingsListNotifierProvider.notifier,
        );

        await notifier.fetchRecordings();
        await notifier.loadMore();

        expect(container.read(recordingsListNotifierProvider).hasMore, isTrue);
        expect(await realLocal.getRecordingById('local-uuid'), isNotNull);
        expect(file.existsSync(), isTrue);
      },
    );

    test(
      'a filtered pagination cannot close the sweep the unfiltered page opened',
      () async {
        final file = await insertRow(
          id: 'local-uuid',
          serverId: 'srv-gone',
          uploadStatus: 'uploaded',
        );
        // Unfiltered first page, then the user filters: the filtered pagination
        // that follows never covers the whole project, so the ids collected
        // before the filter must not be reused to judge it.
        when(
          () => api.listRecordings(
            'proj-1',
            offset: 0,
            limit: any(named: 'limit'),
            filter: noRecordingFilter,
          ),
        ).thenAnswer((_) async => fullPage('s'));
        when(
          () => api.listRecordings(
            'proj-1',
            offset: 0,
            limit: any(named: 'limit'),
            filter: _by(storytellerId: 'st-1'),
          ),
        ).thenAnswer((_) async => fullPage('f'));
        stubPage(
          50,
          () async =>
              List.generate(5, (i) => _makeServerRecording('f${50 + i}')),
        );
        stubServerDropped('srv-gone');

        final container = realContainer();
        addTearDown(container.dispose);
        final notifier = container.read(
          recordingsListNotifierProvider.notifier,
        );

        await notifier.fetchRecordings();
        await notifier.setStorytellerFilter('st-1');
        await notifier.loadMore();

        expect(await realLocal.getRecordingById('local-uuid'), isNotNull);
        expect(file.existsSync(), isTrue);
      },
    );

    test(
      'a project switch mid-pagination puts no row of the new project on trial',
      () async {
        final file = await insertRow(
          id: 'other-project-row',
          serverId: 'srv-p2',
          uploadStatus: 'uploaded',
          projectId: 'proj-2',
        );
        stubServerStillHas('srv-p2');
        stubPage(0, () async => fullPage('s'));
        stubPage(
          50,
          () async => [_makeServerRecording('p2-a')],
          projectId: 'proj-2',
        );

        final container = realContainer();
        addTearDown(container.dispose);
        final notifier = container.read(
          recordingsListNotifierProvider.notifier,
        );

        await notifier.fetchRecordings();
        projects.switchTo(
          const Project(id: 'proj-2', name: 'Other', languageId: 'en'),
        );
        await notifier.loadMore();

        expect(
          await realLocal.getRecordingById('other-project-row'),
          isNotNull,
        );
        expect(file.existsSync(), isTrue);
        verifyNever(() => api.getRecording(any()));
      },
    );

    test(
      'a row that never finished uploading survives the paginated sweep',
      () async {
        final file = await insertRow(
          id: 'never-landed',
          serverId: 'srv-gone',
          uploadStatus: 'failed',
        );
        stubPage(0, () async => fullPage('s'));
        stubPage(50, () async => [_makeServerRecording('s50')]);
        stubServerDropped('srv-gone');

        final container = realContainer();
        addTearDown(container.dispose);
        final notifier = container.read(
          recordingsListNotifierProvider.notifier,
        );

        await notifier.fetchRecordings();
        await notifier.loadMore();

        expect(await realLocal.getRecordingById('never-landed'), isNotNull);
        expect(file.existsSync(), isTrue);
      },
    );

    test('an empty last page still closes the sweep the earlier pages '
        'proved', () async {
      // A project whose count is an exact multiple of the page size always ends
      // on an empty page, so refusing to close on one would leave it forever
      // unhealable. Unlike an empty page zero, this one follows a substantive
      // page in the same scope: the server already showed the query is
      // authorised and well scoped.
      final file = await insertRow(
        id: 'local-uuid',
        serverId: 'srv-gone',
        uploadStatus: 'uploaded',
      );
      stubPage(0, () async => fullPage('s'));
      stubPage(50, () async => const []);
      stubServerDropped('srv-gone');

      final container = realContainer();
      addTearDown(container.dispose);
      final notifier = container.read(recordingsListNotifierProvider.notifier);

      await notifier.fetchRecordings();
      await notifier.loadMore();

      expect(await realLocal.getRecordingById('local-uuid'), isNull);
      expect(file.existsSync(), isFalse);
    });

    test('a superseded fetch does not hand its page to the live sweep', () async {
      // Two refreshes overlap; the stale one resolves last. Its list is already
      // discarded by the generation check, but its ids must not become the
      // sweep the live pagination is completing — the recordings only the newer
      // page listed would then read as deleted.
      final file = await insertRow(
        id: 'local-uuid',
        serverId: 'srv-only-in-newer',
        uploadStatus: 'uploaded',
      );
      final staleGate = Completer<List<ServerRecording>>();
      final firstPages = <Future<List<ServerRecording>>>[
        staleGate.future,
        Future.value([
          _makeServerRecording('srv-only-in-newer'),
          ...List.generate(49, (i) => _makeServerRecording('b$i')),
        ]),
      ];
      var call = 0;
      stubPage(0, () => firstPages[call++]);
      stubPage(50, () async => [_makeServerRecording('b50')]);
      stubServerStillHas('srv-only-in-newer');

      final container = realContainer();
      addTearDown(container.dispose);
      final notifier = container.read(recordingsListNotifierProvider.notifier);

      final stale = notifier.fetchRecordings();
      final live = notifier.fetchRecordings();
      await live;
      staleGate.complete(fullPage('a'));
      await stale;

      await notifier.loadMore();

      expect(await realLocal.getRecordingById('local-uuid'), isNotNull);
      expect(file.existsSync(), isTrue);
      verifyNever(() => api.getRecording(any()));
    });

    test('a refresh during the sweep leaves the erase to the next one', () async {
      // The generation moves synchronously at the top of fetchRecordings, while
      // the erase runs on for a local read plus a round trip per candidate. The
      // list this loadMore is building is already condemned by the refresh, so
      // erasing now would take rows off the device that the screen goes on
      // showing until something else reloads it.
      final row = LocalRecording(
        id: 'local-uuid',
        reviewFlagsJson: '[]',
        // The metadata outbox defaults (ENG-403): this row owes the server no edit.
        metadataSyncStatus: 'synced',
        pendingMetadataJson: '[]',
        metadataRetryCount: 0,
        projectId: 'proj-1',
        genreId: 'genre-1',
        durationSeconds: 30.0,
        fileSizeBytes: 1024,
        format: 'm4a',
        localFilePath: '',
        uploadStatus: 'uploaded',
        serverId: 'srv-gone',
        cleaningStatus: 'none',
        recordedAt: DateTime(2026, 1, 1),
        createdAt: DateTime(2026, 1, 1),
        retryCount: 0,
        uploadedBytes: 0,
      );
      var localReads = 0;
      final sweepRead = Completer<List<LocalRecording>>();
      when(() => local.getAllRecordings('proj-1')).thenAnswer((_) {
        localReads++;
        // Reads: device-first, the numbers', merge, then the sweep's own,
        // which the refresh interrupts.
        return localReads == 4 ? sweepRead.future : Future.value([row]);
      });
      when(() => local.deleteRecording(any())).thenAnswer((_) async => true);
      stubPage(0, () async => fullPage('s'));
      stubPage(50, () async => [_makeServerRecording('s50')]);
      stubServerDropped('srv-gone');

      final container = makeContainer(online: true);
      addTearDown(container.dispose);
      final notifier = container.read(recordingsListNotifierProvider.notifier);

      await notifier.fetchRecordings();
      final paging = notifier.loadMore();
      await pumpUntil(() => localReads >= 4);
      final refresh = notifier.fetchRecordings();
      sweepRead.complete([row]);
      await paging;
      await refresh;

      verifyNever(() => local.deleteRecording(any()));
    });

    test('a candidate the server could not be reached about is kept', () async {
      // Only a 404 is an answer. A link that drops mid-confirmation says
      // nothing about the recording, and guessing costs the row.
      final file = await insertRow(
        id: 'local-uuid',
        serverId: 'srv-gone',
        uploadStatus: 'uploaded',
      );
      stubPage(0, () async => fullPage('s'));
      stubPage(50, () async => [_makeServerRecording('s50')]);
      when(
        () => api.getRecording('srv-gone'),
      ).thenThrow(const NetworkException());

      final container = realContainer();
      addTearDown(container.dispose);
      final notifier = container.read(recordingsListNotifierProvider.notifier);

      await notifier.fetchRecordings();
      await notifier.loadMore();

      expect(await realLocal.getRecordingById('local-uuid'), isNotNull);
      expect(file.existsSync(), isTrue);
      // Silence here would switch healing off for good with nothing in
      // telemetry to say so (ENG-102).
      expect(reporter.reported, contains(isA<NetworkException>()));
    });

    test(
      'a refresh mid-confirmation drops the confirmations still queued',
      () async {
        // The confirmations are bounded, so a backlog waits its turn; a refresh
        // means this sweep's work is already discarded, and on a link with no
        // response timeout that queue is what turns a spinner into minutes.
        final rows = <File>[];
        for (var i = 0; i < 8; i++) {
          rows.add(
            await insertRow(
              id: 'cand-$i',
              serverId: 'srv-c$i',
              uploadStatus: 'uploaded',
            ),
          );
        }
        stubPage(0, () async => fullPage('s'));
        stubPage(50, () async => [_makeServerRecording('s50')]);
        var asked = 0;
        final held = Completer<ServerRecording>();
        when(() => api.getRecording(any())).thenAnswer((_) {
          asked++;
          return held.future;
        });

        final container = realContainer();
        addTearDown(container.dispose);
        final notifier = container.read(
          recordingsListNotifierProvider.notifier,
        );

        await notifier.fetchRecordings();
        final paging = notifier.loadMore();
        await pumpUntil(() => asked > 0);
        final inFlight = asked;

        final refresh = notifier.fetchRecordings();
        // The in-flight confirmations come back positive, so the refresh is the
        // only thing standing between these rows and deletion.
        held.completeError(const ValidationException(statusCode: 404));
        await paging;
        await refresh;

        // Whatever was already in flight finishes; the rest is never asked.
        expect(asked, inFlight);
        expect(asked, lessThan(rows.length));
        for (var i = 0; i < rows.length; i++) {
          expect(await realLocal.getRecordingById('cand-$i'), isNotNull);
          expect(rows[i].existsSync(), isTrue);
        }
      },
    );

    test(
      'an upload that lands mid-pagination is not read as a deletion',
      () async {
        // The queue finishes while the user scrolls. The row gains its serverId
        // after page 0 was already read, and the server sorts newest first, so
        // the recording belongs to a window that has been consumed: it shows up
        // on no page of this sweep while being perfectly present on the server.
        final file = await insertRow(
          id: 'just-uploaded',
          serverId: null,
          uploadStatus: 'uploading',
        );
        stubPage(0, () async => fullPage('s'));
        stubPage(
          50,
          () async =>
              List.generate(10, (i) => _makeServerRecording('s${50 + i}')),
        );
        stubServerStillHas('srv-late');

        final container = realContainer();
        addTearDown(container.dispose);
        final notifier = container.read(
          recordingsListNotifierProvider.notifier,
        );

        await notifier.fetchRecordings();
        await realLocal.updateRecording(
          'just-uploaded',
          const LocalRecordingsCompanion(
            serverId: Value('srv-late'),
            uploadStatus: Value('uploaded'),
          ),
        );
        await notifier.loadMore();

        expect(await realLocal.getRecordingById('just-uploaded'), isNotNull);
        expect(file.existsSync(), isTrue);
      },
    );

    test('a row the offset window skipped is not read as a deletion', () async {
      // An admin deletes srv-7 between the two requests, so everything after it
      // shifts one position and the offset=50 window opens at srv-51. srv-50 is
      // never returned by any page, and it was never deleted.
      final file = await insertRow(
        id: 'skipped-row',
        serverId: 'srv-50',
        uploadStatus: 'uploaded',
      );
      stubPage(
        0,
        () async => List.generate(50, (i) => _makeServerRecording('srv-$i')),
      );
      stubPage(
        50,
        () async =>
            List.generate(9, (i) => _makeServerRecording('srv-${51 + i}')),
      );
      stubServerStillHas('srv-50');

      final container = realContainer();
      addTearDown(container.dispose);
      final notifier = container.read(recordingsListNotifierProvider.notifier);

      await notifier.fetchRecordings();
      await notifier.loadMore();

      expect(await realLocal.getRecordingById('skipped-row'), isNotNull);
      expect(file.existsSync(), isTrue);
    });

    test('a sweep left open by an earlier visit cannot condemn what arrived '
        'since', () async {
      // The notifier outlives the screen (no autoDispose) and the screen reuses
      // its State across tab switches and deep links, so initState does not run
      // again: a sweep opened on one visit is still open on the next, and the
      // page that closes it can be pages and minutes apart from the one that
      // opened it. A recording made in between belongs to the consumed window.
      stubPage(0, () async => fullPage('s'));
      stubPage(50, () async => fullPage('t'));

      final container = realContainer();
      addTearDown(container.dispose);
      final notifier = container.read(recordingsListNotifierProvider.notifier);

      await notifier.fetchRecordings();
      await notifier.loadMore();

      // The user leaves, records and uploads, and comes back to the same State.
      final file = await insertRow(
        id: 'recorded-between-visits',
        serverId: 'srv-new',
        uploadStatus: 'uploaded',
      );
      stubServerStillHas('srv-new');
      stubPage(100, () async => [_makeServerRecording('u0')]);

      await notifier.loadMore();

      expect(
        await realLocal.getRecordingById('recorded-between-visits'),
        isNotNull,
      );
      expect(file.existsSync(), isTrue);
    });
  });

  group('error reporting', () {
    test(
      'reports the server-fetch failure before falling back to local',
      () async {
        final boom = Exception('server boom');
        when(
          () => api.listRecordings(
            'proj-1',
            offset: 0,
            limit: any(named: 'limit'),
            filter: any(named: 'filter'),
          ),
        ).thenThrow(boom);
        when(
          () => local.getAllRecordings('proj-1'),
        ).thenAnswer((_) async => [_makeRecording('local-1')]);

        final container = makeContainer(online: true);
        addTearDown(container.dispose);
        await container
            .read(recordingsListNotifierProvider.notifier)
            .fetchRecordings();

        final state = container.read(recordingsListNotifierProvider);
        expect(state.recordings.map((r) => r.id), ['local-1']);
        expect(reporter.reported, contains(boom));
        expect(reporter.stackTraces.last, isNotNull);
      },
    );

    test('reports an unexpected server-fetch failure but suppresses '
        'UnauthorizedException', () async {
      // Control: a non-401 failure on this path IS reported.
      when(
        () => api.listRecordings(
          'proj-1',
          offset: 0,
          limit: any(named: 'limit'),
          filter: any(named: 'filter'),
        ),
      ).thenThrow(Exception('boom'));
      when(
        () => local.getAllRecordings('proj-1'),
      ).thenAnswer((_) async => const []);

      final container = makeContainer(online: true);
      addTearDown(container.dispose);
      final notifier = container.read(recordingsListNotifierProvider.notifier);
      await notifier.fetchRecordings();
      expect(reporter.reported, isNotEmpty);

      // A 401 on the same path is suppressed — not vacuously: we just proved
      // the path reports.
      reporter.reported.clear();
      when(
        () => api.listRecordings(
          'proj-1',
          offset: 0,
          limit: any(named: 'limit'),
          filter: any(named: 'filter'),
        ),
      ).thenThrow(const UnauthorizedException());
      await notifier.fetchRecordings();
      expect(reporter.reported, isEmpty);
    });

    test('reports a loadMore pagination failure', () async {
      when(
        () => api.listRecordings(
          'proj-1',
          offset: 0,
          limit: any(named: 'limit'),
          filter: any(named: 'filter'),
        ),
      ).thenAnswer(
        (_) async => List.generate(50, (i) => _makeServerRecording('s$i')),
      );
      when(
        () => local.getAllRecordings('proj-1'),
      ).thenAnswer((_) async => const []);

      final container = makeContainer(online: true);
      addTearDown(container.dispose);
      final notifier = container.read(recordingsListNotifierProvider.notifier);
      await notifier.fetchRecordings();

      final boom = Exception('page boom');
      when(
        () => api.listRecordings(
          'proj-1',
          offset: 50,
          limit: any(named: 'limit'),
          filter: any(named: 'filter'),
        ),
      ).thenThrow(boom);
      await notifier.loadMore();

      expect(reporter.reported, contains(boom));
      expect(
        container.read(recordingsListNotifierProvider).isLoadingMore,
        isFalse,
      );
    });

    test('reports a local-read failure during the online merge', () async {
      final boom = Exception('local read boom');
      when(
        () => api.listRecordings(
          'proj-1',
          offset: 0,
          limit: any(named: 'limit'),
          filter: any(named: 'filter'),
        ),
      ).thenAnswer((_) async => [_makeServerRecording('srv-1')]);
      when(() => local.getAllRecordings('proj-1')).thenThrow(boom);

      final container = makeContainer(online: true);
      addTearDown(container.dispose);
      await container
          .read(recordingsListNotifierProvider.notifier)
          .fetchRecordings();

      final state = container.read(recordingsListNotifierProvider);
      expect(state.recordings.any((r) => r.id == 'srv-1'), isTrue);
      expect(reporter.reported, contains(boom));
    });

    test('reports a local-read failure while offline', () async {
      final boom = Exception('offline local boom');
      when(() => local.getAllRecordings('proj-1')).thenThrow(boom);

      final container = makeContainer(online: false);
      addTearDown(container.dispose);
      await container
          .read(recordingsListNotifierProvider.notifier)
          .fetchRecordings();

      expect(reporter.reported, contains(boom));
      expect(container.read(recordingsListNotifierProvider).isLoading, isFalse);
    });
  });

  group('whose recordings show (ENG-3308)', () {
    late AppDatabase db;
    late LocalRecordingRepository device;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      device = LocalRecordingRepository(db);
    });

    tearDown(() => db.close());

    Future<void> recorded(
      String id,
      String owner, {
      String? serverId,
      String? editedBy,
      String? status,
      String? gcsUrl,
    }) => device.insertRecording(
      LocalRecordingsCompanion.insert(
        id: id,
        projectId: 'proj-1',
        genreId: 'genre-1',
        localFilePath: '/tmp/$id.m4a',
        recordedAt: DateTime(2026, 1, 1),
        userId: Value(owner),
        serverId: Value(serverId),
        uploadStatus: Value(
          status ?? (serverId == null ? 'local' : 'uploaded'),
        ),
        gcsUrl: Value(gcsUrl),
        metadataSyncStatus: Value(
          editedBy == null
              ? MetadataSyncStatus.synced
              : MetadataSyncStatus.pending,
        ),
        pendingMetadataJson: Value(
          encodePendingMetadataFields({
            if (editedBy != null) PendingMetadataField.title,
          }),
        ),
        metadataEditedByUserId: Value(editedBy),
      ),
    );

    Future<Map<String, LocalRecordingEntity>> listOf(String person) async {
      final c = makeContainer(online: false, device: device, signedIn: person);
      addTearDown(c.dispose);
      await c.read(metadataOutboxProvider.future);
      await c.read(recordingsListNotifierProvider.notifier).fetchRecordings();
      return {
        for (final r in c.read(recordingsListNotifierProvider).recordings)
          r.id: r,
      };
    }

    test(
      'another person\'s recording shows only once the server has it',
      () async {
        await recorded('a-unsent', 'A');
        await recorded('b-unsent', 'B');
        await recorded('b-sent', 'B', serverId: 'srv-b');

        expect(
          (await listOf('A')).keys,
          unorderedEquals(['a-unsent', 'b-sent']),
        );
        expect(
          (await listOf('B')).keys,
          unorderedEquals(['b-unsent', 'b-sent']),
        );
      },
    );

    test('a server id alone never shows another person\'s recording', () async {
      for (final status in ['local', 'failed', 'uploading']) {
        await recorded('b-$status', 'B', serverId: 's-$status', status: status);
      }

      expect((await listOf('A')).keys, isEmpty);
    });

    test('a new audio waiting keeps the recording for all and its mark for '
        'who made it', () async {
      for (final maker in ['A', 'B']) {
        await recorded(
          'by-$maker',
          'B',
          serverId: 's-$maker',
          status: 'local',
          gcsUrl: 'gs://bucket/s-$maker.m4a',
          editedBy: maker,
        );
      }

      Future<Map<String, String>> statusesFor(String person) async => {
        for (final r in (await listOf(person)).values) r.id: r.uploadStatus,
      };

      expect(await statusesFor('A'), {'by-A': 'local', 'by-B': 'uploaded'});
      expect(await statusesFor('B'), {'by-A': 'uploaded', 'by-B': 'local'});
    });

    test('an edit waiting is marked only for who made it', () async {
      await recorded('b-sent', 'B', serverId: 'srv-b', editedBy: 'B');

      expect(
        (await listOf('B'))['b-sent']!.metadataSyncStatus,
        MetadataSyncStatus.pending,
      );
      expect(
        (await listOf('A'))['b-sent']!.metadataSyncStatus,
        MetadataSyncStatus.synced,
      );
    });

    test(
      'the next person never sees the last one\'s unsent recordings',
      () async {
        await recorded('a-unsent', 'A');
        await recorded('a-sent', 'A', serverId: 'srv-a');
        final c = makeContainer(online: false, device: device, signedIn: 'A');
        addTearDown(c.dispose);
        final list = c.read(recordingsListNotifierProvider.notifier);
        await list.fetchRecordings();
        final shown = <String>{};
        c.listen(
          recordingsListNotifierProvider,
          (_, s) => shown.addAll(s.recordings.map((r) => r.id)),
        );

        (c.read(authNotifierProvider.notifier) as SignedInAs).switchTo('B');
        await list.fetchRecordings();

        expect(shown, isNot(contains('a-unsent')));
        expect(
          c.read(recordingsListNotifierProvider).recordings.map((r) => r.id),
          ['a-sent'],
        );
      },
    );
  });

  group('views', () {
    late AppDatabase db;
    late LocalRecordingRepository realLocal;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      realLocal = LocalRecordingRepository(db);
    });

    tearDown(() => db.close());

    ProviderContainer viewsContainer() =>
        makeContainer(online: true, device: realLocal);

    Future<void> onDevice(
      String id, {
      String uploadStatus = 'local',
      String? storytellerId = 'teller-1',
      String? serverId,
      String reviewFlagsJson = '[]',
      String metadataSyncStatus = 'synced',
    }) => realLocal.insertRecording(
      LocalRecordingsCompanion.insert(
        id: id,
        projectId: 'proj-1',
        genreId: 'genre-1',
        registerId: const Value('register-1'),
        description: const Value('A story about the river and the fish'),
        storytellerId: Value(storytellerId),
        localFilePath: '/nowhere/$id.m4a',
        recordedAt: DateTime(2026, 1, 1),
        userId: const Value('A'),
        serverId: Value(serverId),
        uploadStatus: Value(uploadStatus),
        reviewFlagsJson: Value(reviewFlagsJson),
        metadataSyncStatus: Value(metadataSyncStatus),
      ),
    );

    const noTeller = '[{"code": "missing_storyteller", "origin": "system"}]';

    void onServer({
      required bool anyMissing,
      required Future<List<ServerRecording>> Function() answer,
    }) => when(
      () => api.listRecordings(
        'proj-1',
        offset: 0,
        limit: any(named: 'limit'),
        filter: any(named: 'filter'),
        anyReviewFlag: anyMissing,
      ),
    ).thenAnswer((_) => answer());

    void missingOnServer(int total) => when(
      () => api.countRecordings('proj-1', anyReviewFlag: true),
    ).thenAnswer((_) async => total);

    Set<String> shownIds(ProviderContainer c) => {
      for (final r in c.read(recordingsListNotifierProvider).shownRecordings)
        r.id,
    };

    test('a divided original leaves the list with the split and stays out '
        'after a refresh, while its removal waits', () async {
      await onDevice('r1', uploadStatus: 'uploaded', serverId: 'srv-r1');
      onServer(
        anyMissing: false,
        answer: () async => [
          _makeServerRecording('srv-r1'),
          _makeServerRecording('srv-other'),
        ],
      );
      final c = viewsContainer();
      addTearDown(c.dispose);
      final list = c.read(recordingsListNotifierProvider.notifier);
      await list.fetchRecordings();
      expect(shownIds(c), {'srv-r1', 'srv-other'});

      await realLocal.splitRecordingReplacingParent(
        parent: (await realLocal.getRecordingEntityById('r1'))!,
        segments: const [
          SplitSegmentSpec(
            id: 'part',
            title: 'part',
            localFilePath: '/nowhere/part.m4a',
            durationSeconds: 5,
            fileSizeBytes: 8,
          ),
        ],
        owner: 'A',
      );
      await pumpUntil(() => !shownIds(c).contains('srv-r1'));
      await list.fetchRecordings();

      expect(shownIds(c), {'part', 'srv-other'});
    });

    test('an audio replaced while a finished send is read again stays to be '
        'sent', () async {
      final slow = _SlowRead(db);
      await onDevice('r1', uploadStatus: 'uploading');
      onServer(anyMissing: false, answer: () async => []);
      missingOnServer(0);
      final c = makeContainer(online: true, device: slow);
      addTearDown(c.dispose);
      String status() =>
          c.read(recordingsListNotifierProvider).recordings.single.uploadStatus;
      await c.read(recordingsListNotifierProvider.notifier).fetchRecordings();
      await pumpUntil(
        () => c.read(unsettledUploadsProvider).valueOrNull?['r1'] != null,
      );

      final read = slow.hold = Completer<void>();
      await slow.markAsUploaded('r1', 'srv-1', null, DateTime(2026, 1, 2));
      await pumpUntil(() => slow.waiting);
      await slow.resetRetryCount('r1');
      await pumpUntil(() => status() == 'local');
      read.complete();
      for (var turn = 0; turn < 20; turn++) {
        await Future<void>.delayed(Duration.zero);
      }

      expect(status(), 'local');
    });

    test('«Esperando» follows a send that starts again and ends', () async {
      await onDevice('r1', uploadStatus: 'failed_exhausted');
      onServer(anyMissing: false, answer: () async => []);
      missingOnServer(0);
      final c = viewsContainer();
      addTearDown(c.dispose);
      RecordingsListState list() => c.read(recordingsListNotifierProvider);
      await c
          .read(recordingsListNotifierProvider.notifier)
          .setView(RecordingsView.waiting);
      await pumpUntil(() => list().device.isNotEmpty);
      expect(list().waitingCount, 0);

      await realLocal.resetRetryCount('r1');
      await pumpUntil(() => list().waitingCount == 1);
      await realLocal.markAsUploaded('r1', 'srv-1', null, DateTime(2026, 1, 2));
      await pumpUntil(() => list().waitingCount == 0);

      expect(list().device.single.uploadStatus, 'uploaded');
    });

    test('a recording only on the device leaves the block as its send starts '
        'again, then reads sent', () async {
      await onDevice('r1', uploadStatus: 'failed_exhausted');
      onServer(anyMissing: false, answer: () async => []);
      missingOnServer(0);
      final c = viewsContainer();
      addTearDown(c.dispose);
      RecordingsListState list() => c.read(recordingsListNotifierProvider);
      await c.read(recordingsListNotifierProvider.notifier).fetchRecordings();
      expect([for (final r in list().needsYou) r.id], ['r1']);

      await realLocal.markAsUploading('r1');
      await pumpUntil(() => list().needsYou.isEmpty);

      expect(
        [for (final r in list().listed) (r.id, r.uploadStatus)],
        [('r1', 'uploading')],
      );

      await realLocal.markAsUploaded('r1', 'srv-1', null, DateTime(2026, 1, 2));
      await pumpUntil(() => list().listed.single.uploadStatus == 'uploaded');
    });

    test('«Falta algo» lists the server\'s flagged recordings and the '
        'never-sent ones missing a detail, and counts each once', () async {
      onServer(
        anyMissing: true,
        answer: () async => [
          _makeServerRecording('srv-1'),
          _makeServerRecording('srv-2'),
        ],
      );
      missingOnServer(4);
      await onDevice('no-teller', storytellerId: null);
      await onDevice('complete');
      await onDevice(
        'sent',
        uploadStatus: 'uploaded',
        serverId: 'srv-sent',
        reviewFlagsJson: noTeller,
      );
      await onDevice(
        'resending',
        uploadStatus: 'failed',
        serverId: 'srv-resending',
        reviewFlagsJson: noTeller,
      );
      final container = viewsContainer();
      addTearDown(container.dispose);

      await container
          .read(recordingsListNotifierProvider.notifier)
          .setView(RecordingsView.missing);

      expect(shownIds(container), {'srv-1', 'srv-2', 'no-teller'});
      expect(container.read(recordingsListNotifierProvider).missingCount, 5);
    });

    test('«Tudo» totals the server\'s recordings and the never-sent ones '
        'on this device', () async {
      onServer(
        anyMissing: false,
        answer: () async => [_makeServerRecording('srv-1')],
      );
      when(() => api.countRecordings('proj-1')).thenAnswer((_) async => 41);
      await onDevice('never-sent');
      await onDevice('sent', uploadStatus: 'uploaded', serverId: 'srv-1');
      final container = viewsContainer();
      addTearDown(container.dispose);

      await container
          .read(recordingsListNotifierProvider.notifier)
          .fetchRecordings();
      await pumpUntil(
        () => container.read(recordingsListNotifierProvider).viewTotal != null,
      );

      expect(container.read(recordingsListNotifierProvider).viewTotal, 42);
    });

    test('«Falta algo» shows its list before its number, and without '
        'one', () async {
      final total = Completer<int>();
      onServer(
        anyMissing: true,
        answer: () async => [_makeServerRecording('srv-1')],
      );
      when(
        () => api.countRecordings('proj-1', anyReviewFlag: true),
      ).thenAnswer((_) => total.future);
      final container = viewsContainer();
      addTearDown(container.dispose);

      await container
          .read(recordingsListNotifierProvider.notifier)
          .setView(RecordingsView.missing);
      expect(shownIds(container), {'srv-1'});

      total.completeError(Exception('count failed'));
      await pumpUntil(() => reporter.reported.isNotEmpty);

      expect(shownIds(container), {'srv-1'});
      expect(
        container.read(recordingsListNotifierProvider).missingCount,
        isNull,
      );
    });

    test('offline, «Falta algo» lists what the device holds for it', () async {
      await onDevice('no-teller', storytellerId: null);
      await onDevice('complete');
      final container = makeContainer(online: false, device: realLocal);
      addTearDown(container.dispose);

      await container
          .read(recordingsListNotifierProvider.notifier)
          .setView(RecordingsView.missing);

      expect(shownIds(container), {'no-teller'});
    });

    test('«Esperando» lists what this phone will still send by itself, and a '
        'never-sent recording missing a detail is in both views', () async {
      onServer(anyMissing: false, answer: () async => const []);
      onServer(anyMissing: true, answer: () async => const []);
      missingOnServer(0);
      await onDevice('local', storytellerId: null);
      await onDevice('uploading', uploadStatus: 'uploading');
      await onDevice('failed', uploadStatus: 'failed');
      await onDevice('conflict', uploadStatus: 'failed_conflict');
      await onDevice('sent', uploadStatus: 'uploaded', serverId: 'srv-sent');
      final container = viewsContainer();
      addTearDown(container.dispose);
      final notifier = container.read(recordingsListNotifierProvider.notifier);

      await notifier.setView(RecordingsView.waiting);

      expect(shownIds(container), {'local', 'uploading', 'failed'});
      expect(container.read(recordingsListNotifierProvider).waitingCount, 3);

      await notifier.setView(RecordingsView.missing);

      expect(shownIds(container), {'local'});
    });

    Set<String> listedIds(ProviderContainer c) => {
      for (final r in c.read(recordingsListNotifierProvider).listed) r.id,
    };

    Set<String> needsYouIds(ProviderContainer c) => {
      for (final r in c.read(recordingsListNotifierProvider).needsYou) r.id,
    };

    test('«Tudo» gives the recordings that need the person to the block and '
        'leaves them out of the list', () async {
      await onDevice('plain');
      await onDevice('stopped', uploadStatus: 'failed_conflict');
      await onDevice('sent', uploadStatus: 'uploaded', serverId: 'srv-sent');
      final container = makeContainer(online: false, device: realLocal);
      addTearDown(container.dispose);

      await container
          .read(recordingsListNotifierProvider.notifier)
          .fetchRecordings();

      expect(needsYouIds(container), {'stopped'});
      expect(listedIds(container), {'plain', 'sent'});
    });

    test('«Tudo» keeps a stopped recording being deleted in the list while '
        'it leaves, and out of the block', () async {
      await onDevice('plain');
      await onDevice('stopped', uploadStatus: 'failed_conflict');
      final container = makeContainer(online: false, device: realLocal);
      addTearDown(container.dispose);
      await container
          .read(recordingsListNotifierProvider.notifier)
          .fetchRecordings();

      final leaving = container
          .read(recordingsListNotifierProvider)
          .copyWith(leaving: {'stopped'});

      expect({for (final r in leaving.needsYou) r.id}, isEmpty);
      expect({for (final r in leaving.listed) r.id}, {'plain', 'stopped'});
    });

    test('offline, the pages held keep what the device knows about each '
        'recording', () async {
      await onDevice('r1', uploadStatus: 'uploaded', serverId: 'srv-1');
      await onDevice('r2', uploadStatus: 'uploaded', serverId: 'srv-2');
      onServer(
        anyMissing: false,
        answer: () async => [
          _makeServerRecording('srv-1'),
          _makeServerRecording('srv-2'),
        ],
      );
      missingOnServer(0);
      final c = viewsContainer();
      addTearDown(c.dispose);
      final notifier = c.read(recordingsListNotifierProvider.notifier);
      Map<String, String> statuses() => {
        for (final r in c.read(recordingsListNotifierProvider).listed)
          r.id: r.uploadStatus,
      };
      await notifier.fetchRecordings();
      await realLocal.markMetadataSyncTerminal(
        'r1',
        status: MetadataSyncStatus.failedConflict,
      );
      await realLocal.resetRetryCount('r2');
      await pumpUntil(
        () => needsYouIds(c).isNotEmpty && statuses()['srv-2'] == 'local',
      );

      (c.read(syncNotifierProvider.notifier) as _FakeSyncNotifier).setOnline(
        false,
      );
      await notifier.fetchRecordings();

      expect(needsYouIds(c), {'srv-1'});
      expect(statuses(), {'srv-2': 'local'});
    });

    test('«Tudo» gives the block a recording whose details never reached the '
        'project', () async {
      await onDevice('plain');
      await onDevice(
        'unsent-details',
        uploadStatus: 'uploaded',
        serverId: 'srv-1',
        metadataSyncStatus: 'failed_exhausted',
      );
      final container = makeContainer(online: false, device: realLocal);
      addTearDown(container.dispose);

      await container
          .read(recordingsListNotifierProvider.notifier)
          .fetchRecordings();

      expect(needsYouIds(container), {'unsent-details'});
      expect(listedIds(container), {'plain'});
    });

    test('«Falta algo» and «Esperando» have no block: a stopped recording '
        'missing a detail stays a row in the first', () async {
      await onDevice('plain');
      await onDevice(
        'stopped',
        uploadStatus: 'failed_conflict',
        storytellerId: null,
      );
      final container = makeContainer(online: false, device: realLocal);
      addTearDown(container.dispose);
      final notifier = container.read(recordingsListNotifierProvider.notifier);

      await notifier.setView(RecordingsView.missing);
      expect(needsYouIds(container), isEmpty);
      expect(listedIds(container), {'stopped'});

      await notifier.setView(RecordingsView.waiting);
      expect(needsYouIds(container), isEmpty);
      expect(listedIds(container), {'plain'});
    });

    test('the answer for a view left behind never lands', () async {
      final missingAnswer = Completer<List<ServerRecording>>();
      onServer(anyMissing: true, answer: () => missingAnswer.future);
      onServer(
        anyMissing: false,
        answer: () async => [_makeServerRecording('srv-all')],
      );
      missingOnServer(1);
      final container = viewsContainer();
      addTearDown(container.dispose);
      final notifier = container.read(recordingsListNotifierProvider.notifier);

      final leaving = notifier.setView(RecordingsView.missing);
      await notifier.setView(RecordingsView.all);
      missingAnswer.complete([_makeServerRecording('srv-flagged')]);
      await leaving;

      final state = container.read(recordingsListNotifierProvider);
      expect(state.view, RecordingsView.all);
      expect(shownIds(container), {'srv-all'});
    });

    test('a change of view drops the last view\'s rows and shows the device\'s '
        'rows for the new one at once', () async {
      final flagged = Completer<List<ServerRecording>>();
      onServer(
        anyMissing: false,
        answer: () async => [_makeServerRecording('srv-all')],
      );
      onServer(anyMissing: true, answer: () => flagged.future);
      missingOnServer(1);
      await onDevice('no-teller', storytellerId: null);
      final container = viewsContainer();
      addTearDown(container.dispose);
      final notifier = container.read(recordingsListNotifierProvider.notifier);
      await notifier.fetchRecordings();

      final switching = notifier.setView(RecordingsView.missing);
      await pumpUntil(() => shownIds(container).isNotEmpty);

      final state = container.read(recordingsListNotifierProvider);
      expect(shownIds(container), {'no-teller'});
      expect((state.isLoading, state.isRefreshing), (false, true));
      flagged.complete(const []);
      await switching;
    });

    test('a view with nothing on the device waits on still shapes', () async {
      final flagged = Completer<List<ServerRecording>>();
      onServer(anyMissing: false, answer: () async => const []);
      onServer(anyMissing: true, answer: () => flagged.future);
      missingOnServer(1);
      await onDevice('complete');
      final container = viewsContainer();
      addTearDown(container.dispose);
      final notifier = container.read(recordingsListNotifierProvider.notifier);
      await notifier.fetchRecordings();

      final switching = notifier.setView(RecordingsView.missing);
      await pumpEventQueue();

      final state = container.read(recordingsListNotifierProvider);
      expect((state.isLoading, state.isRefreshing), (true, false));
      flagged.complete(const []);
      await switching;
    });

    test('«Esperando» lists the device and never asks the server', () async {
      onServer(
        anyMissing: true,
        answer: () async => [_makeServerRecording('srv-flagged')],
      );
      missingOnServer(1);
      await onDevice('waiting', storytellerId: null);
      final container = viewsContainer();
      addTearDown(container.dispose);
      final notifier = container.read(recordingsListNotifierProvider.notifier);
      await notifier.setView(RecordingsView.missing);
      await pumpUntil(
        () => container.read(recordingsListNotifierProvider).device.isNotEmpty,
      );
      clearInteractions(api);

      await notifier.setView(RecordingsView.waiting);

      expect(shownIds(container), {'waiting'});
      expect(container.read(recordingsListNotifierProvider).isLoading, false);
      verifyNever(
        () => api.listRecordings(
          any(),
          offset: any(named: 'offset'),
          limit: any(named: 'limit'),
          filter: any(named: 'filter'),
          anyReviewFlag: any(named: 'anyReviewFlag'),
        ),
      );
    });

    test('a refresh on «Esperando» asks the numbers, never the list', () async {
      missingOnServer(4);
      await onDevice('waiting', storytellerId: null);
      final container = viewsContainer();
      addTearDown(container.dispose);
      final notifier = container.read(recordingsListNotifierProvider.notifier);
      await notifier.setView(RecordingsView.waiting);

      await notifier.fetchRecordings();
      await pumpUntil(
        () => container.read(recordingsListNotifierProvider).missingCount == 5,
      );

      expect(shownIds(container), {'waiting'});
      verifyNever(
        () => api.listRecordings(
          any(),
          offset: any(named: 'offset'),
          limit: any(named: 'limit'),
          filter: any(named: 'filter'),
          anyReviewFlag: any(named: 'anyReviewFlag'),
        ),
      );
    });

    test(
      'the web counts nothing waiting and never lands on «Esperando»',
      () async {
        onServer(anyMissing: false, answer: () async => const []);
        missingOnServer(0);
        await onDevice('waiting', storytellerId: null);
        final container = makeContainer(
          online: true,
          device: realLocal,
          web: true,
        );
        addTearDown(container.dispose);
        final notifier = container.read(
          recordingsListNotifierProvider.notifier,
        );

        await notifier.setView(RecordingsView.waiting);
        await pumpEventQueue();

        final state = container.read(recordingsListNotifierProvider);
        expect(state.view, RecordingsView.all);
        expect(state.waitingCount, 0);
      },
    );

    test('scrolling «Esperando» never asks the server for a page', () async {
      onServer(
        anyMissing: false,
        answer: () async =>
            List.generate(50, (i) => _makeServerRecording('s$i')),
      );
      missingOnServer(0);
      final container = viewsContainer();
      addTearDown(container.dispose);
      final notifier = container.read(recordingsListNotifierProvider.notifier);
      await notifier.fetchRecordings();
      expect(container.read(recordingsListNotifierProvider).hasMore, isTrue);
      await notifier.setView(RecordingsView.waiting);

      await notifier.loadMore();

      verifyNever(
        () => api.listRecordings(
          any(),
          offset: 50,
          limit: any(named: 'limit'),
          filter: any(named: 'filter'),
          anyReviewFlag: any(named: 'anyReviewFlag'),
        ),
      );
    });

    test('a failed «Falta algo» is not an empty one, and a fetch that works '
        'takes the failure back', () async {
      var failing = true;
      onServer(
        anyMissing: true,
        answer: () async {
          if (failing) throw Exception('500 from the server');
          return [_makeServerRecording('srv-1')];
        },
      );
      final container = viewsContainer();
      addTearDown(container.dispose);
      final notifier = container.read(recordingsListNotifierProvider.notifier);

      await notifier.setView(RecordingsView.missing);
      expect(
        container.read(recordingsListNotifierProvider).recordings,
        isEmpty,
      );
      expect(
        container.read(recordingsListNotifierProvider).fetchFailed,
        isTrue,
      );

      failing = false;
      await notifier.fetchRecordings();
      expect(
        container.read(recordingsListNotifierProvider).fetchFailed,
        isFalse,
      );
    });

    test('choosing a view without a refresh leaves the asking to the '
        'caller', () async {
      final container = viewsContainer();
      addTearDown(container.dispose);

      await container
          .read(recordingsListNotifierProvider.notifier)
          .setView(RecordingsView.missing, refresh: false);

      expect(
        container.read(recordingsListNotifierProvider).view,
        RecordingsView.missing,
      );
      verifyNever(
        () => api.listRecordings(
          any(),
          offset: any(named: 'offset'),
          limit: any(named: 'limit'),
          filter: any(named: 'filter'),
          anyReviewFlag: any(named: 'anyReviewFlag'),
        ),
      );
    });

    test('a search or a filter never changes the two numbers', () async {
      onServer(anyMissing: false, answer: () async => const []);
      onServer(anyMissing: true, answer: () async => const []);
      missingOnServer(5);
      await onDevice('waiting-a', storytellerId: null);
      await onDevice('waiting-b', uploadStatus: 'failed');
      final container = viewsContainer();
      addTearDown(container.dispose);
      final notifier = container.read(recordingsListNotifierProvider.notifier);
      (int?, int) numbers() {
        final state = container.read(recordingsListNotifierProvider);
        return (state.missingCount, state.waitingCount);
      }

      await notifier.fetchRecordings();
      await pumpUntil(() => numbers() == (6, 2));

      final narrowing = notifier.setStorytellerFilter('someone-else');
      expect(numbers(), (6, 2));
      await narrowing;
      notifier.setSearchQuery('nothing matches this');
      await notifier.setGenreFilter('another-genre');

      expect(
        container.read(recordingsListNotifierProvider).shownRecordings,
        isEmpty,
      );
      expect(numbers(), (6, 2));
    });

    const otherProject = Project(id: 'proj-2', name: 'Other', languageId: 'en');

    void onOtherProject({
      required Future<List<ServerRecording>> Function() list,
      required Future<int> Function() total,
    }) {
      when(
        () => api.listRecordings(
          'proj-2',
          offset: 0,
          limit: any(named: 'limit'),
          filter: any(named: 'filter'),
        ),
      ).thenAnswer((_) => list());
      when(
        () => api.countRecordings('proj-2', anyReviewFlag: true),
      ).thenAnswer((_) => total());
    }

    (int?, int) numbersOf(ProviderContainer c) {
      final state = c.read(recordingsListNotifierProvider);
      return (state.missingCount, state.waitingCount);
    }

    test('another project never shows the last one\'s numbers', () async {
      final projects = _SwitchableProjectNotifier(
        ProjectState(activeProject: activeProject),
      );
      onServer(anyMissing: false, answer: () async => const []);
      missingOnServer(9);
      onOtherProject(
        list: () async => const [],
        total: () => Completer<int>().future,
      );
      await onDevice('a-waiting');
      final container = makeContainer(
        online: true,
        projects: projects,
        device: realLocal,
      );
      addTearDown(container.dispose);
      final notifier = container.read(recordingsListNotifierProvider.notifier);
      await notifier.fetchRecordings();
      await pumpUntil(() => numbersOf(container) == (9, 1));

      projects.switchTo(otherProject);
      final switching = notifier.fetchRecordings();

      expect(numbersOf(container), (null, 0));
      await switching;
      expect(numbersOf(container), (null, 0));
    });

    test(
      'a late answer about the last project never lands in the next',
      () async {
        final projects = _SwitchableProjectNotifier(
          ProjectState(activeProject: activeProject),
        );
        final slowDevice = _HeldRead(db);
        final lateTotal = Completer<int>();
        onServer(anyMissing: false, answer: () async => const []);
        when(
          () => api.countRecordings('proj-1', anyReviewFlag: true),
        ).thenAnswer((_) => lateTotal.future);
        onOtherProject(
          list: () async => const [],
          total: () => Completer<int>().future,
        );
        await onDevice('a-waiting');
        final container = makeContainer(
          online: true,
          projects: projects,
          device: slowDevice,
        );
        addTearDown(container.dispose);
        final notifier = container.read(
          recordingsListNotifierProvider.notifier,
        );

        final first = notifier.fetchRecordings();
        projects.switchTo(otherProject);
        await notifier.fetchRecordings();
        lateTotal.complete(9);
        slowDevice.held.complete();
        await first;

        expect(numbersOf(container), (null, 0));
      },
    );

    test('a filter changed before the next project answers keeps its '
        'numbers', () async {
      final projects = _SwitchableProjectNotifier(
        ProjectState(activeProject: activeProject),
      );
      onServer(anyMissing: false, answer: () async => const []);
      missingOnServer(9);
      onOtherProject(
        list: () => Completer<List<ServerRecording>>().future,
        total: () async => 7,
      );
      final container = makeContainer(
        online: true,
        projects: projects,
        device: realLocal,
      );
      addTearDown(container.dispose);
      final notifier = container.read(recordingsListNotifierProvider.notifier);
      await notifier.fetchRecordings();
      projects.switchTo(otherProject);
      unawaited(notifier.fetchRecordings());
      await pumpUntil(() => numbersOf(container) == (7, 0));

      unawaited(notifier.setStorytellerFilter('someone'));

      expect(numbersOf(container), (7, 0));
    });

    test('a recording deleted from «Falta algo» leaves its number', () async {
      onServer(
        anyMissing: true,
        answer: () async => [_makeServerRecording('srv-1')],
      );
      var total = 1;
      when(
        () => api.countRecordings('proj-1', anyReviewFlag: true),
      ).thenAnswer((_) async => total);
      when(() => api.deleteRecording('srv-1')).thenAnswer((_) async {
        total = 0;
      });
      final container = viewsContainer();
      addTearDown(container.dispose);
      final notifier = container.read(recordingsListNotifierProvider.notifier);
      await notifier.setView(RecordingsView.missing);
      final flagged = container
          .read(recordingsListNotifierProvider)
          .shownRecordings
          .single;

      await notifier.deleteRecording(flagged);
      await pumpUntil(
        () => container.read(recordingsListNotifierProvider).missingCount == 0,
      );
    });
  });

  group('a filter asks the server', () {
    RecordingFilter only({String? genre, String? sub, bool cleaning = false}) =>
        (
          genreId: genre,
          subcategoryId: sub,
          storytellerId: null,
          userId: null,
          onlyNeedsCleaning: cleaning,
        );

    String genreOf(int i) => switch (i) {
      < 50 when i % 10 == 0 => 'narrativa',
      >= 50 && < 75 => 'narrativa',
      >= 75 && < 85 => 'poetico',
      _ => 'other',
    };

    final held = [
      for (var i = 0; i < 200; i++)
        ServerRecording(
          id: 's$i',
          projectId: 'proj-1',
          genreId: genreOf(i),
          subcategoryId: i % 7 == 0 ? 'sub-x' : null,
          durationSeconds: 30,
          fileSizeBytes: 2048,
          format: 'm4a',
          uploadStatus: 'uploaded',
          cleaningStatus: i % 9 == 0 ? 'needs_cleaning' : 'none',
          recordedAt: DateTime(2026, 2, 1).subtract(Duration(minutes: i)),
        ),
    ];

    bool matches(ServerRecording r, RecordingFilter f) =>
        (f.genreId == null || r.genreId == f.genreId) &&
        (f.subcategoryId == null || r.subcategoryId == f.subcategoryId) &&
        (!f.onlyNeedsCleaning || r.cleaningStatus == 'needs_cleaning');

    List<String> idsMatching(RecordingFilter f) => [
      for (final r in held)
        if (matches(r, f)) r.id,
    ];

    late List<RecordingFilter> asked;
    late Map<String, Completer<void>> gates;

    setUp(() {
      asked = [];
      gates = {};
      when(() => local.getAllRecordings('proj-1')).thenAnswer((_) async => []);
      when(
        () => api.listRecordings(
          'proj-1',
          offset: any(named: 'offset'),
          limit: any(named: 'limit'),
          anyReviewFlag: any(named: 'anyReviewFlag'),
          filter: any(named: 'filter'),
        ),
      ).thenAnswer((call) async {
        final named = call.namedArguments;
        final filter = named[#filter] as RecordingFilter;
        asked.add(filter);
        await gates[filter.genreId]?.future;
        return held
            .where((r) => matches(r, filter))
            .skip(named[#offset] as int)
            .take(named[#limit] as int)
            .toList();
      });
    });

    List<String> shown(ProviderContainer c) => [
      for (final r in c.read(recordingsListNotifierProvider).shownRecordings)
        r.id,
    ];

    Future<List<String>> shownAfterPaging(ProviderContainer c) async {
      final notifier = c.read(recordingsListNotifierProvider.notifier);
      while (c.read(recordingsListNotifierProvider).hasMore) {
        await notifier.loadMore();
      }
      return shown(c);
    }

    test('Narrativa lists all 30 the server holds, as «Ver» counts', () async {
      final narrativa = only(genre: 'narrativa');
      when(
        () => api.countRecordings('proj-1', filter: narrativa),
      ).thenAnswer((_) async => 30);
      final container = makeContainer(online: true);
      addTearDown(container.dispose);
      final notifier = container.read(recordingsListNotifierProvider.notifier);
      await notifier.fetchRecordings();
      await notifier.previewFilter(narrativa);

      await notifier.applyFilter(narrativa);

      expect(asked.last, narrativa);
      expect(shown(container), idsMatching(narrativa));
      expect(
        await shownAfterPaging(container),
        hasLength(container.read(recordingsListNotifierProvider).previewCount!),
      );
    });

    for (final (name, chosen, remove) in [
      (
        'genre',
        only(genre: 'poetico'),
        (RecordingsListNotifier n) => n.setGenreFilter(null),
      ),
      (
        'subcategory',
        only(sub: 'sub-x'),
        (RecordingsListNotifier n) => n.setSubcategoryFilter(null),
      ),
      (
        'cleaning switch',
        only(cleaning: true),
        (RecordingsListNotifier n) => n.applyFilter(noRecordingFilter),
      ),
    ]) {
      test('the $name asks the server; removing it asks again', () async {
        final container = makeContainer(online: true);
        addTearDown(container.dispose);
        final notifier = container.read(
          recordingsListNotifierProvider.notifier,
        );

        await notifier.applyFilter(chosen);
        expect(asked.last, chosen);
        expect(shown(container), idsMatching(chosen));

        await remove(notifier);
        expect(asked, [chosen, noRecordingFilter]);
        expect(shown(container), idsMatching(noRecordingFilter).take(50));
      });
    }

    test('a slow answer for Narrativa never replaces Poético', () async {
      gates['narrativa'] = Completer<void>();
      final container = makeContainer(online: true);
      addTearDown(container.dispose);
      final notifier = container.read(recordingsListNotifierProvider.notifier);

      final older = notifier.applyFilter(only(genre: 'narrativa'));
      await notifier.applyFilter(only(genre: 'poetico'));
      gates['narrativa']!.complete();
      await older;

      expect(shown(container), idsMatching(only(genre: 'poetico')));
    });

    test('picking Poético drops the Narrativa rows while it loads', () async {
      final container = makeContainer(online: true);
      addTearDown(container.dispose);
      final notifier = container.read(recordingsListNotifierProvider.notifier);
      await notifier.applyFilter(only(genre: 'narrativa'));
      gates['poetico'] = Completer<void>();

      final picking = notifier.applyFilter(only(genre: 'poetico'));

      final state = container.read(recordingsListNotifierProvider);
      expect(state.isLoading, isTrue);
      expect(state.recordings, isEmpty);
      gates['poetico']!.complete();
      await picking;
    });

    test('a sent row the server cleaned is not listed as marked', () async {
      when(() => local.getAllRecordings('proj-1')).thenAnswer(
        (_) async => [
          _makeRecording('loc-1').copyWith(
            serverId: const Value('s1'),
            uploadStatus: 'uploaded',
            cleaningStatus: 'needs_cleaning',
          ),
        ],
      );
      final container = makeContainer(online: true);
      addTearDown(container.dispose);

      await container
          .read(recordingsListNotifierProvider.notifier)
          .applyFilter(only(cleaning: true));

      expect(
        await shownAfterPaging(container),
        idsMatching(only(cleaning: true)),
      );
    });

    test('paging a genre to its end asks about no local row', () async {
      when(() => local.getAllRecordings('proj-1')).thenAnswer(
        (_) async => [
          _makeRecording('gone-here').copyWith(
            genreId: 'other',
            serverId: const Value('gone-on-server'),
            uploadStatus: 'uploaded',
          ),
        ],
      );
      final container = makeContainer(online: true);
      addTearDown(container.dispose);

      await container
          .read(recordingsListNotifierProvider.notifier)
          .applyFilter(only(genre: 'other'));

      expect(
        await shownAfterPaging(container),
        idsMatching(only(genre: 'other')),
      );
      verifyNever(() => api.getRecording(any()));
      verifyNever(() => local.deleteRecording(any()));
    });

    test('offline, a genre shows the device rows of that genre', () async {
      when(() => local.getAllRecordings('proj-1')).thenAnswer(
        (_) async => [
          _makeRecording('r1'),
          _makeRecording('r2').copyWith(genreId: 'narrativa'),
        ],
      );
      final container = makeContainer(online: false);
      addTearDown(container.dispose);

      await container
          .read(recordingsListNotifierProvider.notifier)
          .applyFilter(only(genre: 'narrativa'));

      expect(shown(container), ['r2']);
      expect(asked, isEmpty);
    });
  });

  group('a search asks the server', () {
    String titleOf(int i) => switch (i) {
      137 => 'The hunter',
      3 || 180 => 'By the river',
      _ => 'Story $i',
    };

    final held = [
      for (var i = 0; i < 200; i++)
        ServerRecording(
          id: 's$i',
          projectId: 'proj-1',
          genreId: 'genre-1',
          title: titleOf(i),
          durationSeconds: 30,
          fileSizeBytes: 2048,
          format: 'm4a',
          uploadStatus: 'uploaded',
          cleaningStatus: 'none',
          recordedAt: DateTime(2026, 2, 1).subtract(Duration(minutes: i)),
        ),
    ];

    List<String> idsMatching(String search) => [
      for (final r in held)
        if (r.title!.toLowerCase().contains(search.toLowerCase())) r.id,
    ];

    late List<String> asked;
    late List<RecordingFilter> askedWith;
    late Map<String, Completer<void>> gates;
    late Map<String, Set<String>> alsoMatching;

    setUp(() {
      asked = [];
      askedWith = [];
      gates = {};
      alsoMatching = {};
      when(() => local.getAllRecordings('proj-1')).thenAnswer((_) async => []);
      when(
        () => api.listRecordings(
          'proj-1',
          offset: any(named: 'offset'),
          limit: any(named: 'limit'),
          anyReviewFlag: any(named: 'anyReviewFlag'),
          filter: any(named: 'filter'),
          search: any(named: 'search'),
        ),
      ).thenAnswer((call) async {
        final named = call.namedArguments;
        final search = named[#search] as String;
        asked.add(search);
        askedWith.add(named[#filter] as RecordingFilter);
        await gates[search]?.future;
        final ids = {...idsMatching(search), ...?alsoMatching[search]};
        return held
            .where((r) => ids.contains(r.id))
            .skip(named[#offset] as int)
            .take(named[#limit] as int)
            .toList();
      });
    });

    List<String> shown(ProviderContainer c) => [
      for (final r in c.read(recordingsListNotifierProvider).shownRecordings)
        r.id,
    ];

    Future<(ProviderContainer, RecordingsListNotifier)> listed({
      bool online = true,
      LocalRecordingRepository? device,
      bool web = false,
    }) async {
      final container = makeContainer(online: online, device: device, web: web);
      addTearDown(container.dispose);
      final notifier = container.read(recordingsListNotifierProvider.notifier);
      await notifier.fetchRecordings();
      return (container, notifier);
    }

    Future<void> settle(ProviderContainer c) async {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      await pumpUntil(() {
        final state = c.read(recordingsListNotifierProvider);
        return !state.loading && !state.isRefreshing;
      });
    }

    group('web search', () {
      test('typing asks the server, and its answer is the list', () async {
        alsoMatching['hunter'] = {'s42'};
        final (container, notifier) = await listed(web: true);

        notifier.setSearchQuery('hunter');
        await settle(container);

        expect(asked, ['', 'hunter']);
        expect(shown(container), ['s42', 's137']);
      });

      test('an older text answering last never replaces the newer', () async {
        gates['hunter'] = Completer<void>();
        final (container, notifier) = await listed(web: true);

        notifier.setSearchQuery('hunter');
        await Future<void>.delayed(const Duration(milliseconds: 300));
        notifier.setSearchQuery('river');
        await settle(container);
        gates['hunter']!.complete();
        await Future<void>.delayed(const Duration(milliseconds: 10));

        expect(asked, ['', 'hunter', 'river']);
        expect(shown(container), ['s3', 's180']);
      });
    });

    test('on the phone, the answer is the list; a row sent '
        'earlier that it did not bring stays out', () async {
      alsoMatching['hunter'] = {'s42'};
      when(() => local.getAllRecordings('proj-1')).thenAnswer(
        (_) async => [
          _makeRecording(
            'sent-earlier',
          ).copyWith(serverId: const Value('s9'), uploadStatus: 'uploaded'),
        ],
      );
      final (container, notifier) = await listed();

      notifier.setSearchQuery('hunter');
      await settle(container);

      expect(asked, ['', 'hunter']);
      expect(shown(container), ['s42', 's137']);
    });

    test('«hunter» finds the one past the first page, 300 ms on', () async {
      final (container, notifier) = await listed();

      notifier.setSearchQuery('hunter');
      await settle(container);

      expect(asked, ['', 'hunter']);
      expect(shown(container), ['s137']);
    });

    test('asks with the filters that are on', () async {
      final (container, notifier) = await listed();
      await notifier.applyFilter(_by(userId: 'user-1'));

      notifier.setSearchQuery('hunter');
      await settle(container);

      expect(asked.last, 'hunter');
      expect(askedWith.last, _by(userId: 'user-1'));
    });

    test('a text that ends where it began asks nothing more', () async {
      final (container, notifier) = await listed();

      notifier
        ..setSearchQuery('h')
        ..setSearchQuery('');
      await settle(container);

      expect(asked, ['']);
      expect(container.read(recordingsListNotifierProvider).loading, isFalse);
    });

    test('«Esperando» never asks the server', () async {
      final (container, notifier) = await listed();

      notifier.setSearchQuery('hunter');
      await notifier.setView(RecordingsView.waiting);
      await settle(container);

      expect(asked, ['']);
    });

    test('«h», «hu», «hun» typed within 300 ms ask once, with «hun»', () async {
      final (container, notifier) = await listed();

      notifier.setSearchQuery('h');
      await Future<void>.delayed(const Duration(milliseconds: 200));
      notifier.setSearchQuery('hu');
      await Future<void>.delayed(const Duration(milliseconds: 200));
      notifier.setSearchQuery('hun');
      await settle(container);

      expect(asked, ['', 'hun']);
    });

    test('a slower answer for «hunter» never replaces «river»', () async {
      gates['hunter'] = Completer<void>();
      final (container, notifier) = await listed();

      notifier.setSearchQuery('hunter');
      await Future<void>.delayed(const Duration(milliseconds: 300));
      notifier.setSearchQuery('river');
      await settle(container);
      gates['hunter']!.complete();
      await Future<void>.delayed(const Duration(milliseconds: 10));

      expect(asked, ['', 'hunter', 'river']);
      expect(shown(container), idsMatching('river'));
    });

    test('offline, the device rows matching the text, as today', () async {
      when(() => local.getAllRecordings('proj-1')).thenAnswer(
        (_) async => [
          _makeRecording('r1'),
          _makeRecording('r2').copyWith(title: const Value('hunter at dawn')),
        ],
      );
      final (container, notifier) = await listed(online: false);

      notifier.setSearchQuery('hunter');
      await settle(container);

      expect(shown(container), ['r2']);
      expect(asked, isEmpty);
    });

    test('emptied, the list of before, asked again without text', () async {
      final (container, notifier) = await listed();
      final before = shown(container);

      notifier.setSearchQuery('hunter');
      await settle(container);
      notifier.setSearchQuery('');
      await settle(container);

      expect(asked, ['', 'hunter', '']);
      expect(shown(container), before);
    });

    test('joins the unsent rows and erases none it did not list', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final device = LocalRecordingRepository(db);
      for (final (id, serverId, status) in [
        ('unsent', null, 'local'),
        ('sent', 'gone', 'uploaded'),
      ]) {
        await device.insertRecording(
          LocalRecordingsCompanion.insert(
            id: id,
            projectId: 'proj-1',
            genreId: 'genre-1',
            title: Value('$id hunter'),
            localFilePath: '',
            recordedAt: DateTime(2026, 1, 1),
            userId: const Value('A'),
            serverId: Value(serverId),
            uploadStatus: Value(status),
          ),
        );
      }
      when(
        () => api.getRecording('gone'),
      ).thenThrow(const ValidationException(statusCode: 404));
      final (container, notifier) = await listed(device: device);

      notifier.setSearchQuery('hunter');
      await settle(container);

      expect(shown(container), ['s137', 'unsent']);
      expect((await device.getRecordingById('sent'))?.serverId, 'gone');
    });

    test('emptied while «hunter» is awaited: the list of before', () async {
      gates['hunter'] = Completer<void>();
      final (container, notifier) = await listed();
      final before = shown(container);

      notifier.setSearchQuery('hunter');
      await Future<void>.delayed(const Duration(milliseconds: 350));
      notifier.setSearchQuery('');
      await Future<void>.delayed(const Duration(milliseconds: 350));
      gates['hunter']!.complete();
      await settle(container);

      expect(shown(container), before);
    });

    test('back to the answered text while another is awaited', () async {
      gates['hunter'] = Completer<void>();
      final (container, notifier) = await listed();
      notifier.setSearchQuery('river');
      await settle(container);

      notifier.setSearchQuery('hunter');
      await Future<void>.delayed(const Duration(milliseconds: 350));
      notifier.setSearchQuery('river');
      await Future<void>.delayed(const Duration(milliseconds: 350));
      gates['hunter']!.complete();
      await settle(container);

      expect(shown(container), idsMatching('river'));
    });

    Future<(ProviderContainer, RecordingsListNotifier, List<String>)>
    searchedThenOffline() async {
      when(
        () => local.getAllRecordings('proj-1'),
      ).thenAnswer((_) async => [_makeRecording('mine')]);
      final (container, notifier) = await listed();
      final before = shown(container);
      notifier.setSearchQuery('hunter');
      await settle(container);
      (container.read(syncNotifierProvider.notifier) as _FakeSyncNotifier)
          .setOnline(false);
      return (container, notifier, before);
    }

    test('offline, the text filters the list had without a search', () async {
      final (container, notifier, _) = await searchedThenOffline();

      notifier.setSearchQuery('river');
      await settle(container);
      expect(shown(container), ['s3']);

      notifier.setSearchQuery('rive');
      expect(container.read(recordingsListNotifierProvider).loading, isFalse);
      expect(shown(container), ['s3']);
    });

    test('refreshed offline after a search, only the rows matching', () async {
      final (container, notifier) = await listed();
      notifier.setSearchQuery('river');
      await settle(container);
      (container.read(syncNotifierProvider.notifier) as _FakeSyncNotifier)
          .setOnline(false);

      await notifier.fetchRecordings();

      expect(shown(container), ['s3']);
    });

    test('offline, emptying brings back the list without a search', () async {
      final (container, notifier, before) = await searchedThenOffline();

      notifier.setSearchQuery('');
      await settle(container);

      expect(shown(container), before);
    });

    test('offline, the base holds every page already loaded', () async {
      final (container, notifier) = await listed();
      await notifier.loadMore();
      final before = shown(container);
      notifier.setSearchQuery('hunter');
      await settle(container);
      (container.read(syncNotifierProvider.notifier) as _FakeSyncNotifier)
          .setOnline(false);

      notifier.setSearchQuery('');
      await settle(container);

      expect(shown(container), before);
    });

    test('offline, another project never gets these pages', () async {
      when(() => local.getAllRecordings('proj-2')).thenAnswer((_) async => []);
      final projects = _SwitchableProjectNotifier(
        ProjectState(activeProject: activeProject),
      );
      final container = makeContainer(online: true, projects: projects);
      addTearDown(container.dispose);
      final notifier = container.read(recordingsListNotifierProvider.notifier);
      await notifier.fetchRecordings();
      expect(shown(container), isNotEmpty);
      (container.read(syncNotifierProvider.notifier) as _FakeSyncNotifier)
          .setOnline(false);

      projects.switchTo(
        const Project(id: 'proj-2', name: 'Other', languageId: 'en'),
      );
      await notifier.fetchRecordings();

      expect(shown(container), isEmpty);
    });

    test('offline, the list a search narrowed is never the base', () async {
      final (container, notifier, before) = await searchedThenOffline();

      notifier.setSearchQuery('hunte');
      await settle(container);

      final state = container.read(recordingsListNotifierProvider);
      expect(state.recordings.map((r) => r.id), unorderedEquals(before));
    });

    test('past 50 matches, page 2 is searched too', () async {
      final (container, notifier) = await listed();
      notifier.setSearchQuery('story');
      await settle(container);

      await notifier.loadMore();

      expect(asked.last, 'story');
      expect(shown(container), idsMatching('story').take(100));
    });

    test(
      'no empty list while the wait runs, the server not yet asked',
      () async {
        final (container, notifier) = await listed();

        notifier.setSearchQuery('zzz');

        expect(container.read(recordingsListNotifierProvider).loading, isTrue);
        expect(asked, ['']);
        await settle(container);
      },
    );

    test('emptying asks at once, without the wait', () async {
      final (container, notifier) = await listed();
      notifier.setSearchQuery('hunter');
      await settle(container);

      notifier.setSearchQuery('');
      await pumpUntil(() => asked.length == 3);

      expect(asked.last, '');
      await settle(container);
    });

    test('no empty list while the server is still answering', () async {
      gates['hunter'] = Completer<void>();
      when(
        () => local.getAllRecordings('proj-1'),
      ).thenAnswer((_) async => [_makeRecording('r1')]);
      final (container, notifier) = await listed();

      notifier.setSearchQuery('hunter');
      await Future<void>.delayed(const Duration(milliseconds: 400));
      final waiting = container.read(recordingsListNotifierProvider);
      gates['hunter']!.complete();
      await settle(container);

      expect(
        (waiting.isLoading, waiting.isRefreshing, waiting.recordings.length),
        (true, false, 0),
      );
    });
  });

  group('filter preview', () {
    const narrativa = (
      genreId: 'genre-1',
      subcategoryId: null,
      storytellerId: null,
      userId: null,
      onlyNeedsCleaning: true,
    );

    void serverCounts(
      RecordingFilter filter,
      Future<int> Function() answer, {
      bool anyReviewFlag = false,
      String search = '',
    }) => when(
      () => api.countRecordings(
        'proj-1',
        anyReviewFlag: anyReviewFlag,
        filter: filter,
        search: search,
      ),
    ).thenAnswer((_) => answer());

    int? preview(ProviderContainer c) =>
        c.read(recordingsListNotifierProvider).previewCount;

    setUp(
      () => when(
        () => local.getAllRecordings('proj-1'),
      ).thenAnswer((_) async => []),
    );

    LocalRecording clean(
      String id, {
      String? serverId,
      String? gcsUrl,
      String uploadStatus = 'local',
    }) => _makeRecording(id).copyWith(
      cleaningStatus: 'needs_cleaning',
      serverId: Value(serverId),
      gcsUrl: Value(gcsUrl),
      uploadStatus: uploadStatus,
    );

    Future<int?> countedOnline(List<LocalRecording> rows) async {
      when(
        () => local.getAllRecordings('proj-1'),
      ).thenAnswer((_) async => rows);
      serverCounts(narrativa, () async => 3);
      final container = makeContainer(online: true);
      addTearDown(container.dispose);
      await container
          .read(recordingsListNotifierProvider.notifier)
          .previewFilter(narrativa);
      return preview(container);
    }

    test('online, the ones not sent that match add to the server', () async {
      final count = await countedOnline([
        clean('r1'),
        clean('r2'),
        _makeRecording('r3'),
      ]);

      expect(count, 5);
    });

    test('online, one the server also counts is counted once', () async {
      final count = await countedOnline([
        clean('r1', serverId: 's1', gcsUrl: 'g', uploadStatus: 'uploaded'),
        clean('r2', serverId: 's2', gcsUrl: 'g'),
      ]);

      expect(count, 3);
    });

    test('online, one whose audio never arrived still adds', () async {
      final count = await countedOnline([
        clean('r1', serverId: 's1', uploadStatus: 'failed'),
      ]);

      expect(count, 4);
    });

    void onDevice() => when(() => local.getAllRecordings('proj-1')).thenAnswer(
      (_) async => [
        _makeRecording('r1').copyWith(cleaningStatus: 'needs_cleaning'),
        _makeRecording('r2'),
      ],
    );

    test(
      'online, «Tudo» asks the server with the filter and the search',
      () async {
        serverCounts(narrativa, () async => 2, search: 'lobo');
        final container = makeContainer(online: true);
        addTearDown(container.dispose);
        final notifier = container.read(recordingsListNotifierProvider.notifier)
          ..setSearchQuery('lobo');

        await notifier.previewFilter(narrativa);

        expect(preview(container), 2);
      },
    );

    test('online, «Falta algo» asks the server for the flagged ones', () async {
      serverCounts(narrativa, () async => 3, anyReviewFlag: true);
      final container = makeContainer(online: true);
      addTearDown(container.dispose);
      final notifier = container.read(recordingsListNotifierProvider.notifier);
      await notifier.setView(RecordingsView.missing, refresh: false);

      await notifier.previewFilter(narrativa);

      expect(preview(container), 3);
    });

    test('offline, the device counts its own rows with the filter', () async {
      onDevice();
      final container = makeContainer(online: false);
      addTearDown(container.dispose);
      final notifier = container.read(recordingsListNotifierProvider.notifier);
      await notifier.fetchRecordings();

      await notifier.previewFilter(narrativa);

      expect(preview(container), 1);
    });

    test('«Esperando» counts the device rows even online', () async {
      onDevice();
      final container = makeContainer(online: true);
      addTearDown(container.dispose);
      final notifier = container.read(recordingsListNotifierProvider.notifier);
      await notifier.setView(RecordingsView.waiting);

      await notifier.previewFilter(narrativa);

      expect(preview(container), 1);
    });

    test('a slower older answer never replaces a newer one', () async {
      final slow = Completer<int>();
      serverCounts(narrativa, () => slow.future);
      serverCounts(noRecordingFilter, () async => 7);
      final container = makeContainer(online: true);
      addTearDown(container.dispose);
      final notifier = container.read(recordingsListNotifierProvider.notifier);

      final older = notifier.previewFilter(narrativa);
      await notifier.previewFilter(noRecordingFilter);
      slow.complete(99);
      await older;

      expect(preview(container), 7);
    });

    test('clearing takes every filter off, the cleaning switch too', () async {
      when(() => local.getAllRecordings('proj-1')).thenAnswer((_) async => []);
      final container = makeContainer(online: false);
      addTearDown(container.dispose);
      final notifier = container.read(recordingsListNotifierProvider.notifier);
      await notifier.applyFilter((
        genreId: 'genre-1',
        subcategoryId: 'sub-1',
        storytellerId: 'teller-1',
        userId: 'user-1',
        onlyNeedsCleaning: true,
      ));

      await notifier.clearAllFilters();

      expect(
        container.read(recordingsListNotifierProvider).filter,
        noRecordingFilter,
      );
    });
  });
}

class _GatedLocal extends LocalRecordingRepository {
  _GatedLocal(super.db);
  final entered = Completer<void>();
  final gate = Completer<void>();

  @override
  Future<bool> deleteRecording(String id) async {
    if (!entered.isCompleted) entered.complete();
    await gate.future;
    return super.deleteRecording(id);
  }
}

class _CutBeforeDelete extends LocalRecordingRepository {
  _CutBeforeDelete(super.db);

  Future<void> _cut(String id) async {
    final row = await getRecordingById(id);
    await replaceAudio(
      recordingId: id,
      newFilePath: row!.localFilePath,
      newDurationSeconds: 10,
      newFileSizeBytes: 5,
    );
  }

  @override
  Future<bool> deleteRecording(String id) async {
    await _cut(id);
    return super.deleteRecording(id);
  }

  @override
  Future<bool> deleteRecordingIfSent(String id, String serverId) async {
    await _cut(id);
    return super.deleteRecordingIfSent(id, serverId);
  }
}

class _SlowRead extends LocalRecordingRepository {
  _SlowRead(super.db);
  Completer<void>? hold;
  bool waiting = false;

  @override
  Future<List<LocalRecording>> getAllRecordings(String projectId) async {
    final rows = await super.getAllRecordings(projectId);
    if (hold case final hold? when !hold.isCompleted) {
      waiting = true;
      await hold.future;
    }
    return rows;
  }
}

class _HeldRead extends LocalRecordingRepository {
  _HeldRead(super.db);
  final held = Completer<void>();

  @override
  Future<List<LocalRecording>> getAllRecordings(String projectId) async {
    if (projectId == 'proj-1') await held.future;
    return super.getAllRecordings(projectId);
  }
}
