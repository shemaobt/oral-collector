/// The metadata outbox's persisted state (ENG-403).
///
/// An edit made offline is written to the local row and used to stop there.
/// These pin the columns that remember the server is still owed it: what is
/// owed, the retry bookkeeping, and the terminal states that take a row out of
/// the queue for good.
library;

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/config/upload_retry_policy.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/features/recording/data/repositories/local_recording_repository.dart';
import 'package:oral_collector/features/recording/domain/entities/pending_metadata_field.dart';

void main() {
  late AppDatabase db;
  late LocalRecordingRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = LocalRecordingRepository(db);
  });
  tearDown(() => db.close());

  Future<void> markPending(
    String id,
    Set<PendingMetadataField> fields, {
    String editedBy = 'user-a',
  }) => repo.markMetadataPending(id, fields, editedBy: editedBy);

  Future<void> seed({
    String id = 'rec-1',
    String? serverId = 'srv-1',
    DateTime? createdAt,
    String? userId,
  }) async {
    await repo.insertRecording(
      LocalRecordingsCompanion(
        id: Value(id),
        projectId: const Value('proj'),
        genreId: const Value('genre-1'),
        localFilePath: Value('/audio/$id.m4a'),
        serverId: Value(serverId),
        userId: Value(userId),
        uploadStatus: const Value('verified'),
        recordedAt: Value(DateTime.utc(2026, 5, 1)),
        createdAt: Value(createdAt ?? DateTime.utc(2026, 5, 1)),
      ),
    );
  }

  group('whose marks show (ENG-3308)', () {
    test('the outbox holds only the edits the person made', () async {
      await seed(id: 'a', serverId: 's-a');
      await seed(id: 'b', serverId: 's-b');
      await markPending('a', {PendingMetadataField.title}, editedBy: 'A');
      await markPending('b', {PendingMetadataField.title}, editedBy: 'B');
      await seed(id: 'c', serverId: 's-c', userId: 'A');
      await repo.markMetadataPending('c', {
        PendingMetadataField.title,
      }, editedBy: null);

      final outbox = await repo.watchMetadataOutbox('A').first;

      expect(outbox.keys, unorderedEquals(['a', 's-a', 'c', 's-c']));
    });

    test('an unsettled upload shows only to who made the change', () async {
      await seed(id: 'a', serverId: 's-a', userId: 'A');
      await seed(id: 'b', serverId: 's-b', userId: 'B');
      await seed(id: 'c', serverId: 's-c', userId: 'B');
      await markPending('c', {PendingMetadataField.audio}, editedBy: 'A');
      for (final id in ['a', 'b', 'c']) {
        await repo.resetRetryCount(id);
      }

      final unsettled = await repo.watchUnsettledUploads('A').first;

      expect(unsettled.keys, unorderedEquals(['a', 's-a', 'c', 's-c']));
    });
  });

  group('marking an edit as owed', () {
    test('names the fields and queues the row', () async {
      await seed();

      await markPending('rec-1', {PendingMetadataField.cleaningStatus});

      final row = (await repo.getRecordingById('rec-1'))!;
      expect(row.metadataSyncStatus, MetadataSyncStatus.pending);
      expect(decodePendingMetadataFields(row.pendingMetadataJson), {
        PendingMetadataField.cleaningStatus,
      });
    });

    test('a manager editing an author\'s recording is who the edit belongs '
        'to', () async {
      await seed(userId: 'author-c');

      await repo.markMetadataPending('rec-1', {
        PendingMetadataField.title,
      }, editedBy: 'manager-a');

      final row = (await repo.getRecordingById('rec-1'))!;
      expect(row.metadataEditedByUserId, 'manager-a');
      expect(row.userId, 'author-c');
    });

    test('survives a restart', () async {
      await seed();
      await markPending('rec-1', {PendingMetadataField.title});

      // A fresh repository over the same database is what the next launch
      // sees: the pendency is a column, not something held in memory.
      final afterRestart = LocalRecordingRepository(db);
      final row = (await afterRestart.getRecordingById('rec-1'))!;

      expect(row.metadataSyncStatus, MetadataSyncStatus.pending);
      expect(decodePendingMetadataFields(row.pendingMetadataJson), {
        PendingMetadataField.title,
      });
      expect(
        await afterRestart.getPendingMetadataSyncsOf('user-a'),
        hasLength(1),
      );
    });

    test('unions successive edits instead of replacing them', () async {
      await seed();

      await markPending('rec-1', {PendingMetadataField.title});
      await markPending('rec-1', {PendingMetadataField.description});

      final row = (await repo.getRecordingById('rec-1'))!;
      expect(decodePendingMetadataFields(row.pendingMetadataJson), {
        PendingMetadataField.title,
        PendingMetadataField.description,
      });
    });

    test('hands a re-edited row a fresh retry budget', () async {
      // A new edit is a new intent: it must lift a terminal status and make the
      // row drainable again. This is the exit from a title clash — the rename
      // is what clears it.
      await seed();
      await markPending('rec-1', {PendingMetadataField.title});
      await repo.markMetadataSyncTerminal(
        'rec-1',
        status: MetadataSyncStatus.failedConflict,
      );

      await markPending('rec-1', {PendingMetadataField.title});

      final row = (await repo.getRecordingById('rec-1'))!;
      expect(row.metadataSyncStatus, MetadataSyncStatus.pending);
      expect(row.metadataRetryCount, 0);
      expect(row.metadataLastRetryAt, isNull);
    });
  });

  group('what the drain selects', () {
    test('only rows that owe something, oldest first', () async {
      await seed(id: 'newer', createdAt: DateTime.utc(2026, 5, 2));
      await seed(id: 'older', createdAt: DateTime.utc(2026, 5, 1));
      await seed(id: 'quiet');
      await markPending('newer', {PendingMetadataField.title});
      await markPending('older', {PendingMetadataField.title});

      final pending = await repo.getPendingMetadataSyncsOf('user-a');

      expect(pending.map((r) => r.id), ['older', 'newer']);
    });

    test(
      'only the asked person\'s rows, oldest first; nobody\'s, none',
      () async {
        await seed(id: 'a-newer', createdAt: DateTime.utc(2026, 5, 3));
        await seed(id: 'b', createdAt: DateTime.utc(2026, 5, 1));
        await seed(id: 'a-older', createdAt: DateTime.utc(2026, 5, 2));
        await markPending('a-newer', {PendingMetadataField.title});
        await markPending('b', {
          PendingMetadataField.title,
        }, editedBy: 'user-b');
        await markPending('a-older', {PendingMetadataField.title});

        final ofA = await repo.getPendingMetadataSyncsOf('user-a');

        expect(ofA.map((r) => r.id), ['a-older', 'a-newer']);
        expect(await repo.getPendingMetadataSyncsOf(null), isEmpty);
      },
    );

    test('never a row the server has never seen', () async {
      // Without a serverId there is nothing to PATCH — the metadata rides along
      // on the upload's create call instead.
      await seed(id: 'rec-1', serverId: null);
      await markPending('rec-1', {PendingMetadataField.title});

      expect(await repo.getPendingMetadataSyncsOf('user-a'), isEmpty);
    });

    test('never a row parked in a terminal state', () async {
      await seed();
      await markPending('rec-1', {PendingMetadataField.title});
      await repo.markMetadataSyncTerminal(
        'rec-1',
        status: MetadataSyncStatus.failedForbidden,
      );

      expect(await repo.getPendingMetadataSyncsOf('user-a'), isEmpty);
    });
  });

  group('clearing what the server took', () {
    test(
      'drops the pushed fields and leaves the row out of the queue',
      () async {
        await seed();
        await markPending('rec-1', {PendingMetadataField.title});

        await repo.clearPendingMetadataFields('rec-1', {
          PendingMetadataField.title,
        });

        final row = (await repo.getRecordingById('rec-1'))!;
        expect(row.metadataSyncStatus, MetadataSyncStatus.synced);
        expect(row.pendingMetadataJson, '[]');
        expect(await repo.getPendingMetadataSyncsOf('user-a'), isEmpty);
      },
    );

    test('leaves a terminal verdict alone when fields remain', () async {
      // A clear is not a new intent. Rewriting `pending` here erases the reason
      // the row was retired and puts it back in the queue with a spent budget —
      // retired again on its first failure. Only markMetadataPending revives a
      // row, and it says so: with a fresh budget.
      await seed();
      await markPending('rec-1', {
        PendingMetadataField.title,
        PendingMetadataField.cleaningStatus,
      });
      await repo.markMetadataSyncTerminal(
        'rec-1',
        status: MetadataSyncStatus.failedForbidden,
      );

      await repo.clearPendingMetadataFields('rec-1', {
        PendingMetadataField.cleaningStatus,
      });

      final row = (await repo.getRecordingById('rec-1'))!;
      expect(row.metadataSyncStatus, MetadataSyncStatus.failedForbidden);
      expect(row.metadataRetryCount, kMaxUploadRetries);
      expect(decodePendingMetadataFields(row.pendingMetadataJson), {
        PendingMetadataField.title,
      });
      expect(await repo.getPendingMetadataSyncsOf('user-a'), isEmpty);
    });

    test('releases a terminal row once nothing is owed', () async {
      // Nothing outstanding means no verdict left to keep, so the row goes back
      // to a clean slate rather than wearing a refusal about an empty set.
      await seed();
      await markPending('rec-1', {PendingMetadataField.title});
      await repo.markMetadataSyncTerminal(
        'rec-1',
        status: MetadataSyncStatus.failedForbidden,
      );

      await repo.clearPendingMetadataFields('rec-1', {
        PendingMetadataField.title,
      });

      final row = (await repo.getRecordingById('rec-1'))!;
      expect(row.metadataSyncStatus, MetadataSyncStatus.synced);
      expect(row.metadataRetryCount, 0);
      expect(row.metadataLastRetryAt, isNull);
    });

    test('keeps the row queued while something is still owed', () async {
      await seed();
      await markPending('rec-1', {
        PendingMetadataField.title,
        PendingMetadataField.cleaningStatus,
      });

      await repo.clearPendingMetadataFields('rec-1', {
        PendingMetadataField.title,
      });

      final row = (await repo.getRecordingById('rec-1'))!;
      expect(row.metadataSyncStatus, MetadataSyncStatus.pending);
      expect(decodePendingMetadataFields(row.pendingMetadataJson), {
        PendingMetadataField.cleaningStatus,
      });
    });
  });

  group('spending the retry budget', () {
    test('counts one attempt and stamps the time', () async {
      await seed();
      await markPending('rec-1', {PendingMetadataField.title});

      await repo.markMetadataSyncFailed('rec-1');

      final row = (await repo.getRecordingById('rec-1'))!;
      expect(row.metadataSyncStatus, MetadataSyncStatus.pending);
      expect(row.metadataRetryCount, 1);
      expect(row.metadataLastRetryAt, isNotNull);
    });

    test('retires the row on the attempt that spends the last one', () async {
      await seed();
      await markPending('rec-1', {PendingMetadataField.title});

      for (var i = 0; i < kMaxUploadRetries; i++) {
        await repo.markMetadataSyncFailed('rec-1');
      }

      final row = (await repo.getRecordingById('rec-1'))!;
      expect(row.metadataSyncStatus, MetadataSyncStatus.failedExhausted);
      expect(row.metadataRetryCount, kMaxUploadRetries);
      // The edit itself is kept: the user still typed it, and the row is what
      // the screen reads to say what is stuck.
      expect(decodePendingMetadataFields(row.pendingMetadataJson), {
        PendingMetadataField.title,
      });
      expect(await repo.getPendingMetadataSyncsOf('user-a'), isEmpty);
    });
  });
}
