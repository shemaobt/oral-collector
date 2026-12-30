import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/observability/error_reporter.dart';
import 'package:oral_collector/features/project/data/project_cache.dart';
import 'package:oral_collector/features/project/data/providers.dart';
import 'package:oral_collector/features/project/domain/entities/language.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/project/domain/entities/project_update.dart';
import 'package:oral_collector/features/project/domain/repositories/project_repository.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_notifier.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockProjectRepository extends Mock implements ProjectRepository {}

class _Reported extends NoopErrorReporter {
  final errors = <Object>[];

  @override
  void reportError(
    Object error,
    StackTrace? stackTrace, {
    Map<String, String>? tags,
    Map<String, Object?>? context,
    ErrorLevel level = ErrorLevel.error,
  }) => errors.add(error);
}

/// Cache fake whose [read] can be gated on a [Completer], forcing the
/// interleaving (fetch completes before hydration) that the static
/// SharedPreferences singleton makes unreachable. [read] returns a fixed
/// snapshot — unaffected by [write] — so a late hydration genuinely carries
/// the stale data the guard must reject.
class FakeProjectCache implements ProjectCache {
  FakeProjectCache({this.cached, this.gateRead = false});

  final ProjectCacheSnapshot? cached;
  final bool gateRead;
  final Completer<void> readGate = Completer<void>();

  @override
  Future<ProjectCacheSnapshot?> read() async {
    if (gateRead) await readGate.future;
    return cached;
  }

  List<Project>? written;

  @override
  Future<void> write(List<Project> projects, List<Language> languages) async {
    written = projects;
  }
}

class _SlowFirstWrite extends FakeProjectCache {
  _SlowFirstWrite({super.cached});

  final firstWrite = Completer<void>();

  @override
  Future<void> write(List<Project> projects, List<Language> languages) async {
    final first = written == null;
    written = projects;
    if (first) await firstWrite.future;
  }
}

class _FullDisk extends FakeProjectCache {
  _FullDisk({super.cached});

  @override
  Future<void> write(List<Project> projects, List<Language> languages) =>
      Future.error(Exception('no space left'));
}

Project _project(String id) =>
    Project(id: id, name: 'name-$id', languageId: 'lang-$id');

Project _projectWithStorytellers() => Project(
  id: 'p1',
  name: 'Kaingang stories',
  languageId: 'l1',
  description: 'Stories told by elders',
  memberCount: 3,
  recordingCount: 6,
  totalDurationSeconds: 125.5,
  storytellerCount: 4,
  createdAt: DateTime.utc(2026, 11, 1, 9, 30),
);

const _kaingang = Language(id: 'l1', name: 'Kaingang', code: 'kgp');

