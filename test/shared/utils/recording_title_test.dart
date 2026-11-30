import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:oral_collector/shared/utils/recording_title.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
  });

  group('defaultRecordingTitle', () {
    final started = DateTime(2026, 11, 23, 14, 32, 7);

    test('is the day, short month and time, without seconds', () {
      expect(
        defaultRecordingTitle(locale: 'pt', now: started),
        '23 nov, 14:32',
      );
    });

    test('writes the month in the person\'s language', () {
      expect(
        defaultRecordingTitle(locale: 'en', now: started),
        '23 Nov, 14:32',
      );
    });

    test('writes each supported language in its own order', () {
      final titles = {
        for (final locale in [
          'es',
          'fr',
          'sw',
          'id',
          'zh',
          'ko',
          'ar',
          'hi',
          'tpi',
        ])
          locale: defaultRecordingTitle(locale: locale, now: started),
      };
      expect(titles, {
        'es': '23 nov, 14:32',
        'fr': '23 nov, 14:32',
        'sw': '23 Nov, 14:32',
        'id': '23 Nov, 14:32',
        'zh': '11月23日 14:32',
        'ko': '11월 23일 14:32',
        'ar': '23 نوفمبر، 14:32',
        'hi': '23 नव॰, 14:32',
        'tpi': '23 Nov, 14:32',
      });
    });

    test('adds the seconds when the project already holds that title', () {
      expect(
        defaultRecordingTitle(
          locale: 'pt',
          now: started,
          existing: ['23 nov, 14:32'],
        ),
        '23 nov, 14:32:07',
      );
    });

    test('keeps the minute title when only other titles exist', () {
      expect(
        defaultRecordingTitle(
          locale: 'pt',
          now: started,
          existing: ['23 nov, 14:31', null],
        ),
        '23 nov, 14:32',
      );
    });
  });

  group('resolveRecordingTitle', () {
    test('returns trimmed input when non-empty', () {
      final result = resolveRecordingTitle('  My Recording  ', locale: 'en');
      expect(result, 'My Recording');
    });

    final started = DateTime(2026, 11, 23, 14, 32, 7);

    for (final input in ['', '   ', null]) {
      test('names an empty input "$input" after the start time', () {
        expect(
          resolveRecordingTitle(input, locale: 'pt', now: started),
          '23 nov, 14:32',
        );
      });
    }

    test('adds the seconds to an empty input when the title is taken', () {
      expect(
        resolveRecordingTitle(
          '',
          locale: 'pt',
          now: started,
          existing: ['23 nov, 14:32'],
        ),
        '23 nov, 14:32:07',
      );
    });
  });

  group('isTitleTaken', () {
    test('is true for an exact match', () {
      expect(isTitleTaken(['Alpha', 'Beta'], 'Beta'), isTrue);
    });

    test('is false when nothing matches', () {
      expect(isTitleTaken(['Alpha', 'Beta'], 'Gamma'), isFalse);
    });

    // The deliberate part: raw equality, because the backend deduplicates on
    // the exact stored string. Trimming or case-folding here would disagree
    // with the 409 the server would answer with.
    test('is false when only whitespace or casing differs', () {
      expect(isTitleTaken(['Alpha'], ' Alpha'), isFalse);
      expect(isTitleTaken(['Alpha'], 'alpha'), isFalse);
      expect(isTitleTaken([' Alpha '], 'Alpha'), isFalse);
    });
  });
}
