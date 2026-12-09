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
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/auth/auth_state.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/features/auth/domain/entities/user.dart';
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
import 'package:oral_collector/features/recording/presentation/notifiers/stopped_web_sends_provider.dart';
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

class _SignedInAs extends AuthNotifier {
  _SignedInAs(this._id);

  final String _id;

  @override
  AuthState build() => AuthState(currentUser: _user(_id));

  void switchTo(String id) => state = AuthState(currentUser: _user(id));

  void signOut() => state = const AuthState();
}

User _user(String id) =>
    User(id: id, email: '$id@x.org', isPlatformAdmin: false);

class _QuietSync extends SyncNotifier {
  _QuietSync({bool online = true}) : _online = online;

  final bool _online;

  @override
  SyncState build() => SyncState(isOnline: _online);
}

class _HeldRepository extends LocalRecordingRepository {
  _HeldRepository(super.db);

  Completer<void>? held;

  @override
  Future<({int count, double durationSeconds})> getLocalOnlyStats(
    String projectId,
    String userId,
  ) async {
    final result = await super.getLocalOnlyStats(projectId, userId);
    await held?.future;
    return result;
  }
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
    String userId = 'a',
    String? description,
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
        userId: Value(userId),
        description: Value(description),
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
    String signedInAs = 'a',
    LocalRecordingRepository? local,
  }) {
    final container = ProviderContainer(
      overrides: [
        isWebPlatformProvider.overrideWithValue(web),
        authNotifierProvider.overrideWith(() => _SignedInAs(signedInAs)),
        localRecordingRepositoryProvider.overrideWithValue(local ?? repo),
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

  group('the seconds only this device holds, by genre', () {
    test('adds up to the device part of the total', () async {
      await seed(id: 'p1', genreId: 'p', durationSeconds: 600);
      await seed(id: 'p2', genreId: 'p', uploadStatus: 'failed_exhausted');
      await seed(id: 'n1', genreId: 'n', registerId: null);
      await seed(id: 'u1', genreId: kUnclassifiedGenreId, registerId: null);
      await seed(id: 'sent', genreId: 'p', uploadStatus: 'uploaded');
      await seed(id: 'theirs', genreId: 'p', userId: 'b');
      await seed(id: 'elsewhere', genreId: 'p', projectId: 'proj-2');

      final container = makeContainer(
        genreStats: const {
          'n': GenreStat(
            genreId: 'n',
            totalDurationSeconds: 1800,
            recordingCount: 1,
          ),
        },
      );
      await container.read(homeNotifierProvider.notifier).refreshAll();

      final state = container.read(homeNotifierProvider);
      expect(state.unsentSecondsByGenre, {
        'p': 660.0,
        'n': 60.0,
        kUnclassifiedGenreId: 60.0,
      });
      expect(state.totalDuration, 2580);
    });

    test('is empty on the web and with nobody signed in', () async {
      await seed(id: 'p1', genreId: 'p', uploadStatus: 'web_uploading');
      final web = makeContainer(web: true);
      await web.read(homeNotifierProvider.notifier).refreshAll();
      expect(web.read(homeNotifierProvider).unsentSecondsByGenre, isEmpty);

      final device = makeContainer();
      await device.read(homeNotifierProvider.notifier).refreshAll();
      (device.read(authNotifierProvider.notifier) as _SignedInAs).signOut();
      await pumpEventQueue();
      expect(device.read(homeNotifierProvider).unsentSecondsByGenre, isEmpty);
    });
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
          await seed(id: status, uploadStatus: status, description: 'Short');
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

  group('a take parked for a description nobody wrote', () {
    test('is a missing ficha, not a send that needs the person', () async {
      await seed(id: 'parked', uploadStatus: 'failed_description');
      await seed(
        id: 'blank',
        uploadStatus: 'failed_description',
        description: ' ',
      );

      final container = makeContainer(online: false);
      await container.read(homeNotifierProvider.notifier).refreshAll();

      final state = container.read(homeNotifierProvider);
      expect((state.notSentCount, state.incompleteCount), (0, 2));
    });
  });

  group('two people on one device', () {
    const flagged = '["missing_field"]';

    Future<void> seedShared() async {
      await seed(id: 'a-sent-not', uploadStatus: 'failed_exhausted');
      await seed(
        id: 'a-no-genre',
        uploadStatus: 'failed_exhausted',
        genreId: kUnclassifiedGenreId,
        registerId: null,
      );
      await seed(
        id: 'b-stopped',
        uploadStatus: 'failed_exhausted',
        userId: 'b',
      );
    }

    test('each person reads only their own pending recordings', () async {
      await seedShared();

      for (final (person, notSent, missing, total) in [
        ('a', 2, 1, 2),
        ('b', 1, 0, 1),
      ]) {
        final container = makeContainer(signedInAs: person);
        await container.read(homeNotifierProvider.notifier).refreshAll();

        final state = container.read(homeNotifierProvider);
        expect(state.notSentCount, notSent, reason: 'não enviou de $person');
        expect(state.incompleteCount, missing, reason: 'sem ficha de $person');
        expect(state.totalRecordings, total, reason: 'total de $person');
        expect(state.unclassifiedCount, missing);
      }
    });

    test('the device rows of the other person with review flags do not '
        'reach this person', () async {
      await seed(id: 'b-flagged', reviewFlagsJson: flagged, userId: 'b');

      final container = makeContainer();
      await container.read(homeNotifierProvider.notifier).refreshAll();

      expect(container.read(homeNotifierProvider).incompleteCount, 0);
    });

    test('what the server holds, authored by the other person and missing '
        'its genre, still counts for this person', () async {
      await seed(
        id: 'b-on-server',
        uploadStatus: 'verified',
        genreId: kUnclassifiedGenreId,
        registerId: null,
        userId: 'b',
      );
      final container = makeContainer(
        projectStats: () =>
            Future.value(const ProjectStats(recordingsWithReviewFlags: 1)),
      );
      await container.read(projectStatsProvider('proj-1').future);
      await container.read(homeNotifierProvider.notifier).refreshAll();

      expect(container.read(homeNotifierProvider).incompleteCount, 1);
    });

    test('a change of person with the app open moves the numbers with no '
        'restart', () async {
      await seedShared();
      final container = makeContainer();
      await container.read(homeNotifierProvider.notifier).refreshAll();
      expect(container.read(homeNotifierProvider).notSentCount, 2);

      final auth = container.read(authNotifierProvider.notifier) as _SignedInAs;
      auth.signOut();
      await pumpEventQueue();
      expect(container.read(homeNotifierProvider).notSentCount, 0);

      auth.switchTo('b');
      await pumpEventQueue();

      final state = container.read(homeNotifierProvider);
      expect(state.notSentCount, 1);
      expect(state.incompleteCount, 0);
    });

    test('a load still running for the person who signed out does not '
        'write over the numbers read after', () async {
      await seedShared();
      final held = _HeldRepository(db)..held = Completer<void>();
      final container = makeContainer(local: held);
      final slow = container.read(homeNotifierProvider.notifier).refreshAll();
      await pumpEventQueue();

      (container.read(authNotifierProvider.notifier) as _SignedInAs).signOut();
      await pumpEventQueue();
      held.held!.complete();
      await slow;

      expect(container.read(homeNotifierProvider).totalRecordings, 0);
    });

    test('on the web each person reads only their own sending begun', () async {
      await seed(id: 'a-begun', uploadStatus: 'web_uploading');
      await seed(id: 'b-begun', uploadStatus: 'web_uploading', userId: 'b');

      for (final person in ['a', 'b']) {
        final container = makeContainer(web: true, signedInAs: person);
        await container.read(homeNotifierProvider.notifier).refreshAll();

        expect(
          container.read(homeNotifierProvider).notFinishedCount,
          1,
          reason: 'não terminou de $person',
        );
      }
    });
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

    test('counts the rows of «Precisa de você», and follows them without '
        'a refresh', () async {
      await seed(id: 'begun', uploadStatus: 'web_uploading');
      await seed(id: 'theirs', uploadStatus: 'web_uploading', userId: 'b');
      final container = makeContainer(web: true);
      container.read(homeNotifierProvider);
      await pumpEventQueue();

      expect(container.read(homeNotifierProvider).notFinishedCount, 1);

      await seed(id: 'stopped-now', uploadStatus: 'web_uploading');
      await pumpEventQueue();

      expect(
        container.read(homeNotifierProvider).notFinishedCount,
        container.read(stoppedWebSendsProvider).length,
      );
      expect(container.read(homeNotifierProvider).notFinishedCount, 2);
    });
  });
}
