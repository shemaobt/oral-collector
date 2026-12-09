import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/recording/domain/entities/local_recording_entity.dart';
import 'package:oral_collector/features/recording/domain/entities/pending_metadata_field.dart';
import 'package:oral_collector/features/recording/domain/entities/review_flag.dart';
import 'package:oral_collector/features/recording/domain/recording_row_state.dart';
import 'package:oral_collector/features/recording/domain/upload_refusal.dart';

const _fullDescription = 'Uma história contada à beira do rio.';

LocalRecordingEntity _recording({
  required String status,
  bool complete = true,
  String? description,
  String? serverId,
  List<ReviewFlag> flags = const [],
  String? secondaryGenreId,
  int uploadedBytes = 0,
  String? gcsUrl,
  String metadataSyncStatus = MetadataSyncStatus.synced,
  Set<PendingMetadataField> owed = const {},
}) => LocalRecordingEntity(
  id: 'r-1',
  projectId: 'p',
  genreId: complete ? 'g' : '',
  registerId: complete ? 'formal' : null,
  description: description ?? (complete ? _fullDescription : null),
  storytellerId: complete ? 'st-1' : null,
  secondaryGenreId: secondaryGenreId,
  secondaryRegisterId: secondaryGenreId == null ? null : 'formal',
  durationSeconds: 192,
  fileSizeBytes: 192,
  format: 'm4a',
  localFilePath: '/r-1.m4a',
  uploadStatus: status,
  serverId: serverId,
  reviewFlags: flags,
  cleaningStatus: 'none',
  recordedAt: DateTime(2026, 11, 23, 14, 32),
  createdAt: DateTime(2026, 11, 23, 14, 32),
  retryCount: 0,
  uploadedBytes: uploadedBytes,
  gcsUrl: gcsUrl,
  metadataSyncStatus: metadataSyncStatus,
  pendingMetadataFields: owed,
);

RecordingRowState _stateOf(
  LocalRecordingEntity r, {
  bool recordingActive = false,
  int? sendingPercent,
  bool sendStopped = false,
}) => recordingRowState(
  r,
  recordingActive: recordingActive,
  sendingPercent: sendingPercent,
  sendStopped: sendStopped,
);

List<(RecordingNeed, RecordingNeedAction)> _needsOf(LocalRecordingEntity r) => [
  for (final need in recordingNeeds(r)) (need, need.action),
];

