import 'dart:async' hide TimeoutException;

import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/errors/app_exception.dart';
import 'package:oral_collector/features/recording/domain/entities/pending_metadata_field.dart';
import 'package:oral_collector/features/recording/domain/entities/recording_filter.dart';
import 'package:oral_collector/features/recording/domain/entities/server_recording.dart';
import 'package:oral_collector/features/recording/domain/own_server_recording.dart';
import 'package:oral_collector/features/recording/domain/repositories/recording_api_repository.dart';

class _SilentApi implements RecordingApiRepository {
  @override
  Future<List<ServerRecording>> listRecordings(
    String projectId, {
    int offset = 0,
    int limit = 50,
    String? title,
    String? uploadStatus,
    bool anyReviewFlag = false,
    RecordingFilter filter = noRecordingFilter,
    String search = '',
  }) => Future.error(const TimeoutException());

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not expected in test');
}

void main() {
  testWidgets('a lookup that never answers counts as not mine', (tester) async {
    var answered = false;
    ServerRecording? found;
    unawaited(
      findOwnServerRecording(
        _SilentApi(),
        OwnRecordingClaim(
          projectId: 'proj-1',
          title: 'Title',
          userId: 'user-1',
          recordedAt: DateTime.utc(2026, 4, 15),
          fileSizeBytes: 10,
        ),
      ).then((r) {
        answered = true;
        found = r;
      }),
    );

    await tester.pump(const Duration(seconds: 31));

    expect(answered, isTrue);
    expect(found, isNull);
  });

  test('another instant is only forgiven in the two cut-short states', () {
    final claim = OwnRecordingClaim(
      projectId: 'proj-1',
      title: 'Title',
      userId: 'user-1',
      recordedAt: DateTime.utc(2026, 4, 15),
      fileSizeBytes: 10,
    );
    ServerRecording heldIn(String uploadStatus) => ServerRecording(
      id: 'srv-1',
      projectId: 'proj-1',
      genreId: 'unclassified',
      userId: 'user-1',
      title: 'Title',
      durationSeconds: 1,
      fileSizeBytes: 10,
      format: 'm4a',
      uploadStatus: uploadStatus,
      cleaningStatus: 'none',
      recordedAt: DateTime.utc(2026, 4, 16),
    );

    expect(
      {
        for (final state in ['local', 'LOCAL', 'uploading', 'upload_failed'])
          state: isOwnServerRecording(heldIn(state), claim),
      },
      {
        'local': false,
        'LOCAL': false,
        'uploading': true,
        'upload_failed': true,
      },
    );
  });

  test(
    'a finished copy is adopted only from this person, size and instant',
    () {
      final at = DateTime.utc(2026, 4, 15);
      final claim = OwnRecordingClaim(
        projectId: 'proj-1',
        title: 'Title',
        userId: 'user-1',
        recordedAt: at,
        fileSizeBytes: 10,
      );
      bool adopts({
        String userId = 'user-1',
        int size = 10,
        String status = 'uploaded',
      }) => isOwnFinishedRecording(
        ServerRecording(
          id: 'srv-1',
          projectId: 'proj-1',
          genreId: 'unclassified',
          userId: userId,
          title: 'Title',
          durationSeconds: 1,
          fileSizeBytes: size,
          format: 'm4a',
          uploadStatus: status,
          cleaningStatus: 'none',
          recordedAt: at,
        ),
        claim,
      );

      expect(adopts(), isTrue);
      expect(adopts(status: 'verified'), isTrue);
      expect(adopts(userId: 'user-2'), isFalse);
      expect(adopts(size: 11), isFalse);
      expect(adopts(status: 'local'), isFalse);
      expect(adopts(status: 'uploading'), isFalse);
    },
  );

  test('only a cut-short recording owes the details of this attempt', () {
    ServerRecording heldIn(String uploadStatus) => ServerRecording(
      id: 'srv-1',
      projectId: 'proj-1',
      genreId: 'g-old',
      durationSeconds: 1,
      fileSizeBytes: 10,
      format: 'm4a',
      uploadStatus: uploadStatus,
      cleaningStatus: 'none',
      recordedAt: DateTime.utc(2026, 4, 16),
    );
    const sent = {'genre_id': 'g-new'};

    expect(detailsToChange(sent, heldIn('local')), isEmpty);
    expect(
      detailsToChange(sent, heldIn('uploading')),
      contains(PendingMetadataField.genre),
    );
  });

  test('a recording sent again owes every detail and the audio that differ '
      'from the one the server made', () {
    final held = ServerRecording(
      id: 'srv-1',
      projectId: 'proj-1',
      genreId: 'g-1',
      title: 'Ruth at the well',
      durationSeconds: 5.4,
      fileSizeBytes: 1024,
      format: 'm4a',
      uploadStatus: 'local',
      cleaningStatus: 'none',
      recordedAt: DateTime.utc(2026, 11, 18),
    );
    const same = {
      'genre_id': 'g-1',
      'title': 'Ruth at the well',
      'duration_seconds': 5.4,
      'file_size_bytes': 1024,
    };

    expect(detailsToResend(same, held), isEmpty);
    expect(detailsToResend({...same, 'title': 'Ruth gleans'}, held), {
      PendingMetadataField.title,
    });
    expect(detailsToResend({...same, 'file_size_bytes': 512}, held), {
      PendingMetadataField.audio,
    });
    expect(detailsToResend({...same, 'duration_seconds': 2.7}, held), {
      PendingMetadataField.audio,
    });
  });
}
