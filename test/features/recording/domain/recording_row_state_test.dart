import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/recording/domain/entities/local_recording_entity.dart';
import 'package:oral_collector/features/recording/domain/entities/review_flag.dart';
import 'package:oral_collector/features/recording/domain/recording_row_state.dart';
import 'package:oral_collector/features/recording/domain/upload_refusal.dart';

const _fullDescription = 'Uma história contada à beira do rio.';

LocalRecordingEntity _recording({
  required String status,
  bool complete = true,
  String? serverId,
  List<ReviewFlag> flags = const [],
  String? secondaryGenreId,
  int uploadedBytes = 0,
}) => LocalRecordingEntity(
  id: 'r-1',
  projectId: 'p',
  genreId: complete ? 'g' : '',
  registerId: complete ? 'formal' : null,
  description: complete ? _fullDescription : null,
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
);

RecordingRowState _stateOf(
  LocalRecordingEntity r, {
  bool recordingActive = false,
  int? sendingPercent,
}) => recordingRowState(
  r,
  recordingActive: recordingActive,
  sendingPercent: sendingPercent,
);

void main() {
  group('a stopped send asks the person first, whatever else is missing', () {
    for (final status in [
      'failed_conflict',
      'failed_description',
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
    }
  });
}
