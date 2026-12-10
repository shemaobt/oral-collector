import 'package:oral_collector/features/genre/domain/entities/genre.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_notifier.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_state.dart';
import 'package:oral_collector/features/recording/domain/entities/local_recording_entity.dart';

class TwoGenres extends GenreNotifier {
  @override
  GenreState build() => const GenreState(
    genres: [
      Genre(
        id: 'narrative',
        name: 'Narrative',
        subcategories: [
          Subcategory(id: 'origin', genreId: 'narrative', name: 'Origin'),
        ],
      ),
      Genre(
        id: 'discourse',
        name: 'Discourse',
        subcategories: [
          Subcategory(id: 'speech', genreId: 'discourse', name: 'Speech'),
        ],
      ),
      Genre(id: 'poetic', name: 'Poetic / Song'),
    ],
  );
}

LocalRecordingEntity narrativeRecording({
  (String, String, String)? second,
  String title = 'The river',
  String genreId = 'narrative',
}) => LocalRecordingEntity(
  id: 'rec-1',
  projectId: 'p1',
  genreId: genreId,
  subcategoryId: 'origin',
  registerId: 'casual',
  secondaryGenreId: second?.$1,
  secondarySubcategoryId: second?.$2,
  secondaryRegisterId: second?.$3,
  title: title,
  durationSeconds: 1,
  fileSizeBytes: 1,
  format: 'm4a',
  localFilePath: '',
  uploadStatus: 'uploaded',
  cleaningStatus: 'none',
  recordedAt: DateTime(2026),
  createdAt: DateTime(2026),
  retryCount: 0,
  uploadedBytes: 0,
);
