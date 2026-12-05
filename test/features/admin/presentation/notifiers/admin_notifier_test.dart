import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/errors/api_exception.dart';
import 'package:oral_collector/core/observability/error_reporter.dart';
import 'package:oral_collector/features/admin/data/providers.dart';
import 'package:oral_collector/features/admin/domain/entities/admin_stats.dart';
import 'package:oral_collector/features/admin/domain/repositories/admin_repository.dart';
import 'package:oral_collector/features/admin/presentation/notifiers/admin_notifier.dart';
import 'package:oral_collector/features/admin/presentation/notifiers/admin_state.dart';
import 'package:oral_collector/features/genre/domain/entities/genre.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/recording/domain/entities/recording.dart';

class MockAdminRepository extends Mock implements AdminRepository {}

class _RecordingReporter implements ErrorReporter {
  final List<Object> reported = [];

  @override
  void reportError(
    Object error,
    StackTrace? stackTrace, {
    Map<String, String>? tags,
    Map<String, Object?>? context,
    ErrorLevel level = ErrorLevel.error,
  }) {
    reported.add(error);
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

void main() {
  late ProviderContainer container;
  late MockAdminRepository repo;
  late _RecordingReporter reporter;

  setUp(() {
    repo = MockAdminRepository();
    reporter = _RecordingReporter();
    when(() => repo.fetchCleaningQueue()).thenAnswer((_) async => []);
    container = ProviderContainer(
      overrides: [
        adminRepositoryProvider.overrideWithValue(repo),
        errorReporterProvider.overrideWithValue(reporter),
      ],
    );
  });

  tearDown(() => container.dispose());

  group('triggerBatchClean', () {
    test('counts successes, skips failures, and refreshes once', () async {
      when(() => repo.triggerClean('ok-1')).thenAnswer((_) async {});
      when(() => repo.triggerClean('bad')).thenThrow(Exception('nope'));
      when(() => repo.triggerClean('ok-2')).thenAnswer((_) async {});

      final notifier = container.read(adminNotifierProvider.notifier);
      final count = await notifier.triggerBatchClean(['ok-1', 'bad', 'ok-2']);

      expect(count, 2);
      // a failure mid-batch must not abort the remaining items
      verify(() => repo.triggerClean('ok-2')).called(1);
      verify(() => repo.fetchCleaningQueue()).called(1);
    });

    test('fans out the triggers concurrently (not one-at-a-time)', () async {
      var active = 0;
      var maxActive = 0;
      final gate = Completer<void>();
      when(() => repo.triggerClean(any())).thenAnswer((_) async {
        active++;
        if (active > maxActive) maxActive = active;
        await gate.future;
        active--;
      });

      final notifier = container.read(adminNotifierProvider.notifier);
      final ids = List.generate(10, (i) => 'r$i');
      final future = notifier.triggerBatchClean(ids);
      await Future<void>.delayed(const Duration(milliseconds: 20));

      // Bounded fan-out: runs concurrently but capped at the batch limit (6),
      // so an accidental unbounded Future.wait (10 in flight) is also caught.
      expect(maxActive, 6);

      gate.complete();
      await future;
    });
  });

  group('fetchAll', () {
    test('routes each repo result into its matching state slot', () async {
      const statsFixture = AdminStats(totalProjects: 7);
      final projectsFixture = [
        const Project(id: 'p1', name: 'Proj', languageId: 'l1'),
      ];
      final genresFixture = <Genre>[];
      final queueFixture = <Recording>[];

      when(() => repo.fetchStats()).thenAnswer((_) async => statsFixture);
      when(
        () => repo.fetchAllProjects(),
      ).thenAnswer((_) async => projectsFixture);
      when(() => repo.fetchAllGenres()).thenAnswer((_) async => genresFixture);
      when(
        () => repo.fetchCleaningQueue(),
      ).thenAnswer((_) async => queueFixture);

      final notifier = container.read(adminNotifierProvider.notifier);
      await notifier.fetchAll();

      final state = container.read(adminNotifierProvider);
      expect(state.stats?.totalProjects, 7);
      expect(state.projects, same(projectsFixture));
      expect(state.genres, same(genresFixture));
      expect(state.cleaningQueue, same(queueFixture));
      expect(state.isLoading, isFalse);
    });

    test(
      'a single failing fetch is isolated and reported: the other slots still '
      'load',
      () async {
        final projectsFixture = [
          const Project(id: 'p1', name: 'Proj', languageId: 'l1'),
        ];
        final genresFixture = <Genre>[];
        final queueFixture = <Recording>[];

        final statsErr = Exception('stats down');
        when(
          () => repo.fetchStats(),
        ).thenAnswer((_) => Future<AdminStats>.error(statsErr));
        when(
          () => repo.fetchAllProjects(),
        ).thenAnswer((_) async => projectsFixture);
        when(
          () => repo.fetchAllGenres(),
        ).thenAnswer((_) async => genresFixture);
        when(
          () => repo.fetchCleaningQueue(),
        ).thenAnswer((_) async => queueFixture);

        final notifier = container.read(adminNotifierProvider.notifier);
        await notifier.fetchAll();

        final state = container.read(adminNotifierProvider);
        expect(state.projects, same(projectsFixture));
        expect(state.genres, same(genresFixture));
        expect(state.cleaningQueue, same(queueFixture));
        expect(state.stats, isNull);
        expect(state.isLoading, isFalse);
        expect(reporter.reported, contains(statsErr));
      },
    );

    test(
      'reports unexpected fetch failures but suppresses UnauthorizedException',
      () async {
        final boom = Exception('projects down');
        when(() => repo.fetchStats()).thenAnswer(
          (_) => Future<AdminStats>.error(const UnauthorizedException()),
        );
        when(
          () => repo.fetchAllProjects(),
        ).thenAnswer((_) => Future<List<Project>>.error(boom));
        when(() => repo.fetchAllGenres()).thenAnswer((_) async => <Genre>[]);
        when(
          () => repo.fetchCleaningQueue(),
        ).thenAnswer((_) async => <Recording>[]);

        await container.read(adminNotifierProvider.notifier).fetchAll();

        expect(reporter.reported, contains(boom));
        expect(
          reporter.reported,
          isNot(contains(isA<UnauthorizedException>())),
        );
      },
    );

    test('names each part that failed until a later fetch loads it, and says '
        'nothing about genres', () async {
      when(
        () => repo.fetchStats(),
      ).thenAnswer((_) async => const AdminStats(totalProjects: 7));
      when(
        () => repo.fetchAllProjects(),
      ).thenAnswer((_) => Future<List<Project>>.error(Exception('down')));
      when(
        () => repo.fetchAllGenres(),
      ).thenAnswer((_) => Future<List<Genre>>.error(Exception('down')));

      final notifier = container.read(adminNotifierProvider.notifier);
      await notifier.fetchAll();

      var state = container.read(adminNotifierProvider);
      expect(state.stats?.totalProjects, 7);
      expect(state.failedParts, {AdminPart.projects});

      when(() => repo.fetchAllProjects()).thenAnswer((_) async => []);
      await notifier.fetchAll();

      expect(container.read(adminNotifierProvider).failedParts, isEmpty);

      when(
        () => repo.fetchStats(),
      ).thenAnswer((_) => Future<AdminStats>.error(Exception('down')));
      when(
        () => repo.fetchCleaningQueue(),
      ).thenAnswer((_) => Future<List<Recording>>.error(Exception('down')));
      await notifier.fetchAll();

      state = container.read(adminNotifierProvider);
      expect(state.failedParts, {AdminPart.stats, AdminPart.cleaningQueue});
    });
  });
}
