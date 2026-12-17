import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/auth/auth_state.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/database/database_provider.dart';
import 'package:oral_collector/features/auth/domain/entities/user.dart';
import 'package:oral_collector/features/storyteller/data/providers.dart';
import 'package:oral_collector/features/storyteller/domain/entities/storyteller.dart';
import 'package:oral_collector/features/storyteller/domain/repositories/storyteller_repository.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/project_storytellers_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';

class MockStorytellerApi extends Mock implements StorytellerRepository {}

class _FakeSyncNotifier extends SyncNotifier {
  _FakeSyncNotifier({required bool initialOnline})
    : _initialOnline = initialOnline;

  final bool _initialOnline;

  @override
  SyncState build() => SyncState(isOnline: _initialOnline);
}

class _SignedInAsA extends AuthNotifier {
  @override
  AuthState build() => const AuthState(
    currentUser: User(id: 'user-a', email: 'a@x.org', isPlatformAdmin: false),
  );

  void signInAsB() => state = const AuthState(
    currentUser: User(id: 'user-b', email: 'b@x.org', isPlatformAdmin: false),
  );
}

void main() {
  late AppDatabase db;
  late MockStorytellerApi mockApi;
  late ProviderContainer container;

  setUpAll(() {
    registerFallbackValue(StorytellerSex.male);
  });

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    mockApi = MockStorytellerApi();

    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        authNotifierProvider.overrideWith(_SignedInAsA.new),
        storytellerApiRepositoryProvider.overrideWithValue(mockApi),
        syncNotifierProvider.overrideWith(
          () => _FakeSyncNotifier(initialOnline: true),
        ),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  test(
    'the count of the last list outlives the cache, a failed refetch and an edit',
    () async {
      Storyteller maria({int? count, String name = 'Maria'}) => Storyteller(
        id: 's1',
        projectId: 'proj-1',
        name: name,
        sex: StorytellerSex.female,
        externalAcceptanceConfirmed: true,
        createdAt: DateTime(2026),
        recordingCount: count,
      );
      final notifier = container.read(
        projectStorytellersNotifierProvider.notifier,
      );
      int? held() => container
          .read(projectStorytellersNotifierProvider)
          .storytellers
          .single
          .recordingCount;

      when(
        () => mockApi.listByProject('proj-1'),
      ).thenAnswer((_) async => [maria(count: 14)]);
      await notifier.fetch('proj-1');
      expect(held(), 14);

      when(
        () => mockApi.listByProject('proj-1'),
      ).thenThrow(Exception('no answer'));
      await notifier.fetch('proj-1');
      expect(held(), 14);

      when(
        () => mockApi.update('s1', name: 'Maria Rosa'),
      ).thenAnswer((_) async => maria(name: 'Maria Rosa'));
      await notifier.update('s1', name: 'Maria Rosa');
      expect(held(), 14);

      when(
        () => mockApi.listByProject('proj-1'),
      ).thenAnswer((_) async => [maria()]);
      await notifier.fetch('proj-1');
      expect(held(), isNull);
    },
  );

  group('edit a storyteller not yet sent', () {
    Future<Storyteller> createMaria() async {
      final created = await container
          .read(projectStorytellersNotifierProvider.notifier)
          .create(
            projectId: 'proj-1',
            name: 'Maria',
            sex: StorytellerSex.female,
            age: 42,
            externalAcceptanceConfirmed: true,
            clientKey: newLocalStorytellerId(),
          );
      return created!;
    }

    test('the new name is kept on the phone and waits to be sent', () async {
      final maria = await createMaria();

      await container
          .read(projectStorytellersNotifierProvider.notifier)
          .update(maria.id, name: 'Maria Rosa');

      final state = container.read(projectStorytellersNotifierProvider);
      expect(state.error, isNull);
      expect(state.storytellers.single.name, 'Maria Rosa');
      final waiting = await container
          .read(localStorytellerRepositoryProvider)
          .getPendingSyncs();
      expect(waiting.single.name, 'Maria Rosa');
      expect(waiting.single.age, 42);
      verifyZeroInteractions(mockApi);
    });

    test('an edit while it is being sent fails and changes nothing', () async {
      final maria = await createMaria();
      final local = container.read(localStorytellerRepositoryProvider);
      await local.markUploading(maria.id);

      final updated = await container
          .read(projectStorytellersNotifierProvider.notifier)
          .update(maria.id, name: 'Maria Rosa');

      expect(updated, isNull);
      final state = container.read(projectStorytellersNotifierProvider);
      expect(state.error, isNotNull);
      expect(state.storytellers.single.name, 'Maria');
      expect((await local.getById(maria.id))!.name, 'Maria');
      verifyZeroInteractions(mockApi);
    });
  });

  group('create offline (local-first)', () {
    test(
      'create() inserts storyteller locally without calling the API',
      () async {
        final notifier = container.read(
          projectStorytellersNotifierProvider.notifier,
        );

        final created = await notifier.create(
          projectId: 'proj-1',
          name: 'Maria',
          sex: StorytellerSex.female,
          age: 42,
          location: 'Aracaju',
          dialect: 'Nordestino',
          externalAcceptanceConfirmed: true,
          clientKey: newLocalStorytellerId(),
        );

        expect(created, isNotNull);
        expect(created!.name, 'Maria');
        expect(created.projectId, 'proj-1');
        expect(created.sex, StorytellerSex.female);
        verifyNever(
          () => mockApi.create(
            projectId: any(named: 'projectId'),
            name: any(named: 'name'),
            sex: any(named: 'sex'),
            age: any(named: 'age'),
            location: any(named: 'location'),
            dialect: any(named: 'dialect'),
            externalAcceptanceConfirmed: any(
              named: 'externalAcceptanceConfirmed',
            ),
            clientKey: any(named: 'clientKey'),
          ),
        );
      },
    );

    test('created storyteller appears in notifier state immediately', () async {
      final notifier = container.read(
        projectStorytellersNotifierProvider.notifier,
      );

      await notifier.create(
        projectId: 'proj-1',
        name: 'Carlos',
        sex: StorytellerSex.male,
        externalAcceptanceConfirmed: true,
        clientKey: newLocalStorytellerId(),
      );

      final state = container.read(projectStorytellersNotifierProvider);
      expect(state.storytellers.length, 1);
      expect(state.storytellers.single.name, 'Carlos');
    });

    test(
      'after another person signs in, the list no longer holds the first one\'s unsent storyteller',
      () async {
        final notifier = container.read(
          projectStorytellersNotifierProvider.notifier,
        );
        await notifier.create(
          projectId: 'proj-1',
          name: 'Of A',
          sex: StorytellerSex.male,
          externalAcceptanceConfirmed: true,
          clientKey: newLocalStorytellerId(),
        );

        (container.read(authNotifierProvider.notifier) as _SignedInAsA)
            .signInAsB();

        final state = container.read(projectStorytellersNotifierProvider);
        expect(state.storytellers.map((s) => s.name), isEmpty);
      },
    );

    test('created storyteller is persisted in local DB as pending', () async {
      final notifier = container.read(
        projectStorytellersNotifierProvider.notifier,
      );

      await notifier.create(
        projectId: 'proj-1',
        name: 'Ana',
        sex: StorytellerSex.female,
        externalAcceptanceConfirmed: true,
        clientKey: newLocalStorytellerId(),
      );

      final repo = container.read(localStorytellerRepositoryProvider);
      final pending = await repo.getPendingSyncs();
      expect(pending.length, 1);
      expect(pending.single.name, 'Ana');
      expect(pending.single.syncStatus, 'local');
      expect(pending.single.createdByUserId, 'user-a');
      final listed = await repo.getByProject('proj-1', 'user-a');
      expect(listed.map((s) => s.name), ['Ana']);
    });

    test(
      'after re-creating the notifier, pending storytellers are visible via fetch',
      () async {
        final notifier = container.read(
          projectStorytellersNotifierProvider.notifier,
        );
        await notifier.create(
          projectId: 'proj-1',
          name: 'Persistente',
          sex: StorytellerSex.female,
          externalAcceptanceConfirmed: true,
          clientKey: newLocalStorytellerId(),
        );

        container.invalidate(projectStorytellersNotifierProvider);

        when(
          () => mockApi.listByProject('proj-1'),
        ).thenAnswer((_) async => <Storyteller>[]);

        final fresh = container.read(
          projectStorytellersNotifierProvider.notifier,
        );
        await fresh.fetch('proj-1');

        final state = container.read(projectStorytellersNotifierProvider);
        expect(
          state.storytellers.any((s) => s.name == 'Persistente'),
          isTrue,
          reason:
              'pending storytellers persisted to DB must survive notifier rebuild',
        );
      },
    );
  });

  group('delete (local-pending vs synced)', () {
    test(
      'delete on a local-pending storyteller removes it locally without hitting the API',
      () async {
        final notifier = container.read(
          projectStorytellersNotifierProvider.notifier,
        );
        final created = await notifier.create(
          projectId: 'proj-1',
          name: 'Pending Delete',
          sex: StorytellerSex.male,
          externalAcceptanceConfirmed: true,
          clientKey: newLocalStorytellerId(),
        );

        final ok = await notifier.delete(created!.id);

        expect(ok, isTrue);
        verifyNever(() => mockApi.delete(any()));

        final state = container.read(projectStorytellersNotifierProvider);
        expect(state.storytellers.any((s) => s.id == created.id), isFalse);

        final repo = container.read(localStorytellerRepositoryProvider);
        final remaining = await repo.getByProject('proj-1', 'user-a');
        expect(remaining.any((s) => s.id == created.id), isFalse);
      },
    );
  });
}
