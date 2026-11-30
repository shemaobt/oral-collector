/// The home total is `what the server has` + `what only this device has`.
///
/// It used to be `pending uploads` + `unclassified`, two overlapping sets: a
/// recording that was both got counted twice, and one in a terminal `failed_*`
/// state that was already classified fell out of both. Two devices holding the
/// same list therefore showed different totals. See ENG-355.
library;

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/features/home/presentation/notifiers/home_notifier.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/project/domain/entities/project_stats.dart';
import 'package:oral_collector/features/project/domain/entities/stats.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_notifier.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_state.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_stats_provider.dart';
import 'package:oral_collector/features/project/presentation/notifiers/stats_notifier.dart';
import 'package:oral_collector/features/project/presentation/notifiers/stats_state.dart';
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/data/repositories/local_recording_repository.dart';
import 'package:oral_collector/features/recording/domain/entities/classification.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';

class _FakeProjectNotifier extends ProjectNotifier {
  _FakeProjectNotifier(this._state);

  final ProjectState _state;

  @override
  ProjectState build() => _state;
}

class _FakeStatsNotifier extends StatsNotifier {
  _FakeStatsNotifier(this._state);

  final StatsState _state;

  @override
  StatsState build() => _state;
}

class _QuietSync extends SyncNotifier {
  _QuietSync({bool online = true}) : _online = online;

  final bool _online;

  @override
  SyncState build() => SyncState(isOnline: _online);
}

