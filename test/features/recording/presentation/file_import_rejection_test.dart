import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/recording/presentation/file_import_rejection.dart';
import 'package:oral_collector/l10n/app_localizations_en.dart';

void main() {
  test('a file is too large only above 2,000,000,000 bytes', () {
    expect(isImportFileTooLarge(2000000000), isFalse);
    expect(isImportFileTooLarge(2000000001), isTrue);
  });

  test('on the web a file whose sound cannot play did not open', () {
    final l10n = AppLocalizationsEn();
    expect(
      rejectionSentences(l10n, const [
        RejectedFile(name: 'c.wav', reason: RejectionReason.unsupportedCodec),
      ], onWeb: true),
      [l10n.import_didNotOpen(1, 'c.wav')],
    );
  });
}
