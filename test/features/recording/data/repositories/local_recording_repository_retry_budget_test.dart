/// The retry budget, and the two places the repository spends it (ENG-377).
///
/// `markAsFailed` records one attempt and retires the row when that was the
/// last one. It decides the ceiling itself, on the count it re-reads, because
/// the caller may have failed before it ever got to read the row — and a caller
/// counting from zero would leave `failed` on a row with nothing left, which is
/// queued by `getPendingUploadsOf` and refused by the drain, forever.
///
/// `normalizeExhaustedUploads` is the same invariant applied backwards, to the
/// rows older builds already wrote into that shape.
library;

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:oral_collector/core/config/upload_retry_policy.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/features/recording/data/repositories/local_recording_repository.dart';
import 'package:oral_collector/features/recording/domain/upload_stop_cause.dart';
import 'package:oral_collector/features/storyteller/data/repositories/local_storyteller_repository.dart';
import 'package:oral_collector/features/storyteller/domain/entities/storyteller.dart';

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

  Future<void> insert(
    String id,
    String uploadStatus, {
    int retryCount = 0,
    String? storytellerId,
  }) {
    return repo.insertRecording(
      LocalRecordingsCompanion(
        id: Value(id),
        projectId: const Value('proj-1'),
        genreId: const Value('genre-1'),
        localFilePath: Value('/tmp/$id.m4a'),
        uploadStatus: Value(uploadStatus),
        userId: const Value('A'),
        retryCount: Value(retryCount),
        storytellerId: Value(storytellerId),
        recordedAt: Value(DateTime.utc(2026, 5, 1)),
      ),
    );
  }

  group('markAsFailed', () {
    test('an attempt with budget left stays retryable', () async {
      await insert('rec-1', 'uploading', retryCount: kMaxUploadRetries - 2);

      await repo.markAsFailed('rec-1');

      final row = (await repo.getRecordingById('rec-1'))!;
      expect(row.uploadStatus, 'failed');
      expect(row.retryCount, kMaxUploadRetries - 1);
      expect((await repo.getPendingUploadsOf('A')).map((r) => r.id), ['rec-1']);
    });

    test('the attempt that spends the last retry is terminal', () async {
      await insert('rec-1', 'uploading', retryCount: kMaxUploadRetries - 1);

      await repo.markAsFailed('rec-1');

      final row = (await repo.getRecordingById('rec-1'))!;
      expect(row.uploadStatus, 'failed_exhausted');
      expect(row.retryCount, kMaxUploadRetries);
      expect(await repo.getPendingUploadsOf('A'), isEmpty);
    });

    test('a row already past the ceiling never falls back to failed', () async {
      await insert('rec-1', 'failed_exhausted', retryCount: kMaxUploadRetries);

      await repo.markAsFailed('rec-1');

      expect(
        (await repo.getRecordingById('rec-1'))!.uploadStatus,
        'failed_exhausted',
      );
    });

    test('a recording that is gone is not resurrected', () async {
      expect(await repo.markAsFailed('absent'), isFalse);
    });
  });

  group('normalizeExhaustedUploads', () {
    test('retires rows an older build left stuck', () async {
      // The bug was reported from devices that already hold these rows. Fixing
      // the writers stops new ones; without this sweep the person who reported
      // it still sees the inflated count and the dead button after updating.
      await insert('stuck', 'failed', retryCount: kMaxUploadRetries);
      await insert('retryable', 'failed', retryCount: 2);
      await insert('fresh', 'local');

      await repo.normalizeExhaustedUploads();

      expect(
        (await repo.getPendingUploadsOf('A')).map((r) => r.id),
        unorderedEquals(['retryable', 'fresh']),
      );
      expect(
        (await repo.getRecordingById('stuck'))!.uploadStatus,
        'failed_exhausted',
      );
    });

    test('running it twice changes nothing the second time', () async {
      await insert('stuck', 'failed', retryCount: kMaxUploadRetries);

      final first = await repo.normalizeExhaustedUploads();
      final second = await repo.normalizeExhaustedUploads();

      // It runs on every launch, so it has to be safe to run on every launch.
      expect(first, 1);
      expect(second, 0);
    });

    test('a recording still inside its retry budget is left alone', () async {
      await insert('retryable', 'failed', retryCount: kMaxUploadRetries - 1);

      await repo.normalizeExhaustedUploads();

      expect(
        (await repo.getRecordingById('retryable'))!.uploadStatus,
        'failed',
      );
    });
  });

  group('requeueUploadsWithLostStoryteller', () {
    test(
      'a part retired for a temporary storyteller the phone forgot goes back '
      'to the queue, and nothing else does',
      () async {
        await LocalStorytellerRepository(db).insertLocal(
          Storyteller(
            id: 'stl_1795070000000_c0ffee',
            projectId: 'proj-1',
            name: 'Kaleo Akana',
            sex: StorytellerSex.male,
            externalAcceptanceConfirmed: true,
            createdAt: DateTime(2026, 11, 18),
          ),
        );
        await insert(
          'lost',
          'failed_exhausted',
          retryCount: kMaxUploadRetries,
          storytellerId: 'stl_1795065034097_b202a0',
        );
        await insert(
          'still-waiting',
          'failed_exhausted',
          retryCount: kMaxUploadRetries,
          storytellerId: 'stl_1795070000000_c0ffee',
        );
        await insert(
          'server-storyteller',
          'failed_exhausted',
          retryCount: kMaxUploadRetries,
          storytellerId: '4c038139-9d2e-4f6a-b1c4-7e2f0a9d3b51',
        );
        await insert(
          'no-storyteller',
          'failed_exhausted',
          retryCount: kMaxUploadRetries,
        );

        await repo.requeueUploadsWithLostStoryteller();

        expect(
          (await repo.getPendingUploadsOf('A')).map((r) => r.id),
          ['lost'],
          reason:
              'the part sat at «Attempts used up» until the collector pressed '
              'Retry, and only then went up',
        );
        expect((await repo.getRecordingById('lost'))!.retryCount, 0);
      },
    );
  });
  group('the cause of the stop', () {
    Future<UploadStopCause?> causeOf(String id) async =>
        (await repo.getRecordingEntityById(id))!.uploadStopCause;

    Future<void> failUntilStopped(String id, List<UploadStopCause> causes) =>
        Future.forEach(causes, (c) => repo.markAsFailed(id, cause: c));

    test('the stopped recording keeps the cause of its last attempt', () async {
      await insert('rec-1', 'uploading');

      await failUntilStopped('rec-1', [
        for (var i = 1; i < kMaxUploadRetries; i++) UploadStopCause.other,
        UploadStopCause.noNetwork,
      ]);

      final row = (await repo.getRecordingById('rec-1'))!;
      expect(row.uploadStatus, 'failed_exhausted');
      expect(await causeOf('rec-1'), UploadStopCause.noNetwork);
    });

    test('a failure that names no cause is kept as other', () async {
      await insert('rec-1', 'uploading', retryCount: kMaxUploadRetries - 1);

      await repo.markAsFailed('rec-1');

      expect(await causeOf('rec-1'), UploadStopCause.other);
    });

    test('a cause changes neither the status nor the attempts spent', () async {
      for (final cause in UploadStopCause.values) {
        await insert(cause.name, 'uploading');
        for (var i = 0; i < kMaxUploadRetries - 1; i++) {
          await repo.markAsFailed(cause.name, cause: cause);
        }
      }

      final rows = [
        for (final cause in UploadStopCause.values)
          (await repo.getRecordingById(cause.name))!,
      ];
      expect(rows.map((r) => (r.uploadStatus, r.retryCount)).toSet(), {
        ('failed', kMaxUploadRetries - 1),
      });
    });

    test('a new attempt clears the cause', () async {
      await insert('rec-1', 'uploading', retryCount: kMaxUploadRetries - 1);
      await repo.markAsFailed('rec-1', cause: UploadStopCause.noNetwork);

      await repo.markAsUploading('rec-1');

      expect(await causeOf('rec-1'), isNull);
    });

    for (final (name, requeue) in <(String, Future<void> Function())>[
      ('the list', () => repo.requeueFailedUploads('proj-1', 'A')),
      ('the retry button', () => repo.resetRetryCount('rec-1')),
      ('the sign-in claim', () => repo.requeueExhaustedOf('A')),
    ]) {
      test(
        'putting it back in the queue from $name clears the cause',
        () async {
          await insert('rec-1', 'uploading', retryCount: kMaxUploadRetries - 1);
          await repo.markAsFailed(
            'rec-1',
            cause: UploadStopCause.projectRefused,
          );

          await requeue();

          expect(await causeOf('rec-1'), isNull);
        },
      );
    }

    test('a recording that was sent has no cause', () async {
      await insert('rec-1', 'failed', retryCount: 1);
      await repo.markAsFailed('rec-1', cause: UploadStopCause.noNetwork);

      await repo.markAsUploaded('rec-1', 'srv-1', null, DateTime.utc(2026, 5));

      expect(await causeOf('rec-1'), isNull);
    });
  });
}
