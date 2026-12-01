import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/recording/domain/entities/local_recording_entity.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recordings_list_state.dart';

LocalRecordingEntity _entity({
  required String id,
  String genreId = 'genre-1',
  String? registerId = 'reg-1',
  String? title,
  String? description,
  String uploadStatus = 'local',
}) => LocalRecordingEntity(
  id: id,
  projectId: 'proj-1',
  genreId: genreId,
  registerId: registerId,
  title: title,
  description: description,
  durationSeconds: 30,
  fileSizeBytes: 1024,
  format: 'm4a',
  localFilePath: '/tmp/$id.m4a',
  uploadStatus: uploadStatus,
  cleaningStatus: 'none',
  recordedAt: DateTime(2026, 1, 1),
  createdAt: DateTime(2026, 1, 1),
  retryCount: 0,
  uploadedBytes: 0,
);

void main() {
  group('RecordingsListState.filteredRecordings', () {
    test('search query matches title and description, case-insensitively', () {
      final byTitle = _entity(id: 'a', title: 'Hello world');
      final byDescription = _entity(
        id: 'b',
        title: 'Nothing',
        description: 'has HELLO inside',
      );
      final unrelated = _entity(id: 'c', title: 'unrelated');

      final state = RecordingsListState(
        recordings: [byTitle, byDescription, unrelated],
        searchQuery: 'hello',
      );

      expect(state.filteredRecordings.map((r) => r.id), ['a', 'b']);
    });
  });
}