void main() {
  setUpAll(() => registerFallbackValue(const ProjectUpdate()));

  late MockProjectRepository repo;
  late _Reported reported;

  setUp(() {
    repo = MockProjectRepository();
    reported = _Reported();
    SharedPreferences.setMockInitialValues({});
  });

  List<Object?> editsAnswered(Project project) {
    final sent = <Object?>[];
    when(() => repo.updateProject(project.id, any())).thenAnswer((call) async {
      sent.add((call.positionalArguments[1] as ProjectUpdate).toJson());
      return project;
    });
    return sent;
  }

  ProviderContainer makeContainer(ProjectCache cache) {
    final container = ProviderContainer(
      overrides: [
        projectRepositoryProvider.overrideWithValue(repo),
        projectCacheProvider.overrideWithValue(cache),
        errorReporterProvider.overrideWithValue(reported),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('a read that ends after the person changed leaves the next one '
      'shared', () async {
    final answers = <Completer<List<Project>>>[];
    when(() => repo.listProjects()).thenAnswer((_) {
      answers.add(Completer());
      return answers.last.future;
    });
    when(() => repo.listLanguages()).thenAnswer((_) async => []);
    final container = makeContainer(FakeProjectCache());
    final notifier = container.read(projectNotifierProvider.notifier);
    final before = notifier.fetchProjects();
    container.invalidate(projectNotifierProvider);
    container.read(projectNotifierProvider);
    unawaited(notifier.fetchProjects());

    answers.first.complete([_project('theirs')]);
    await before;
    unawaited(notifier.fetchProjects());

    verify(() => repo.listProjects()).called(2);
  });

  test('a fetch asked before the person changed is dropped', () async {
    final cache = FakeProjectCache();
    final answer = Completer<List<Project>>();
    when(() => repo.listProjects()).thenAnswer((_) => answer.future);
    when(() => repo.listLanguages()).thenAnswer((_) async => []);
    final container = makeContainer(cache);
    final fetch = container
        .read(projectNotifierProvider.notifier)
        .fetchProjects();

    container.invalidate(projectNotifierProvider);
    answer.complete([_project('theirs')]);
    await fetch;

    expect(container.read(projectNotifierProvider).projects, isEmpty);
    expect(cache.written, isNull);
  });

  test(
    'a completed fetch is not overwritten by a late stale-cache hydration',
    () async {
      final cache = FakeProjectCache(
        cached: ProjectCacheSnapshot(
          projects: [_project('stale-1'), _project('stale-2')],
          languages: const [Language(id: 'l-stale', name: 'Stale', code: 'st')],
        ),
        gateRead: true,
      );
      when(() => repo.listProjects()).thenAnswer(
        (_) async => [_project('srv-1'), _project('srv-2'), _project('srv-3')],
      );
      when(() => repo.listLanguages()).thenAnswer(
        (_) async => [const Language(id: 'l-srv', name: 'Server', code: 'sv')],
      );

      final container = makeContainer(cache);
      // build() fires _hydrateFromCache, which parks inside the gated read().
      final notifier = container.read(projectNotifierProvider.notifier);

      await notifier.fetchProjects(); // completes: server data + lastFetched

      var state = container.read(projectNotifierProvider);
      expect(state.projects.map((p) => p.id).toList(), [
        'srv-1',
        'srv-2',
        'srv-3',
      ]);
      expect(state.lastFetched, isNotNull);

      cache.readGate.complete(); // release the late hydration
      await pumpEventQueue();

      state = container.read(projectNotifierProvider);
      expect(
        state.projects.map((p) => p.id).toList(),
        ['srv-1', 'srv-2', 'srv-3'],
        reason:
            'stale cache must not overwrite server data after a completed fetch',
      );
    },
  );

  test('cached projects hydrate state when no fetch occurs', () async {
    final cache = FakeProjectCache(
      cached: ProjectCacheSnapshot(
        projects: [_project('cached-1'), _project('cached-2')],
        languages: const [Language(id: 'l1', name: 'Lang', code: 'ln')],
      ),
    );
    final container = makeContainer(cache);

    container.read(projectNotifierProvider);
    await pumpEventQueue();

    final state = container.read(projectNotifierProvider);
    expect(state.projects.map((p) => p.id).toList(), ['cached-1', 'cached-2']);
    expect(state.lastFetched, isNull);
  });

  test(
    'a project with storytellers keeps every field when its language name is filled in',
    () async {
      final fetched = _projectWithStorytellers();
      when(() => repo.listProjects()).thenAnswer((_) async => [fetched]);
      when(() => repo.listLanguages()).thenAnswer((_) async => [_kaingang]);
      final container = makeContainer(FakeProjectCache());

      await container.read(projectNotifierProvider.notifier).fetchProjects();

      final project = container.read(projectNotifierProvider).projects.single;
      expect(project.storytellerCount, 4, reason: 'the card showed 0');
      expect(
        project.toJson(),
        {
          ...fetched.toJson(),
          'language_name': 'Kaingang',
          'language_code': 'kgp',
        },
        reason: 'the rebuild copied fields by hand and dropped one',
      );
    },
  );

  test('the active project Home reads keeps its storyteller count', () async {
    when(
      () => repo.listProjects(),
    ).thenAnswer((_) async => [_projectWithStorytellers()]);
    when(() => repo.listLanguages()).thenAnswer((_) async => [_kaingang]);
    final container = makeContainer(FakeProjectCache());

    await container.read(projectNotifierProvider.notifier).fetchProjects();

    final active = container.read(projectNotifierProvider).activeProject;
    expect(active?.id, 'p1');
    expect(active?.storytellerCount, 4, reason: 'the Home tile showed 0');
  });

  test(
    'the cache is written with the storyteller count the server sent',
    () async {
      when(
        () => repo.listProjects(),
      ).thenAnswer((_) async => [_projectWithStorytellers()]);
      when(() => repo.listLanguages()).thenAnswer((_) async => [_kaingang]);
      final cache = FakeProjectCache();
      final container = makeContainer(cache);

      await container.read(projectNotifierProvider.notifier).fetchProjects();

      expect(
        cache.written?.single.storytellerCount,
        4,
        reason: 'the cache kept 0',
      );
    },
  );

  test(
    'the project just created stays active when the refresh after it fails',
    () async {
      when(
        () =>
            repo.createProject(name: 'Novo', languageId: 'l1', clientKey: 'k'),
      ).thenAnswer(
        (_) async => const Project(id: 'new', name: 'Novo', languageId: 'l1'),
      );
      when(() => repo.listProjects()).thenThrow(Exception('offline'));
      when(() => repo.listLanguages()).thenAnswer((_) async => [_kaingang]);
      final container = makeContainer(FakeProjectCache());
      final notifier = container.read(projectNotifierProvider.notifier);

      await notifier.createProject(
        name: 'Novo',
        languageId: 'l1',
        clientKey: 'k',
      );
      await notifier.fetchProjects();

      expect(
        container.read(projectNotifierProvider).activeProject?.id,
        'new',
        reason: 'Home was blank: a project held and none active',
      );
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('active_project_id'), 'new');
    },
  );

  for (final (answered, edits) in [
    (
      const Project(
        id: 'p-new',
        name: 'T',
        languageId: 'ter',
        description: 'B',
      ),
      [
        {'description': null},
      ],
    ),
    (
      const Project(id: 'p-new', name: 'T', languageId: 'ter', description: ''),
      <Object>[],
    ),
  ]) {
    test('a create answered with description "${answered.description}" for '
        'none sends $edits', () async {
      when(
        () => repo.createProject(name: 'T', languageId: 'ter', clientKey: 'k'),
      ).thenAnswer((_) async => answered);
      final sent = editsAnswered(answered);
      when(() => repo.listLanguages()).thenAnswer((_) async => []);
      final notifier = makeContainer(
        FakeProjectCache(),
      ).read(projectNotifierProvider.notifier);

      await notifier.createProject(
        name: 'T',
        languageId: 'ter',
        clientKey: 'k',
      );

      expect(sent, edits);
    });
  }

  testWidgets('a refresh during the create does not list it twice', (
    tester,
  ) async {
    const created = Project(id: 'p-new', name: 'Terena', languageId: 'ter');
    when(() => repo.listProjects()).thenAnswer((_) async => [_project('a')]);
    when(() => repo.listLanguages()).thenAnswer((_) async => []);
    final notifier = makeContainer(
      FakeProjectCache(),
    ).read(projectNotifierProvider.notifier);
    await notifier.fetchProjects();
    final answer = Completer<Project>();
    when(
      () =>
          repo.createProject(name: 'Terena', languageId: 'ter', clientKey: 'k'),
    ).thenAnswer((_) => answer.future);
    when(
      () => repo.listProjects(),
    ).thenAnswer((_) async => [_project('a'), created]);

    final creating = notifier.createProject(
      name: 'Terena',
      languageId: 'ter',
      clientKey: 'k',
    );
    await notifier.fetchProjects();
    answer.complete(created);
    await creating;

    expect(notifier.state.projects.map((p) => p.id), ['a', 'p-new']);
  });

  test('a saved edit changes only the name and the description', () async {
    const listed = Project(
      id: 'p1',
      name: 'Old',
      description: 'Before',
      languageId: 'l1',
      languageName: 'Kaingang',
      languageCode: 'kgp',
      memberCount: 2,
      recordingCount: 3,
      totalDurationSeconds: 90,
      storytellerCount: 4,
    );
    when(() => repo.updateProject('p1', any())).thenAnswer(
      (_) async => const Project(
        id: 'p1',
        name: 'New',
        description: 'Before',
        languageId: 'l1',
      ),
    );
    final container = makeContainer(
      FakeProjectCache(
        cached: const ProjectCacheSnapshot(projects: [listed], languages: []),
      ),
    );
    final notifier = container.read(projectNotifierProvider.notifier);
    await pumpEventQueue();
    await notifier.setActiveProject(listed);

    await notifier.updateProject('p1', const ProjectUpdate(name: 'New'));

    final state = container.read(projectNotifierProvider);
    for (final p in [state.projects.single, state.activeProject!]) {
      expect(p.name, 'New');
      expect(p.description, 'Before');
      expect(p.languageName, 'Kaingang');
      expect(p.languageCode, 'kgp');
      expect(
        [
          p.memberCount,
          p.recordingCount,
          p.totalDurationSeconds,
          p.storytellerCount,
        ],
        [2, 3, 90, 4],
      );
    }
  });

  group('the copy the phone starts from', () {
    final listed = _projectWithStorytellers().filledFrom(
      null,
      language: _kaingang,
    );
    const answered = Project(
      id: 'p1',
      name: 'New name',
      description: 'New description',
      languageId: 'l1',
    );
    const edit = ProjectUpdate(
      name: 'New name',
      description: 'New description',
    );

    test('after an edit it differs only in what was edited', () async {
      editsAnswered(answered);
      final cache = FakeProjectCache(
        cached: ProjectCacheSnapshot(
          projects: [_project('p0'), listed],
          languages: const [_kaingang],
        ),
      );
      final container = makeContainer(cache);
      final notifier = container.read(projectNotifierProvider.notifier);
      await notifier.waitForCache();

      await notifier.updateProject('p1', edit);

      expect(cache.written?.map((p) => p.toJson()), [
        _project('p0').toJson(),
        {
          ...listed.toJson(),
          'name': 'New name',
          'description': 'New description',
        },
      ]);
    });

    test('an edit of a project it does not hold leaves it alone', () async {
      editsAnswered(answered);
      final cache = FakeProjectCache();
      final notifier = makeContainer(
        cache,
      ).read(projectNotifierProvider.notifier);
      await notifier.waitForCache();

      await notifier.updateProject('p1', edit);

      expect(cache.written, isNull);
    });

    test('an edit the server took is not a failure when the phone cannot '
        'keep it', () async {
      editsAnswered(answered);
      final container = makeContainer(
        _FullDisk(
          cached: ProjectCacheSnapshot(projects: [listed], languages: const []),
        ),
      );
      final notifier = container.read(projectNotifierProvider.notifier);
      await notifier.waitForCache();

      await notifier.updateProject('p1', edit);

      final state = container.read(projectNotifierProvider);
      expect(state.error, isNull);
      expect(state.projects.single.name, 'New name');
      expect(reported.errors, hasLength(1));
    });
  });

  test('empty cache leaves state empty', () async {
    final cache = FakeProjectCache(cached: null);
    final container = makeContainer(cache);

    container.read(projectNotifierProvider);
    await pumpEventQueue();

    final state = container.read(projectNotifierProvider);
    expect(state.projects, isEmpty);
    expect(state.lastFetched, isNull);
  });

  test(
    "one project's answer landing mid-fetch keeps the fetched list on disk",
    () async {
      final cache = _SlowFirstWrite(
        cached: ProjectCacheSnapshot(
          projects: [_project('p1')],
          languages: const [],
        ),
      );
      when(
        () => repo.listProjects(),
      ).thenAnswer((_) async => [_project('p1'), _project('p2')]);
      when(() => repo.listLanguages()).thenAnswer((_) async => []);
      final container = makeContainer(cache);
      final notifier = container.read(projectNotifierProvider.notifier);
      await pumpEventQueue();

      final fetch = notifier.fetchProjects();
      await pumpEventQueue();
      final held = notifier.holdFromServer(_project('p1'));
      cache.firstWrite.complete();
      await Future.wait([fetch, held]);

      expect(cache.written!.map((p) => p.id), ['p1', 'p2']);
    },
  );
}
