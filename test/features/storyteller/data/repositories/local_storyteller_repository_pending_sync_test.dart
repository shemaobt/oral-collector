import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/features/storyteller/data/repositories/local_storyteller_repository.dart';
import 'package:oral_collector/features/storyteller/domain/entities/storyteller.dart';

void main() {
  late AppDatabase db;
  late LocalStorytellerRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = LocalStorytellerRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  Storyteller makeStoryteller({
    required String id,
    String projectId = 'proj-1',
    String name = 'João Silva',
    String createdByUserId = 'user-a',
    int? age,
  }) {
    return Storyteller(
      id: id,
      projectId: projectId,
      name: name,
      sex: StorytellerSex.male,
      age: age,
      externalAcceptanceConfirmed: true,
      createdAt: DateTime(2026, 1, 1),
      createdByUserId: createdByUserId,
    );
  }

  group('the id a storyteller can be sent as', () {
    const localId = 'stl_1795065034097_b202a0';

    test('is none while it waits to be sent', () async {
      await repo.insertLocal(makeStoryteller(id: localId));

      expect(await repo.sendableId(localId), isNull);
    });

    test('is its server id once sent', () async {
      await repo.insertLocal(makeStoryteller(id: localId));
      await repo.markUploaded(localId, 'srv-1');

      expect(await repo.sendableId(localId), 'srv-1');
    });

    test('is none for a local id whose row is gone', () async {
      expect(await repo.sendableId(localId), isNull);
    });

    test('is the id itself for a server id the phone never held', () async {
      expect(await repo.sendableId('srv-9'), 'srv-9');
    });

    group('after the list came from the server', () {
      setUp(() async {
        await repo.insertLocal(makeStoryteller(id: localId, name: 'Rosa'));
        await repo.insertLocal(makeStoryteller(id: 'stl_other', name: 'Ana'));
        await repo.markUploaded(localId, 'srv-1');
        await repo.markUploaded('stl_other', 'srv-2');
        for (var refresh = 0; refresh < 2; refresh++) {
          await repo.upsertAll([
            makeStoryteller(id: 'srv-1', name: 'Rosa Lima'),
            makeStoryteller(id: 'srv-2', name: 'Ana'),
          ], 'proj-1');
        }
      });

      test('is still the server id of that same person', () async {
        expect(await repo.sendableId(localId), 'srv-1');
        expect(await repo.sendableId('stl_other'), 'srv-2');
      });

      test('and each person is listed once', () async {
        final listed = await repo.getByProject('proj-1', 'user-a');
        expect(listed.map((s) => s.id), ['srv-2', 'srv-1']);
        expect(await repo.getPendingSyncs(), isEmpty);
      });

      test('and the temporary id reads as the person is now', () async {
        final names = await repo.namesByProject('proj-1', 'user-a');
        expect(names[localId], 'Rosa Lima');
        expect(names['srv-1'], 'Rosa Lima');
        expect((await repo.getById(localId))?.id, 'srv-1');
      });

      test('and is none once the person is deleted', () async {
        await repo.delete('srv-1');
        expect(await repo.sendableId(localId), isNull);
        expect(await repo.sendableId('stl_other'), 'srv-2');
      });
    });
  });

  group('reading rows back', () {
    test('a storyteller keeps who created it', () async {
      await repo.insertLocal(
        makeStoryteller(id: 's1', createdByUserId: 'user-a'),
      );

      final listed = await repo.getByProject('proj-1', 'user-a');
      final found = await repo.getById('s1');

      expect(listed.single.createdByUserId, 'user-a');
      expect(found?.createdByUserId, 'user-a');
    });
  });

  group('editing before the send', () {
    test('a row that failed to send takes the edit', () async {
      await repo.insertLocal(makeStoryteller(id: 'stl_1', age: 30));
      await repo.markFailed('stl_1');

      expect(await repo.updateUnsent('stl_1', name: 'Rosa'), isTrue);

      final row = (await repo.getPendingSyncs()).single;
      expect(row.name, 'Rosa');
      expect(row.age, 30);
      expect(row.syncStatus, 'failed');
    });

    test('a send cut short by the app closing can be edited again', () async {
      await repo.insertLocal(makeStoryteller(id: 'stl_1'));
      await repo.markUploading('stl_1');

      await repo.resetStuckUploading();

      expect(await repo.updateUnsent('stl_1', name: 'Rosa'), isTrue);
    });
  });

  group('insertLocal + getPendingSyncs', () {
    test(
      'storyteller inserted with syncStatus=local appears in getPendingSyncs',
      () async {
        final s = makeStoryteller(id: 'stl_local_1');

        await repo.insertLocal(s, syncStatus: 'local');

        final pending = await repo.getPendingSyncs();
        expect(pending.length, 1);
        expect(pending.single.id, 'stl_local_1');
        expect(pending.single.syncStatus, 'local');
        expect(pending.single.serverId, isNull);
      },
    );

    test('a storyteller created offline records who created it', () async {
      await repo.insertLocal(
        makeStoryteller(id: 'stl_of_a', createdByUserId: 'user-a'),
        syncStatus: 'local',
      );

      final row = await repo.getRowById('stl_of_a');
      expect(row!.createdByUserId, 'user-a');
    });

    test(
      'each person sees the server storytellers and only their own unsent ones',
      () async {
        await repo.upsertAll([
          makeStoryteller(id: 'srv-1', name: 'Server', createdByUserId: 'x'),
        ], 'proj-1');
        await repo.insertLocal(
          makeStoryteller(id: 'stl_a', name: 'Of A', createdByUserId: 'user-a'),
          syncStatus: 'local',
        );
        await repo.insertLocal(
          makeStoryteller(id: 'stl_b', name: 'Of B', createdByUserId: 'user-b'),
          syncStatus: 'local',
        );

        Future<Set<String>> listedFor(String userId) async => {
          for (final s in await repo.getByProject('proj-1', userId)) s.id,
        };
        expect(await listedFor('user-a'), {'srv-1', 'stl_a'});
        expect(await listedFor('user-b'), {'srv-1', 'stl_b'});
        expect(await repo.namesByProject('proj-1', 'user-a'), {
          'srv-1': 'Server',
          'stl_a': 'Of A',
        });
        expect(await repo.namesByProject('proj-1', null), {'srv-1': 'Server'});
      },
    );

    test(
      'a server refresh keeps another person\'s unsent storyteller and its values',
      () async {
        await repo.insertLocal(
          makeStoryteller(
            id: 'stl_a',
            name: 'Of A',
            age: 70,
            createdByUserId: 'user-a',
          ),
          syncStatus: 'local',
        );

        await repo.upsertAll([
          makeStoryteller(
            id: 'srv-1',
            name: 'Server',
            createdByUserId: 'user-b',
          ),
        ], 'proj-1');

        final ofA = (await repo.getByProject(
          'proj-1',
          'user-a',
        )).singleWhere((s) => s.id == 'stl_a');
        expect((ofA.name, ofA.age), ('Of A', 70));
        final row = await repo.getRowById('stl_a');
        expect((row!.syncStatus, row.createdByUserId), ('local', 'user-a'));
      },
    );
  });

  group('markUploaded', () {
    test(
      'after markUploaded the storyteller no longer appears in getPendingSyncs',
      () async {
        final s = makeStoryteller(id: 'stl_a');
        await repo.insertLocal(s, syncStatus: 'local');

        await repo.markUploaded('stl_a', 'srv-1');

        final pending = await repo.getPendingSyncs();
        expect(pending, isEmpty);
      },
    );

    test(
      'after markUploaded the row has serverId set and syncStatus=synced',
      () async {
        final s = makeStoryteller(id: 'stl_b', projectId: 'proj-1');
        await repo.insertLocal(s, syncStatus: 'local');

        await repo.markUploaded('stl_b', 'srv-2');

        final row = await repo.getRowById('stl_b');
        expect(row, isNotNull);
        expect(row!.serverId, 'srv-2');
        expect(row.syncStatus, 'synced');
      },
    );
  });

  group('markFailed', () {
    test('markFailed increments retryCount and keeps row in pending', () async {
      final s = makeStoryteller(id: 'stl_fail_1');
      await repo.insertLocal(s, syncStatus: 'local');

      await repo.markFailed('stl_fail_1');

      final pending = await repo.getPendingSyncs();
      expect(pending.length, 1);
      expect(pending.single.retryCount, 1);
      expect(pending.single.lastRetryAt, isNotNull);
      expect(pending.single.syncStatus, 'failed');
    });

    test('markFailed multiple times accumulates retryCount', () async {
      final s = makeStoryteller(id: 'stl_fail_2');
      await repo.insertLocal(s, syncStatus: 'local');

      await repo.markFailed('stl_fail_2');
      await repo.markFailed('stl_fail_2');
      await repo.markFailed('stl_fail_2');

      final pending = await repo.getPendingSyncs();
      expect(pending.single.retryCount, 3);
    });

    test('a storyteller that failed many times is still pending', () async {
      await repo.insertLocal(makeStoryteller(id: 'stl_max'));

      for (var i = 0; i < 50; i++) {
        await repo.markFailed('stl_max');
      }

      final pending = await repo.getPendingSyncs();
      expect(pending.single.id, 'stl_max');
    });
  });

  group('markUploading', () {
    test('markUploading is a no-op for pending visibility', () async {
      final s = makeStoryteller(id: 'stl_upl');
      await repo.insertLocal(s, syncStatus: 'local');

      await repo.markUploading('stl_upl');

      final pending = await repo.getPendingSyncs();
      expect(
        pending.where((p) => p.id == 'stl_upl').length,
        1,
        reason:
            'uploading row should still be returned so a retry can resume it',
      );
    });
  });

  group('upsertAll preserves pending rows', () {
    test(
      'server snapshot via upsertAll does NOT delete locally pending rows',
      () async {
        final pendingLocal = makeStoryteller(
          id: 'stl_pending',
          projectId: 'proj-1',
          name: 'Pending One',
        );
        await repo.insertLocal(pendingLocal, syncStatus: 'local');

        final serverItem = makeStoryteller(
          id: 'srv-100',
          projectId: 'proj-1',
          name: 'From Server',
        );
        await repo.upsertAll([serverItem], 'proj-1');

        final list = await repo.getByProject('proj-1', 'user-a');
        final ids = list.map((s) => s.id).toSet();
        expect(ids, containsAll(['stl_pending', 'srv-100']));
      },
    );

    test(
      'upsertAll updates existing synced rows but leaves pending intact',
      () async {
        final serverItem = makeStoryteller(
          id: 'srv-existing',
          projectId: 'proj-1',
          name: 'Old Name',
        );
        await repo.upsertAll([serverItem], 'proj-1');

        final pendingLocal = makeStoryteller(
          id: 'stl_keep',
          projectId: 'proj-1',
        );
        await repo.insertLocal(pendingLocal, syncStatus: 'local');

        final updated = makeStoryteller(
          id: 'srv-existing',
          projectId: 'proj-1',
          name: 'New Name',
        );
        await repo.upsertAll([updated], 'proj-1');

        final list = await repo.getByProject('proj-1', 'user-a');
        final names = {for (final s in list) s.id: s.name};
        expect(names['srv-existing'], 'New Name');
        expect(names['stl_keep'], 'João Silva');

        final pending = await repo.getPendingSyncs();
        expect(pending.any((p) => p.id == 'stl_keep'), isTrue);
      },
    );
  });

  group('upsertAll bulk write', () {
    test('persists every item from a multi-row server page', () async {
      await repo.upsertAll([
        makeStoryteller(id: 's1', name: 'Ana'),
        makeStoryteller(id: 's2', name: 'Bia'),
        makeStoryteller(id: 's3', name: 'Cida'),
      ], 'proj-1');

      final list = await repo.getByProject('proj-1', 'user-a');
      expect(list.map((s) => s.id).toSet(), {'s1', 's2', 's3'});
    });
  });
}
