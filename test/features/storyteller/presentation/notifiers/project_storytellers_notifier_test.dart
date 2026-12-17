import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/errors/app_exception.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/storyteller/data/providers.dart';
import 'package:oral_collector/features/storyteller/data/repositories/local_storyteller_repository.dart';
import 'package:oral_collector/features/storyteller/domain/entities/storyteller.dart';
import 'package:oral_collector/features/storyteller/domain/repositories/storyteller_repository.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/project_storytellers_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';

class _MockApi extends Mock implements StorytellerRepository {}

class _MockLocal extends Mock implements LocalStorytellerRepository {}

class _FakeSyncNotifier extends SyncNotifier {
  _FakeSyncNotifier({required bool initialOnline})
    : _initialOnline = initialOnline;

  final bool _initialOnline;

  @override
  SyncState build() => SyncState(isOnline: _initialOnline);

  void setOnline(bool online) {
    state = state.copyWith(isOnline: online);
  }
}

Storyteller _makeStoryteller(String id, String name) => Storyteller(
  id: id,
  projectId: 'proj-1',
  name: name,
  sex: StorytellerSex.female,
  age: 40,
  location: null,
  dialect: null,
  externalAcceptanceConfirmed: true,
  createdAt: DateTime(2026, 1, 1),
);

void main() {
  late _MockApi api;
  late _MockLocal local;

  ProviderContainer makeContainer({
    required bool online,
    bool web = false,
    LocalStorytellerRepository? store,
  }) => ProviderContainer(
    overrides: [
      isWebPlatformProvider.overrideWithValue(web),
      storytellerApiRepositoryProvider.overrideWithValue(api),
      localStorytellerRepositoryProvider.overrideWithValue(store ?? local),
      syncNotifierProvider.overrideWith(
        () => _FakeSyncNotifier(initialOnline: online),
      ),
    ],
  );

  setUp(() {
    api = _MockApi();
    local = _MockLocal();
  });

  group('ProjectStorytellersNotifier.create — on the web', () {
    late LocalStorytellerRepository store;
    late ProviderContainer container;
    late ProjectStorytellersNotifier notifier;

    setUp(() {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      store = LocalStorytellerRepository(db);
      container = makeContainer(online: true, web: true, store: store);
      addTearDown(container.dispose);
      notifier = container.read(projectStorytellersNotifierProvider.notifier);
    });

    Storyteller answered(String id) => _makeStoryteller(
      id,
      'Maria',
    ).copyWith(age: 42, location: 'Aracaju', dialect: 'Nordestino');

    When<Future<Storyteller>> whenSent() => when(
      () => api.create(
        projectId: 'proj-1',
        name: 'Maria',
        sex: StorytellerSex.female,
        age: 42,
        location: 'Aracaju',
        dialect: 'Nordestino',
        externalAcceptanceConfirmed: true,
        clientKey: any(named: 'clientKey'),
      ),
    );

    Future<Storyteller?> create() => notifier.create(
      projectId: 'proj-1',
      name: 'Maria',
      sex: StorytellerSex.female,
      age: 42,
      location: 'Aracaju',
      dialect: 'Nordestino',
      externalAcceptanceConfirmed: true,
      clientKey: newLocalStorytellerId(),
    );

    test('returns and lists the server\'s storyteller, with nothing left to '
        'send', () async {
      whenSent().thenAnswer((_) async => answered('srv-1'));

      final created = await create();

      expect(created?.id, 'srv-1');
      final state = container.read(projectStorytellersNotifierProvider);
      expect(state.storytellers.map((s) => s.id), ['srv-1']);
      expect(state.error, isNull);
      final held = await store.getByProject('proj-1', null);
      expect(held.map((s) => s.id), ['srv-1']);
      expect(await store.getPendingSyncs(), isEmpty);
    });

    test('with no connection keeps nothing and reports the failure', () async {
      whenSent().thenThrow(const NetworkException());

      final created = await create();

      expect(created, isNull);
      final state = container.read(projectStorytellersNotifierProvider);
      expect(state.storytellers, isEmpty);
      expect(state.error, isA<NetworkException>());
      expect(state.isMutating, isFalse);
      expect(await store.getPendingSyncs(), isEmpty);
      expect(await store.getByProject('proj-1', null), isEmpty);
    });

    test('a list refresh failing meanwhile does not mark the saved storyteller '
        'as failed', () async {
      final answer = Completer<Storyteller>();
      whenSent().thenAnswer((_) => answer.future);
      when(
        () => api.listByProject('proj-1'),
      ).thenAnswer((_) async => throw const NetworkException());

      final creating = create();
      await notifier.fetch('proj-1');
      answer.complete(answered('srv-1'));

      expect((await creating)?.id, 'srv-1');
      expect(container.read(projectStorytellersNotifierProvider).error, isNull);
    });

    Future<List<String>> listedAndKept() async => [
      for (final s
          in container.read(projectStorytellersNotifierProvider).storytellers)
        s.id,
      for (final s in await store.getByProject('proj-1', null)) s.id,
    ];

    test(
      'a refresh asked before the save does not wipe the new storyteller',
      () async {
        whenSent().thenAnswer((_) async => answered('srv-1'));
        final asked = Completer<void>();
        final stale = Completer<List<Storyteller>>();
        when(() => api.listByProject('proj-1')).thenAnswer((_) {
          asked.complete();
          return stale.future;
        });

        final refresh = notifier.fetch('proj-1');
        await asked.future;
        await create();
        stale.complete([]);
        await refresh;

        expect(await listedAndKept(), ['srv-1', 'srv-1']);
      },
    );

    test('a refresh that already holds the new storyteller does not list them '
        'twice', () async {
      final answer = Completer<Storyteller>();
      whenSent().thenAnswer((_) => answer.future);
      when(
        () => api.listByProject('proj-1'),
      ).thenAnswer((_) async => [_makeStoryteller('srv-1', 'Maria')]);

      final creating = create();
      await notifier.fetch('proj-1');
      answer.complete(answered('srv-1'));
      await creating;

      expect(await listedAndKept(), ['srv-1', 'srv-1']);
    });

    test('a project switched to during the save does not list the new '
        'storyteller', () async {
      final answer = Completer<Storyteller>();
      whenSent().thenAnswer((_) => answer.future);
      when(() => api.listByProject(any())).thenAnswer((_) async => []);
      await notifier.fetch('proj-1');

      final creating = create();
      await notifier.fetch('proj-2');
      answer.complete(answered('srv-1'));

      expect((await creating)?.id, 'srv-1');
      final state = container.read(projectStorytellersNotifierProvider);
      expect(state.projectId, 'proj-2');
      expect(state.storytellers, isEmpty);
      final held = await store.getByProject('proj-1', null);
      expect(held.map((s) => s.id), ['srv-1']);
    });
  });

  group('ProjectStorytellersNotifier.fetch — offline behavior', () {
    test(
      'offline with cached storytellers paints cache, no API call, not loading',
      () async {
        final cached = [
          _makeStoryteller('s1', 'Alice'),
          _makeStoryteller('s2', 'Bob'),
        ];
        when(
          () => local.getByProject('proj-1', null),
        ).thenAnswer((_) async => cached);

        final container = makeContainer(online: false);
        addTearDown(container.dispose);

        await container
            .read(projectStorytellersNotifierProvider.notifier)
            .fetch('proj-1');

        final state = container.read(projectStorytellersNotifierProvider);
        expect(state.storytellers.map((s) => s.id), ['s1', 's2']);
        expect(state.isLoading, isFalse);
        verifyNever(() => api.listByProject(any()));
      },
    );

    test(
      'offline with empty cache ends with empty list, no API call, not loading',
      () async {
        when(
          () => local.getByProject('proj-1', null),
        ).thenAnswer((_) async => []);

        final container = makeContainer(online: false);
        addTearDown(container.dispose);

        await container
            .read(projectStorytellersNotifierProvider.notifier)
            .fetch('proj-1');

        final state = container.read(projectStorytellersNotifierProvider);
        expect(state.storytellers, isEmpty);
        expect(state.isLoading, isFalse);
        verifyNever(() => api.listByProject(any()));
      },
    );
  });

  group('ProjectStorytellersNotifier.fetch — online behavior', () {
    test('online fetches from API, persists, and ends with API list', () async {
      final fromApi = [
        _makeStoryteller('s1', 'Alice'),
        _makeStoryteller('s2', 'Bob'),
        _makeStoryteller('s3', 'Carol'),
      ];
      var stored = <Storyteller>[];
      when(
        () => local.getByProject('proj-1', null),
      ).thenAnswer((_) async => stored);
      when(() => api.listByProject('proj-1')).thenAnswer((_) async => fromApi);
      when(() => local.upsertAll(any(), any())).thenAnswer((invocation) async {
        stored = invocation.positionalArguments[0] as List<Storyteller>;
      });

      final container = makeContainer(online: true);
      addTearDown(container.dispose);

      await container
          .read(projectStorytellersNotifierProvider.notifier)
          .fetch('proj-1');

      final state = container.read(projectStorytellersNotifierProvider);
      expect(state.storytellers.map((s) => s.id), ['s1', 's2', 's3']);
      expect(state.isLoading, isFalse);
      verify(() => api.listByProject('proj-1')).called(1);
    });
  });

  group('ProjectStorytellersNotifier.fetch — another project meanwhile', () {
    final alice = [_makeStoryteller('s1', 'Alice')];
    for (final (slowPart, slowLocalRead, ends) in [
      (
        'local read',
        true,
        (Completer<List<Storyteller>> c) => c.complete(alice),
      ),
      ('answer', false, (Completer<List<Storyteller>> c) => c.complete(alice)),
      (
        'failed answer',
        false,
        (Completer<List<Storyteller>> c) => c.completeError(Exception('down')),
      ),
    ]) {
      test(
        'a slow $slowPart for the first project does not touch the second',
        () async {
          final slow = Completer<List<Storyteller>>();
          when(() => local.getByProject('proj-1', null)).thenAnswer(
            (_) => slowLocalRead ? slow.future : Future.value(<Storyteller>[]),
          );
          when(() => local.upsertAll(any(), any())).thenAnswer((_) async {});
          when(() => api.listByProject('proj-1')).thenAnswer(
            (_) => slowLocalRead ? Future.value(alice) : slow.future,
          );
          when(
            () => api.listByProject('proj-2'),
          ).thenAnswer((_) async => [_makeStoryteller('s9', 'Zed')]);
          when(
            () => local.getByProject('proj-2', null),
          ).thenAnswer((_) async => [_makeStoryteller('s9', 'Zed')]);

          final container = makeContainer(online: true);
          addTearDown(container.dispose);
          final notifier = container.read(
            projectStorytellersNotifierProvider.notifier,
          );

          final first = notifier.fetch('proj-1');
          await Future<void>.delayed(Duration.zero);
          await notifier.fetch('proj-2');
          ends(slow);
          await first;

          final state = container.read(projectStorytellersNotifierProvider);
          expect(state.projectId, 'proj-2');
          expect(state.storytellers.map((s) => s.id), ['s9']);
          expect(state.error, isNull);
        },
      );
    }
  });

  group('ProjectStorytellersNotifier.fetch — concurrent call dedupe', () {
    test(
      'two simultaneous fetch() calls for the same projectId only hit the API once',
      () async {
        when(
          () => local.getByProject('proj-1', null),
        ).thenAnswer((_) async => []);
        when(
          () => api.listByProject('proj-1'),
        ).thenAnswer((_) async => [_makeStoryteller('s1', 'Alice')]);
        when(() => local.upsertAll(any(), any())).thenAnswer((_) async {});

        final container = makeContainer(online: true);
        addTearDown(container.dispose);
        final notifier = container.read(
          projectStorytellersNotifierProvider.notifier,
        );

        // Fire both calls without awaiting between them — mirrors what happens
        // when StorytellersListScreen + StorytellerPicker both fire their
        // reconnect listeners on the same connectivity flip.
        await Future.wait([notifier.fetch('proj-1'), notifier.fetch('proj-1')]);

        verify(() => api.listByProject('proj-1')).called(1);
      },
    );

    test(
      'sequential fetch() calls (one completes before the next starts) both run',
      () async {
        when(
          () => local.getByProject('proj-1', null),
        ).thenAnswer((_) async => []);
        when(
          () => api.listByProject('proj-1'),
        ).thenAnswer((_) async => [_makeStoryteller('s1', 'Alice')]);
        when(() => local.upsertAll(any(), any())).thenAnswer((_) async {});

        final container = makeContainer(online: true);
        addTearDown(container.dispose);
        final notifier = container.read(
          projectStorytellersNotifierProvider.notifier,
        );

        // First fetch resolves before the second starts → second is NOT deduped.
        // This guards against the dedupe being too sticky and breaking
        // legitimate pull-to-refresh / reconnection retries.
        await notifier.fetch('proj-1');
        await notifier.fetch('proj-1');

        verify(() => api.listByProject('proj-1')).called(2);
      },
    );
  });

  group('ProjectStorytellersNotifier.fetch — offline → online transition', () {
    test(
      'first fetch offline short-circuits; second fetch (post-flip) hits the API',
      () async {
        var stored = <Storyteller>[];
        when(
          () => local.getByProject('proj-1', null),
        ).thenAnswer((_) async => stored);
        when(
          () => api.listByProject('proj-1'),
        ).thenAnswer((_) async => [_makeStoryteller('s1', 'Alice')]);
        when(() => local.upsertAll(any(), any())).thenAnswer((
          invocation,
        ) async {
          stored = invocation.positionalArguments[0] as List<Storyteller>;
        });

        final fakeSync = _FakeSyncNotifier(initialOnline: false);
        final container = ProviderContainer(
          overrides: [
            storytellerApiRepositoryProvider.overrideWithValue(api),
            localStorytellerRepositoryProvider.overrideWithValue(local),
            syncNotifierProvider.overrideWith(() => fakeSync),
          ],
        );
        addTearDown(container.dispose);

        final notifier = container.read(
          projectStorytellersNotifierProvider.notifier,
        );

        // Offline: no API call.
        await notifier.fetch('proj-1');
        verifyNever(() => api.listByProject(any()));

        // Flip online and re-invoke (mirrors the screen's reconnect listener).
        fakeSync.setOnline(true);
        await notifier.fetch('proj-1');

        verify(() => api.listByProject('proj-1')).called(1);
        final state = container.read(projectStorytellersNotifierProvider);
        expect(state.storytellers.map((s) => s.id), ['s1']);
      },
    );
  });
}
