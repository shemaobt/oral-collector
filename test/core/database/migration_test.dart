// Step-through migration tests for AppDatabase, driven by drift's SchemaVerifier
// against the committed per-version snapshots in drift_schemas/.
//
// These guard the upgrade path: a botched migration would strand (or, with a
// careless "fix", drop) un-uploaded recordings. See ENG-123.
import 'package:drift/drift.dart' show Value;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/database/app_database.dart';

import 'generated/schema.dart';
import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v13.dart' as v13;
import 'generated/schema_v14.dart' as v14;
import 'generated/schema_v15.dart' as v15;
import 'generated/schema_v16.dart' as v16;
import 'generated/schema_v17.dart' as v17;
import 'generated/schema_v6.dart' as v6;

void main() {
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  group('migrating a database at each historical version up to v18', () {
    // A user who skipped builds upgrades straight from their on-disk version to
    // the current schema. drift runs onUpgrade(from, 18) once. The resulting
    // schema must match the official v18 reference for every starting point —
    // indexes included, so a forgotten createIndex in onUpgrade fails here
    // (migrateAndValidate diffs indexes, not just tables and columns).
    for (var from = 1; from < 18; from++) {
      test('v$from -> v18 yields the expected v18 schema', () async {
        final connection = await verifier.startAt(from);
        final db = AppDatabase.forTesting(connection);
        try {
          await verifier.migrateAndValidate(db, 18);
        } finally {
          await db.close();
        }
      });
    }
  });

  group('migrating a database one version at a time', () {
    // stepByStep honors the `to` argument: onUpgrade(from, from + 1) must land
    // exactly on the next version's schema instead of running through to the
    // latest. migrateAndValidate diffs tables, columns and indexes, so every
    // single step is validated against its own snapshot in isolation.
    for (var from = 1; from < 18; from++) {
      test(
        'v$from -> v${from + 1} yields the expected v${from + 1} schema',
        () async {
          final connection = await verifier.startAt(from);
          final db = AppDatabase.forTesting(connection);
          try {
            await verifier.migrateAndValidate(db, from + 1);
          } finally {
            await db.close();
          }
        },
      );
    }
  });

  test(
    'preserves an un-uploaded recording across the full v1 -> v18 upgrade',
    () async {
      final schema = await verifier.schemaAt(1);

      // Seed one un-uploaded recording (uploadStatus stays 'local') using the v1
      // schema, on an independent connection to the shared raw database. Distinct
      // non-default values are set so a reset/recreate of the row is detectable.
      final oldDb = v1.DatabaseAtV1(schema.newConnection());
      await oldDb
          .into(oldDb.localRecordings)
          .insert(
            v1.LocalRecordingsCompanion.insert(
              id: 'rec-1',
              projectId: 'proj-1',
              genreId: 'genre-1',
              localFilePath: '/audio/rec-1.m4a',
              recordedAt: DateTime.fromMillisecondsSinceEpoch(
                1700000000 * 1000,
              ),
              title: const Value('My narration'),
              durationSeconds: const Value(42.5),
              fileSizeBytes: const Value(123456),
              retryCount: const Value(2),
            ),
          );
      await oldDb.close();

      // Run the real migration to v18 on the app's database class.
      final db = AppDatabase.forTesting(schema.newConnection());
      try {
        await verifier.migrateAndValidate(db, 18);

        final rows = await db.select(db.localRecordings).get();
        expect(rows, hasLength(1));
        final row = rows.single;
        expect(row.id, 'rec-1');
        expect(row.localFilePath, '/audio/rec-1.m4a');
        expect(row.uploadStatus, 'local');
        expect(row.title, 'My narration');
        expect(row.durationSeconds, 42.5);
        expect(row.fileSizeBytes, 123456);
        expect(row.retryCount, 2);
        expect(row.recordedAt.millisecondsSinceEpoch, 1700000000 * 1000);
        // A row written before review flags existed reads as owing nothing,
        // rather than as a null the entity mapper would have to guess about.
        expect(row.reviewFlagsJson, '[]');
        // Same for the metadata outbox (ENG-403): a row that predates it owes
        // the server no edit, so it must not be drained on first launch.
        expect(row.metadataSyncStatus, 'synced');
        expect(row.pendingMetadataJson, '[]');
        expect(row.metadataRetryCount, 0);
        expect(row.metadataLastRetryAt, isNull);
      } finally {
        await db.close();
      }
    },
  );

  test('preserves a storyteller across the v6 -> v18 upgrade', () async {
    final schema = await verifier.schemaAt(6);

    // Seed a storyteller at v6 — the version where local_storytellers exists
    // at its pre-sync 10-column shape, before serverId/syncStatus/retryCount/
    // lastRetryAt are added at v10. This proves the from5To6 (create) /
    // from9To10 (add sync columns) split upgrades a v6-shaped table without
    // duplicating columns.
    final oldDb = v6.DatabaseAtV6(schema.newConnection());
    await oldDb
        .into(oldDb.localStorytellers)
        .insert(
          v6.LocalStorytellersCompanion.insert(
            id: 'st-1',
            projectId: 'proj-1',
            name: 'Ada',
            sex: 'F',
            age: const Value(42),
          ),
        );
    await oldDb.close();

    final db = AppDatabase.forTesting(schema.newConnection());
    try {
      await verifier.migrateAndValidate(db, 18);

      final rows = await db.select(db.localStorytellers).get();
      expect(rows, hasLength(1));
      final row = rows.single;
      expect(row.id, 'st-1');
      expect(row.name, 'Ada');
      expect(row.sex, 'F');
      expect(row.age, 42);
      // Sync columns introduced at v10 land with their defaults.
      expect(row.syncStatus, 'synced');
      expect(row.retryCount, 0);
      expect(row.serverId, isNull);
    } finally {
      await db.close();
    }
  });

  test(
    'preserves sessions in every state across the v13 -> v14 upgrade',
    () async {
      final schema = await verifier.schemaAt(13);

      // The devices in the field carry sessions in all five states. v14 adds the
      // finalized-audio anchor (ENG-420); none of these rows can be reclassified
      // or back-filled by the migration, and the anchor must start out empty so
      // a reader can tell "never anchored" from "anchored".
      const states = [
        'active',
        'crashed',
        'completed',
        'recovered',
        'discarded',
      ];
      final oldDb = v13.DatabaseAtV13(schema.newConnection());
      for (final state in states) {
        await oldDb
            .into(oldDb.recordingSessions)
            .insert(
              v13.RecordingSessionsCompanion.insert(
                id: 'sess-$state',
                projectId: 'proj-1',
                genreId: 'genre-1',
                startedAt: DateTime.fromMillisecondsSinceEpoch(
                  1700000000 * 1000,
                ),
                status: Value(state),
                segmentPathsJson: const Value('["/audio/seg_0.wav"]'),
                totalDurationSeconds: const Value(1080.0),
                lastSegmentIndex: const Value(0),
              ),
            );
      }
      await oldDb.close();

      final db = AppDatabase.forTesting(schema.newConnection());
      try {
        await verifier.migrateAndValidate(db, 14);

        final rows = await db.select(db.recordingSessions).get();
        expect(rows, hasLength(states.length));
        for (final state in states) {
          final row = rows.singleWhere((r) => r.id == 'sess-$state');
          expect(row.status, state);
          expect(row.startedAt.millisecondsSinceEpoch, 1700000000 * 1000);
          expect(row.segmentPathsJson, '["/audio/seg_0.wav"]');
          expect(row.totalDurationSeconds, 1080.0);
          expect(row.lastSegmentIndex, 0);
          expect(row.finalizedAudioPath, isNull);
          expect(row.finalizedDurationSeconds, isNull);
        }
      } finally {
        await db.close();
      }
    },
  );

  test(
    'keeps pending work and leaves its owner empty across the v14 -> v15 upgrade',
    () async {
      final schema = await verifier.schemaAt(14);
      final recordedAt = DateTime.fromMillisecondsSinceEpoch(1700000000 * 1000);
      const sessionStates = [
        'active',
        'crashed',
        'completed',
        'recovered',
        'discarded',
      ];

      final oldDb = v14.DatabaseAtV14(schema.newConnection());
      await oldDb
          .into(oldDb.localRecordings)
          .insert(
            v14.LocalRecordingsCompanion.insert(
              id: 'rec-local',
              projectId: 'proj-1',
              genreId: 'genre-1',
              localFilePath: '/audio/rec-local.m4a',
              recordedAt: recordedAt,
              title: const Value('Not sent'),
              userId: const Value('author-1'),
              storytellerId: const Value('st-local'),
            ),
          );
      await oldDb
          .into(oldDb.localRecordings)
          .insert(
            v14.LocalRecordingsCompanion.insert(
              id: 'rec-edited',
              projectId: 'proj-1',
              genreId: 'genre-1',
              localFilePath: '/audio/rec-edited.m4a',
              recordedAt: recordedAt,
              title: const Value('Edited offline'),
              userId: const Value('author-2'),
              uploadStatus: const Value('uploaded'),
              serverId: const Value('srv-rec-edited'),
              metadataSyncStatus: const Value('pending'),
              pendingMetadataJson: const Value('["title"]'),
              metadataRetryCount: const Value(1),
            ),
          );
      await oldDb
          .into(oldDb.localStorytellers)
          .insert(
            v14.LocalStorytellersCompanion.insert(
              id: 'st-local',
              projectId: 'proj-1',
              name: 'Ada',
              sex: 'F',
              syncStatus: const Value('local'),
              retryCount: const Value(2),
            ),
          );
      for (final state in sessionStates) {
        await oldDb
            .into(oldDb.recordingSessions)
            .insert(
              v14.RecordingSessionsCompanion.insert(
                id: 'sess-$state',
                projectId: 'proj-1',
                genreId: 'genre-1',
                userId: const Value('author-1'),
                startedAt: recordedAt,
                status: Value(state),
                segmentPathsJson: const Value('["/audio/seg_0.wav"]'),
                totalDurationSeconds: const Value(1080.0),
                lastSegmentIndex: const Value(0),
                finalizedAudioPath: const Value('/audio/final.m4a'),
              ),
            );
      }
      await oldDb.close();

      final db = AppDatabase.forTesting(schema.newConnection());
      try {
        await verifier.migrateAndValidate(db, 15);

        final recordings = await db.select(db.localRecordings).get();
        expect(recordings, hasLength(2));
        final notSent = recordings.singleWhere((r) => r.id == 'rec-local');
        expect(notSent.uploadStatus, 'local');
        expect(notSent.title, 'Not sent');
        expect(notSent.userId, 'author-1');
        expect(notSent.storytellerId, 'st-local');
        expect(notSent.localFilePath, '/audio/rec-local.m4a');
        expect(notSent.recordedAt, recordedAt);
        expect(notSent.metadataSyncStatus, 'synced');
        expect(notSent.metadataEditedByUserId, isNull);
        final edited = recordings.singleWhere((r) => r.id == 'rec-edited');
        expect(edited.uploadStatus, 'uploaded');
        expect(edited.serverId, 'srv-rec-edited');
        expect(edited.title, 'Edited offline');
        expect(edited.userId, 'author-2');
        expect(edited.metadataSyncStatus, 'pending');
        expect(edited.pendingMetadataJson, '["title"]');
        expect(edited.metadataRetryCount, 1);
        expect(edited.metadataEditedByUserId, isNull);

        final storyteller = await db.select(db.localStorytellers).getSingle();
        expect(storyteller.id, 'st-local');
        expect(storyteller.name, 'Ada');
        expect(storyteller.sex, 'F');
        expect(storyteller.syncStatus, 'local');
        expect(storyteller.retryCount, 2);
        expect(storyteller.serverId, isNull);
        expect(storyteller.createdByUserId, isNull);

        final sessions = await db.select(db.recordingSessions).get();
        expect(sessions, hasLength(sessionStates.length));
        for (final state in sessionStates) {
          final session = sessions.singleWhere((s) => s.id == 'sess-$state');
          expect(session.status, state);
          expect(session.userId, 'author-1');
          expect(session.startedAt, recordedAt);
          expect(session.segmentPathsJson, '["/audio/seg_0.wav"]');
          expect(session.totalDurationSeconds, 1080.0);
          expect(session.lastSegmentIndex, 0);
          expect(session.finalizedAudioPath, '/audio/final.m4a');
        }
      } finally {
        await db.close();
      }
    },
  );

  test('marks no name as automatic across the upgrade from v15', () async {
    final schema = await verifier.schemaAt(15);
    final recordedAt = DateTime.fromMillisecondsSinceEpoch(1700000000 * 1000);
    const rows = {
      'rec-typed': ('Grandma story', 'local'),
      'rec-minute': ('23 Nov, 14:32', 'failed'),
      'rec-conflict': ('23 Nov, 14:32:07', 'failed_conflict'),
    };

    final oldDb = v15.DatabaseAtV15(schema.newConnection());
    for (final MapEntry(key: id, value: (title, status)) in rows.entries) {
      await oldDb
          .into(oldDb.localRecordings)
          .insert(
            v15.LocalRecordingsCompanion.insert(
              id: id,
              projectId: 'proj-1',
              genreId: 'genre-1',
              localFilePath: '/audio/$id.m4a',
              recordedAt: recordedAt,
              title: Value(title),
              userId: const Value('author-1'),
              uploadStatus: Value(status),
              retryCount: const Value(2),
            ),
          );
    }
    await oldDb.close();

    final db = AppDatabase.forTesting(schema.newConnection());
    try {
      await verifier.migrateAndValidate(db, 18);

      final recordings = await db.select(db.localRecordings).get();
      expect(recordings, hasLength(rows.length));
      for (final MapEntry(key: id, value: (title, status)) in rows.entries) {
        final row = recordings.singleWhere((r) => r.id == id);
        expect(row.title, title);
        expect(row.uploadStatus, status);
        expect(row.retryCount, 2);
        expect(row.userId, 'author-1');
        expect(row.localFilePath, '/audio/$id.m4a');
        expect(row.recordedAt, recordedAt);
        expect(row.automaticTitle, isNull);
      }
    } finally {
      await db.close();
    }
  });

  test('keeps every row and field, with no send time, across the upgrade '
      'from v16', () async {
    final schema = await verifier.schemaAt(16);
    final recordedAt = DateTime.fromMillisecondsSinceEpoch(1700000000 * 1000);
    final oldDb = v16.DatabaseAtV16(schema.newConnection());
    for (final (id, status, serverId) in [
      ('rec-local', 'local', null),
      ('rec-sent', 'uploaded', 'srv-1'),
      ('rec-failed', 'failed', null),
    ]) {
      await oldDb
          .into(oldDb.localRecordings)
          .insert(
            v16.LocalRecordingsCompanion.insert(
              id: id,
              projectId: 'proj-1',
              genreId: 'genre-1',
              localFilePath: '/audio/$id.m4a',
              recordedAt: recordedAt,
              userId: const Value('author-1'),
              uploadStatus: Value(status),
              serverId: Value(serverId),
              gcsUrl: Value(serverId == null ? null : 'gs://b/$id.m4a'),
              retryCount: const Value(2),
            ),
          );
    }
    final before = {
      for (final row in await oldDb.select(oldDb.localRecordings).get())
        row.id: row.toJson(),
    };
    await oldDb.close();

    final db = AppDatabase.forTesting(schema.newConnection());
    try {
      await verifier.migrateAndValidate(db, 18);

      final after = await db.select(db.localRecordings).get();
      expect(after.map((r) => r.uploadedAt), everyElement(isNull));
      expect({
        for (final row in after)
          row.id: row.toJson()
            ..remove('uploadedAt')
            ..remove('uploadStopCause'),
      }, before);
    } finally {
      await db.close();
    }
  });

  test('keeps every row and field, with no stop cause, across the v17 -> v18 '
      'upgrade', () async {
    final schema = await verifier.schemaAt(17);
    final recordedAt = DateTime.fromMillisecondsSinceEpoch(1700000000 * 1000);
    final oldDb = v17.DatabaseAtV17(schema.newConnection());
    for (final (id, status, retryCount) in [
      ('rec-local', 'local', 0),
      ('rec-failed', 'failed', 2),
      ('rec-stopped', 'failed_exhausted', 5),
    ]) {
      await oldDb
          .into(oldDb.localRecordings)
          .insert(
            v17.LocalRecordingsCompanion.insert(
              id: id,
              projectId: 'proj-1',
              genreId: 'genre-1',
              localFilePath: '/audio/$id.m4a',
              recordedAt: recordedAt,
              userId: const Value('author-1'),
              uploadStatus: Value(status),
              retryCount: Value(retryCount),
              lastRetryAt: Value(recordedAt),
            ),
          );
    }
    final before = {
      for (final row in await oldDb.select(oldDb.localRecordings).get())
        row.id: row.toJson(),
    };
    await oldDb.close();

    final db = AppDatabase.forTesting(schema.newConnection());
    try {
      await verifier.migrateAndValidate(db, 18);

      final after = await db.select(db.localRecordings).get();
      expect(after.map((r) => r.uploadStopCause), everyElement(isNull));
      expect({
        for (final row in after)
          row.id: row.toJson()..remove('uploadStopCause'),
      }, before);
    } finally {
      await db.close();
    }
  });
}