void main() {
  group('reasons', () {
    final cases = {
      'failed_conflict': (RecordingNeed.nameTaken, RecordingNeedAction.rename),
      'failed_description': (
        RecordingNeed.descriptionTooShort,
        RecordingNeedAction.writeDescription,
      ),
      'failed_exhausted': (
        RecordingNeed.sendStopped,
        RecordingNeedAction.retry,
      ),
      'failed_missing_file': (
        RecordingNeed.audioGone,
        RecordingNeedAction.delete,
      ),
    };
    for (final MapEntry(key: status, value: need) in cases.entries) {
      test('$status needs ${need.$2.name}', () {
        expect(_needsOf(_recording(status: status)), [need]);
      });
    }

    for (final status in refusalStatuses) {
      test('$status with no audio on the server before is a refused audio', () {
        expect(_needsOf(_recording(status: status)), [
          (RecordingNeed.audioRefused, RecordingNeedAction.retry),
        ]);
      });

      test('$status with audio already on the server is a refused edit', () {
        expect(_needsOf(_recording(status: status, gcsUrl: 'gs://b/r-1.m4a')), [
          (RecordingNeed.editedAudioRefused, RecordingNeedAction.retry),
        ]);
      });
    }

    test('a take parked for a description nobody wrote is no need yet', () {
      expect(
        recordingNeeds(
          _recording(status: 'failed_description', complete: false),
        ),
        isEmpty,
      );
    });

    test('a take parked for a description that is only blanks is no need', () {
      expect(
        recordingNeeds(
          _recording(status: 'failed_description', description: '  '),
        ),
        isEmpty,
      );
    });

    test('a description written and too short is still a need', () {
      expect(
        _needsOf(
          _recording(status: 'failed_description', description: 'Short'),
        ),
        [
          (
            RecordingNeed.descriptionTooShort,
            RecordingNeedAction.writeDescription,
          ),
        ],
      );
    });

    test('a name taken is a need with or without a description', () {
      expect(_needsOf(_recording(status: 'failed_conflict', complete: false)), [
        (RecordingNeed.nameTaken, RecordingNeedAction.rename),
      ]);
    });

    test('a secondary equal to the primary needs it removed', () {
      expect(
        _needsOf(
          _recording(
            status: 'uploaded',
            serverId: 's-1',
            secondaryGenreId: 'g',
          ),
        ),
        [
          (
            RecordingNeed.secondaryEqualsPrimary,
            RecordingNeedAction.removeSecondary,
          ),
        ],
      );
    });

    test('a details change that ran out of tries needs editing again', () {
      expect(
        _needsOf(
          _recording(
            status: 'uploaded',
            serverId: 's-1',
            metadataSyncStatus: MetadataSyncStatus.failedExhausted,
          ),
        ),
        [(RecordingNeed.detailsNotSent, RecordingNeedAction.editAgain)],
      );
    });

    test('a details change the person may not make says so, to edit again', () {
      expect(
        _needsOf(
          _recording(
            status: 'uploaded',
            serverId: 's-1',
            metadataSyncStatus: MetadataSyncStatus.failedForbidden,
          ),
        ),
        [(RecordingNeed.detailsForbidden, RecordingNeedAction.editAgain)],
      );
    });

    test('a details change whose name is taken needs a rename', () {
      expect(
        _needsOf(
          _recording(
            status: 'uploaded',
            serverId: 's-1',
            metadataSyncStatus: MetadataSyncStatus.failedConflict,
          ),
        ),
        [(RecordingNeed.nameTaken, RecordingNeedAction.rename)],
      );
    });

    test(
      'a name taken by both the send and a details change is one reason',
      () {
        expect(
          recordingNeeds(
            _recording(
              status: 'failed_conflict',
              metadataSyncStatus: MetadataSyncStatus.failedConflict,
            ),
          ),
          [RecordingNeed.nameTaken],
        );
      },
    );

    test('a details change still waiting for the server needs nothing', () {
      expect(
        recordingNeeds(
          _recording(
            status: 'uploaded',
            serverId: 's-1',
            metadataSyncStatus: MetadataSyncStatus.pending,
          ),
        ),
        isEmpty,
      );
    });

    test('a recording with two reasons gives both, in order', () {
      expect(
        recordingNeeds(
          _recording(
            status: 'failed_missing_file',
            secondaryGenreId: 'g',
            metadataSyncStatus: MetadataSyncStatus.failedExhausted,
          ),
        ),
        [
          RecordingNeed.audioGone,
          RecordingNeed.secondaryEqualsPrimary,
          RecordingNeed.detailsNotSent,
        ],
      );
    });

    for (final status in ['local', 'uploading', 'failed', 'uploaded']) {
      test('$status needs nothing', () {
        expect(recordingNeeds(_recording(status: status)), isEmpty);
      });
    }
  });

  group('«needs you» is exactly having a reason', () {
    for (final details in [
      MetadataSyncStatus.failedExhausted,
      MetadataSyncStatus.failedForbidden,
      MetadataSyncStatus.failedConflict,
    ]) {
      test('a sent recording whose details are $details needs you', () {
        final r = _recording(
          status: 'uploaded',
          serverId: 's-1',
          metadataSyncStatus: details,
        );

        expect(_stateOf(r), RecordingRowState.needsYou);
      });
    }

    test('a details change still waiting for the server does not', () {
      final r = _recording(
        status: 'uploaded',
        serverId: 's-1',
        metadataSyncStatus: MetadataSyncStatus.pending,
      );

      expect(_stateOf(r), RecordingRowState.sent);
    });

    test('every state the row can have agrees with the reasons', () {
      final rows = [
        for (final status in [
          'local',
          'uploading',
          'failed',
          'uploaded',
          ...stoppedUploadStatuses,
        ])
          for (final details in [
            MetadataSyncStatus.synced,
            MetadataSyncStatus.pending,
            MetadataSyncStatus.failedExhausted,
            MetadataSyncStatus.failedForbidden,
            MetadataSyncStatus.failedConflict,
          ])
            _recording(status: status, metadataSyncStatus: details),
      ];

      for (final r in rows) {
        expect(
          _stateOf(r) == RecordingRowState.needsYou,
          recordingNeeds(r).isNotEmpty,
          reason: '${r.uploadStatus} / ${r.metadataSyncStatus}',
        );
      }
    });
  });

  group('whose button is on: for an editor, for a person who may not', () {
    (bool, bool) expected(RecordingNeed need) => switch (need) {
      RecordingNeed.nameTaken => (true, false),
      RecordingNeed.descriptionTooShort => (true, false),
      RecordingNeed.sendStopped => (true, true),
      RecordingNeed.audioRefused => (true, true),
      RecordingNeed.editedAudioRefused => (true, true),
      RecordingNeed.audioGone => (true, false),
      RecordingNeed.secondaryEqualsPrimary => (true, false),
      RecordingNeed.detailsNotSent => (true, false),
      RecordingNeed.detailsForbidden => (false, false),
    };
    for (final need in RecordingNeed.values) {
      test(need.name, () {
        expect((
          needActionEnabled(need, canEdit: true),
          needActionEnabled(need, canEdit: false),
        ), expected(need));
      });
    }
  });

  group('a stopped send asks the person first, whatever else is missing', () {
    for (final status in [
      'failed_conflict',
      'failed_exhausted',
      'failed_missing_file',
      ...refusalStatuses,
    ]) {
      test(status, () {
        expect(
          _stateOf(
            _recording(status: status, complete: false),
            recordingActive: true,
            sendingPercent: 42,
          ),
          RecordingRowState.needsYou,
        );
      });
    }

    test('a take parked for a description nobody wrote is a ficha to fill', () {
      expect(
        _stateOf(
          _recording(status: 'failed_description', complete: false),
          recordingActive: true,
        ),
        RecordingRowState.incomplete,
      );
    });

    test('a take parked for a description too short asks the person', () {
      expect(
        _stateOf(
          _recording(status: 'failed_description', description: 'Short'),
        ),
        RecordingRowState.needsYou,
      );
    });

    test('a secondary classification equal to the primary', () {
      expect(
        _stateOf(
          _recording(status: 'local', serverId: 's-1', secondaryGenreId: 'g'),
          recordingActive: true,
        ),
        RecordingRowState.needsYou,
      );
    });
  });

  group('a send in flight', () {
    test('a stopped web send is needsYou, not sending', () {
      expect(
        _stateOf(
          _recording(status: 'web_uploading', serverId: 's-1'),
          sendStopped: true,
        ),
        RecordingRowState.needsYou,
      );
    });

    test('uploading is sending', () {
      expect(
        _stateOf(
          _recording(status: 'uploading', complete: false),
          sendingPercent: 42,
        ),
        RecordingRowState.sending,
      );
    });

    test('a percent for a row whose status has not caught up is sending', () {
      expect(
        _stateOf(_recording(status: 'local'), sendingPercent: 42),
        RecordingRowState.sending,
      );
    });

    test('a web send goes on while a recording is made: sending', () {
      expect(
        _stateOf(_recording(status: 'web_uploading'), recordingActive: true),
        RecordingRowState.sending,
      );
    });

    test('a send a recording stopped, as the sync leaves it, is paused', () {
      expect(
        _stateOf(
          _recording(status: 'local', serverId: 's-1', complete: false),
          recordingActive: true,
        ),
        RecordingRowState.paused,
      );
    });

    test('that send, once the recording ends, waits on the device', () {
      expect(
        _stateOf(_recording(status: 'local', serverId: 's-1')),
        RecordingRowState.onDevice,
      );
    });

    test('a paused send keeps the share of its bytes already sent', () {
      expect(sentPercent(_recording(status: 'local', uploadedBytes: 48)), 25);
    });

    test('uploading while a recording is being made is paused', () {
      expect(
        _stateOf(
          _recording(status: 'uploading'),
          recordingActive: true,
          sendingPercent: 42,
        ),
        RecordingRowState.paused,
      );
    });
  });

  group('not sent and not needing the person', () {
    test('something missing is record incomplete', () {
      expect(
        _stateOf(_recording(status: 'local', complete: false)),
        RecordingRowState.incomplete,
      );
    });

    test('nothing missing is on the device', () {
      expect(_stateOf(_recording(status: 'local')), RecordingRowState.onDevice);
    });

    test('a recording being made pauses only a send', () {
      expect(
        _stateOf(_recording(status: 'local'), recordingActive: true),
        RecordingRowState.onDevice,
      );
    });

    test('failed with retries left is on the device: it goes by itself', () {
      expect(
        _stateOf(_recording(status: 'failed')),
        RecordingRowState.onDevice,
      );
    });
  });

  group('sent', () {
    for (final status in ['uploaded', 'verified']) {
      test('$status is sent', () {
        expect(
          _stateOf(_recording(status: status, serverId: 's-1')),
          RecordingRowState.sent,
        );
      });

      test('$status with a server flag is record incomplete', () {
        expect(
          _stateOf(
            _recording(
              status: status,
              serverId: 's-1',
              flags: const [
                ReviewFlag(code: 'missing_storyteller', origin: 'auto'),
              ],
            ),
          ),
          RecordingRowState.incomplete,
        );
      });

      test('$status with its missing answer waiting to be sent is sent', () {
        expect(
          _stateOf(
            _recording(
              status: status,
              serverId: 's-1',
              flags: const [
                ReviewFlag(code: 'missing_storyteller', origin: 'auto'),
              ],
              metadataSyncStatus: MetadataSyncStatus.pending,
              owed: {PendingMetadataField.storyteller},
            ),
          ),
          RecordingRowState.sent,
        );
      });
    }
  });
}
