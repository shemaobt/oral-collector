import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_notifier.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_state.dart';
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/data/repositories/local_recording_repository.dart';
import 'package:oral_collector/features/storyteller/domain/entities/storyteller.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/project_storytellers_notifier.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/project_storytellers_state.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/recent_storytellers.dart';

class _Project extends ProjectNotifier {
  @override
  ProjectState build() => const ProjectState(
    activeProject: Project(id: 'proj-1', name: 'proj-1', languageId: 'pt'),
  );
}

class _Tellers extends ProjectStorytellersNotifier {
  _Tellers(this._names);

  final List<String> _names;

  @override
  ProjectStorytellersState build() => ProjectStorytellersState(
    projectId: 'proj-1',
    storytellers: [
      for (final n in _names)
        Storyteller(
          id: n,
          projectId: 'proj-1',
          name: n,
          sex: StorytellerSex.unknown,
          externalAcceptanceConfirmed: true,
          createdAt: DateTime(2026),
        ),
    ],
  );
}

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  var next = 0;
  Future<void> recorded(
    String? teller,
    DateTime at, {
    String project = 'proj-1',
  }) => LocalRecordingRepository(db).insertRecording(
    LocalRecordingsCompanion(
      id: Value('r${next++}'),
      projectId: Value(project),
      genreId: const Value('genre-1'),
      localFilePath: const Value('/x.m4a'),
      uploadStatus: const Value('local'),
      storytellerId: Value(teller),
      recordedAt: Value(at),
    ),
  );

  Future<List<String>> recent(List<String> inProject) async {
    final container = ProviderContainer(
      overrides: [
        localRecordingRepositoryProvider.overrideWithValue(
          LocalRecordingRepository(db),
        ),
        projectNotifierProvider.overrideWith(_Project.new),
        projectStorytellersNotifierProvider.overrideWith(
          () => _Tellers(inProject),
        ),
      ],
    );
    addTearDown(container.dispose);
    final list = await container.read(recentStorytellersProvider.future);
    return list.map((s) => s.name).toList();
  }

  const everyone = ['iraci', 'joaquim', 'teresa', 'antonio', 'natalina'];

  test(
    'the three last given to a recording of the project, newest first',
    () async {
      await recorded('iraci', DateTime(2026, 11, 23));
      await recorded('joaquim', DateTime(2026, 11, 22));
      await recorded('iraci', DateTime(2026, 11, 16));
      await recorded('teresa', DateTime(2026, 11, 1));
      await recorded('antonio', DateTime(2026, 10, 1));
      await recorded('natalina', DateTime(2026, 11, 24), project: 'proj-2');

      expect(await recent(everyone), ['iraci', 'joaquim', 'teresa']);
    },
  );

  test('a storyteller no longer in the project is skipped', () async {
    await recorded('iraci', DateTime(2026, 11, 23));
    await recorded('joaquim', DateTime(2026, 11, 22));
    await recorded('teresa', DateTime(2026, 11, 21));
    await recorded('antonio', DateTime(2026, 11, 20));

    expect(await recent(['joaquim', 'teresa', 'antonio']), [
      'joaquim',
      'teresa',
      'antonio',
    ]);
  });

  test('recordings without a storyteller do not count', () async {
    await recorded(null, DateTime(2026, 11, 23));
    await recorded('iraci', DateTime(2026, 11, 22));

    expect(await recent(everyone), ['iraci']);
  });

  test('is empty with no recording on the device', () async {
    expect(await recent(everyone), isEmpty);
  });
}
