import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/recording/presentation/file_import_rejection.dart';

void main() {
  test('a file is too large only above 2,000,000,000 bytes', () {
    expect(isImportFileTooLarge(2000000000), isFalse);
    expect(isImportFileTooLarge(2000000001), isTrue);
  });
}