void main() {
  late AppDatabase db;
  late LocalRecordingRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = LocalRecordingRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> seed({
    required String id,
    String projectId = 'proj-1',
    String genreId = 'genre-1',
    String? registerId = 'register-1',
    String uploadStatus = 'local',
    double durationSeconds = 60,
    String reviewFlagsJson = '[]',
  }) {
    return repo.insertRecording(
      LocalRecordingsCompanion(
        id: Value(id),
        projectId: Value(projectId),
        genreId: Value(genreId),
        registerId: Value(registerId),
        localFilePath: Value('/tmp/$id.m4a'),
        uploadStatus: Value(uploadStatus),
        durationSeconds: Value(durationSeconds),
        reviewFlagsJson: Value(reviewFlagsJson),
        recordedAt: Value(DateTime.utc(2026, 5, 1)),
        createdAt: Value(DateTime.utc(2026, 5, 1)),
      ),
    );
  }

  ProviderContainer makeContainer({
    Map<String, GenreStat> genreStats = const {},
    Future<ProjectStats> Function()? projectStats,
    bool online = true,
    bool web = false,
  }) {
    final container = ProviderContainer(
      overrides: [
        isWebPlatformProvider.overrideWithValue(web),
        localRecordingRepositoryProvider.overrideWithValue(repo),
        projectNotifierProvider.overrideWith(
          () => _FakeProjectNotifier(
            const ProjectState(
              activeProject: Project(
                id: 'proj-1',
                name: 'Test',
                languageId: 'en',
              ),
            ),
          ),
        ),
        statsNotifierProvider.overrideWith(
          () => _FakeStatsNotifier(StatsState(genreStats: genreStats)),
        ),
        syncNotifierProvider.overrideWith(() => _QuietSync(online: online)),
        projectStatsProvider.overrideWith(
          (ref, projectId) =>
              projectStats?.call() ?? Completer<ProjectStats>().future,
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('a local unclassified recording is counted once, not twice', () async {
    await seed(
      id: 'r1',
      genreId: kUnclassifiedGenreId,
      registerId: null,
      uploadStatus: 'local',
    );

    final container = makeContainer();
    await container.read(homeNotifierProvider.notifier).refreshAll();

    final state = container.read(homeNotifierProvider);
    expect(state.totalRecordings, 1);
    expect(state.totalDuration, 60);
  });

  test(
    'a classified recording in a terminal failed state still counts',
    () async {
      await seed(id: 'r1', uploadStatus: 'failed_exhausted');

      final container = makeContainer();
      await container.read(homeNotifierProvider.notifier).refreshAll();

      final state = container.read(homeNotifierProvider);
      expect(state.totalRecordings, 1);
      expect(state.totalDuration, 60);
    },
  );

  test('server stats and device-only recordings add up', () async {
    await seed(id: 'r1', uploadStatus: 'local', durationSeconds: 30);

    final container = makeContainer(
      genreStats: const {
        'genre-1': GenreStat(
          genreId: 'genre-1',
          totalDurationSeconds: 300,
          recordingCount: 3,
        ),
      },
    );
    await container.read(homeNotifierProvider.notifier).refreshAll();

    final state = container.read(homeNotifierProvider);
    expect(state.totalRecordings, 4);
    expect(state.totalDuration, 330);
  });

  test('recordings the server already has are not re-counted', () async {
    await seed(id: 'r1', uploadStatus: 'uploaded');
    await seed(id: 'r2', uploadStatus: 'verified');

    final container = makeContainer(
      genreStats: const {
        'genre-1': GenreStat(
          genreId: 'genre-1',
          totalDurationSeconds: 120,
          recordingCount: 2,
        ),
      },
    );
    await container.read(homeNotifierProvider.notifier).refreshAll();

    expect(container.read(homeNotifierProvider).totalRecordings, 2);
  });

  test('recordings from another project are excluded', () async {
    await seed(id: 'r1', uploadStatus: 'local');
    await seed(id: 'other', projectId: 'proj-2', uploadStatus: 'local');

    final container = makeContainer();
    await container.read(homeNotifierProvider.notifier).refreshAll();

    expect(container.read(homeNotifierProvider).totalRecordings, 1);
  });

  group('unclassifiedCount badge is a separate number and must not change', () {
    test('counts the local unclassified recording', () async {
      await seed(
        id: 'r1',
        genreId: kUnclassifiedGenreId,
        registerId: null,
        uploadStatus: 'local',
      );

      final container = makeContainer();
      await container.read(homeNotifierProvider.notifier).refreshAll();

      expect(container.read(homeNotifierProvider).unclassifiedCount, 1);
    });

    test('adds the server-side unclassified stat', () async {
      await seed(
        id: 'r1',
        genreId: kUnclassifiedGenreId,
        registerId: null,
        uploadStatus: 'local',
      );

      final container = makeContainer(
        genreStats: const {
          kUnclassifiedGenreId: GenreStat(
            genreId: kUnclassifiedGenreId,
            totalDurationSeconds: 120,
            recordingCount: 2,
          ),
        },
      );
      await container.read(homeNotifierProvider.notifier).refreshAll();

      expect(container.read(homeNotifierProvider).unclassifiedCount, 3);
    });

    test('a classified recording does not reach the badge', () async {
      await seed(id: 'r1', uploadStatus: 'failed_exhausted');

      final container = makeContainer();
      await container.read(homeNotifierProvider.notifier).refreshAll();

      expect(container.read(homeNotifierProvider).unclassifiedCount, 0);
    });
  });

  group('sem ficha completa', () {
    const flagged = '["missing_field"]';

    Future<void> seedDevice() async {
      await seed(
        id: 'unclassified',
        genreId: kUnclassifiedGenreId,
        registerId: null,
      );
      await seed(id: 'flagged', reviewFlagsJson: flagged);
      await seed(
        id: 'both',
        genreId: kUnclassifiedGenreId,
        registerId: null,
        reviewFlagsJson: flagged,
      );
      await seed(id: 'complete');
      await seed(
        id: 'sent',
        uploadStatus: 'uploaded',
        reviewFlagsJson: flagged,
      );
      await seed(
        id: 'elsewhere',
        projectId: 'proj-2',
        genreId: kUnclassifiedGenreId,
        registerId: null,
      );
    }

    test(
      'adds the server distinct count to what only the device holds',
      () async {
        await seedDevice();
        final container = makeContainer(
          projectStats: () =>
              Future.value(const ProjectStats(recordingsWithReviewFlags: 6)),
        );
        await container.read(projectStatsProvider('proj-1').future);
        await container.read(homeNotifierProvider.notifier).refreshAll();

        expect(container.read(homeNotifierProvider).incompleteCount, 9);
      },
    );

    test(
      'reads the device part at once and the server part when it lands',
      () async {
        await seedDevice();
        final answer = Completer<ProjectStats>();
        final container = makeContainer(projectStats: () => answer.future);
        await container.read(homeNotifierProvider.notifier).refreshAll();

        expect(container.read(homeNotifierProvider).incompleteCount, 3);

        answer.complete(const ProjectStats(recordingsWithReviewFlags: 6));
        await container.read(projectStatsProvider('proj-1').future);
        await Future<void>.delayed(Duration.zero);

        expect(container.read(homeNotifierProvider).incompleteCount, 9);
      },
    );

    test('a refresh reads the server count again', () async {
      await seedDevice();
      var server = 6;
      final container = makeContainer(
        projectStats: () =>
            Future.value(ProjectStats(recordingsWithReviewFlags: server)),
      );
      await container.read(projectStatsProvider('proj-1').future);
      await container.read(homeNotifierProvider.notifier).refreshAll();
      expect(container.read(homeNotifierProvider).incompleteCount, 9);

      server = 1;
      await container.read(homeNotifierProvider.notifier).refreshAll();
      await container.read(projectStatsProvider('proj-1').future);
      await Future<void>.delayed(Duration.zero);

      expect(container.read(homeNotifierProvider).incompleteCount, 4);
    });
  });

  group('não enviou', () {
    test(
      'counts the project recordings whose sending stopped for good',
      () async {
        for (final status in [
          'failed_conflict',
          'failed_description',
          'failed_exhausted',
          'failed_missing_file',
          'failed_refused_size_mismatch',
          'failed',
          'local',
        ]) {
          await seed(id: status, uploadStatus: status);
        }
        await seed(
          id: 'elsewhere',
          projectId: 'proj-2',
          uploadStatus: 'failed_conflict',
        );

        final container = makeContainer(online: false);
        await container.read(homeNotifierProvider.notifier).refreshAll();

        expect(container.read(homeNotifierProvider).notSentCount, 5);
      },
    );
  });

  group('web', () {
    test('reads the sending begun in this project and the server\'s '
        'missing details, and nothing stopped for good or sent', () async {
      await seed(id: 'begun', uploadStatus: 'web_uploading');
      await seed(id: 'stopped', uploadStatus: 'failed_conflict');
      await seed(id: 'sent', uploadStatus: 'verified');
      for (final id in ['elsewhere', 'elsewhere-too']) {
        await seed(id: id, projectId: 'proj-2', uploadStatus: 'web_uploading');
      }
      final container = makeContainer(
        web: true,
        projectStats: () =>
            Future.value(const ProjectStats(recordingsWithReviewFlags: 9)),
      );
      await container.read(projectStatsProvider('proj-1').future);
      await container.read(homeNotifierProvider.notifier).refreshAll();

      final state = container.read(homeNotifierProvider);
      expect(state.notFinishedCount, 1);
      expect(state.incompleteCount, 9);
      expect(state.notSentCount, 0);
    });
  });
}
