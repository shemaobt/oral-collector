import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/recording/presentation/file_import_entry.dart';
import 'package:oral_collector/features/recording/presentation/file_import_validation.dart';

FileImportEntry _entry({
  String? genreId = 'genre-1',
  String? subcategoryId = 'sub-1',
  String? registerId = 'reg-1',
  String description = 'A grandmother telling the flood story at dusk.',
}) => FileImportEntry(
  id: 'e1',
  path: '/tmp/e1.m4a',
  fileName: 'e1.m4a',
  sizeBytes: 1024,
  format: 'm4a',
  durationSeconds: 12,
  genreId: genreId,
  subcategoryId: subcategoryId,
  registerId: registerId,
)..descriptionController.text = description;

void main() {
  group('isImportEntryValid', () {
    test('rejects an entry whose description is too short', () {
      final entry = _entry(description: 'Short one');

      expect(isImportEntryValid(entry), isFalse);
    });

    test('rejects an entry with no description at all', () {
      final entry = _entry(description: '   ');

      expect(isImportEntryValid(entry), isFalse);
    });

    test('accepts an entry once the description is long enough', () {
      final entry = _entry(description: 'Short one');
      entry.descriptionController.text =
          'Grandmother Ama retelling the flood story at dusk.';

      expect(isImportEntryValid(entry), isTrue);
    });

    test('needs only a description of 20 letters', () {
      final describedOnly = _entry(
        genreId: null,
        subcategoryId: null,
        registerId: null,
        description: 'abcdefghijklmnopqrst',
      );
      final allButDescription = _entry(description: '');

      expect(isImportEntryValid(describedOnly), isTrue);
      expect(isImportEntryValid(allButDescription), isFalse);
    });
  });
}
