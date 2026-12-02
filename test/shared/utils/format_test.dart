/// The untitled-recording fallback has to read as a clock, in the reader's own
/// convention. A hard-coded 24-hour clock is wrong in every locale that does
/// not use one, and the string is the only thing identifying the recording.
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/utils/format.dart';

void main() {
  setUpAll(initializeDateFormatting);

  // Local, not UTC: formatUntitledRecordingTime renders what it is handed.
  final afternoon = DateTime(2026, 3, 10, 16, 20, 8);

  group('formatFileSize, the decimal mark of the language', () {
    const gb = 1024 * 1024 * 1024;
    test('Portuguese writes a comma', () {
      expect(formatFileSize((1.2 * gb).round(), locale: 'pt'), '1,2 GB');
    });
    test('English writes a dot', () {
      expect(formatFileSize((1.2 * gb).round()), '1.2 GB');
    });
    test('a language without number data falls back to a dot', () {
      expect(formatFileSize((1.2 * gb).round(), locale: 'tpi'), '1.2 GB');
    });
    test('under 1 KB keeps bytes', () {
      expect(formatFileSize(512, locale: 'pt'), '512 B');
    });
  });

  group('formatUntitledRecordingTime', () {
    test('en gets the 12-hour clock its locale asks for', () {
      final formatted = formatUntitledRecordingTime(afternoon, 'en');

      expect(formatted, contains('4:20:08'));
      expect(formatted, contains('PM'));
      expect(formatted, isNot(contains('16:20')));
    });

    test('pt keeps the 24-hour clock it asks for', () {
      final formatted = formatUntitledRecordingTime(afternoon, 'pt');

      expect(formatted, contains('16:20:08'));
    });

    test('seconds survive, so recordings from one session stay distinct', () {
      final oneSecondLater = DateTime(2026, 3, 10, 16, 20, 9);

      expect(
        formatUntitledRecordingTime(afternoon, 'en'),
        isNot(formatUntitledRecordingTime(oneSecondLater, 'en')),
      );
    });
  });

  group('formatDayAndTime, the name of an untitled recording', () {
    for (final (locale, expected) in [
      ('pt', '10 mar, 16:20'),
      ('en', '10 Mar, 4:20\u202fPM'),
      ('es', '10 mar, 16:20'),
      ('tpi', '10 Mar, 4:20\u202fPM'),
    ]) {
      test('$locale reads $expected', () {
        expect(formatDayAndTime(afternoon, locale), expected);
      });
    }
  });

  group('formatDayAndMonth, the day of a recording without its comma', () {
    for (final (locale, expected) in [
      ('pt', '10 mar'),
      ('en', '10 Mar'),
      ('ar', '10 مارس'),
      ('zh', '3月10日'),
      ('tpi', '10 Mar'),
    ]) {
      test('$locale reads $expected', () {
        expect(formatDayAndMonth(afternoon, locale), expected);
      });
    }
  });

  group('formatWhen, the when of a recording, by the civil day', () {
    final afternoon = DateTime(2026, 11, 28, 14);
    final early = DateTime(2026, 11, 29, 3);
    final pastMidnight = DateTime(2026, 11, 29, 0, 1);
    final cases = [
      ('just made', afternoon, afternoon, 'agora', 'now'),
      (
        '30 s',
        afternoon.subtract(const Duration(seconds: 30)),
        afternoon,
        'agora',
        'now',
      ),
      (
        '5 min',
        DateTime(2026, 11, 28, 13, 55),
        afternoon,
        'há 5 min',
        '5 min ago',
      ),
      ('2 h', DateTime(2026, 11, 28, 12), afternoon, 'há 2 h', '2 h ago'),
      ('5 h 59', DateTime(2026, 11, 28, 8, 1), afternoon, 'há 5 h', '5 h ago'),
      ('6 h, same day', DateTime(2026, 11, 28, 8), afternoon, 'hoje', 'today'),
      (
        'yesterday',
        DateTime(2026, 11, 27, 20),
        afternoon,
        'ontem',
        'yesterday',
      ),
      (
        '5 h across midnight',
        DateTime(2026, 11, 28, 22),
        early,
        'ontem',
        'yesterday',
      ),
      (
        '23:59 to 00:01',
        DateTime(2026, 11, 28, 23, 59),
        pastMidnight,
        'ontem',
        'yesterday',
      ),
      ('older', DateTime(2026, 11, 26, 9), afternoon, '26 de nov.', 'Nov 26'),
    ];

    for (final (name, date, now, pt, en) in cases) {
      test('$name reads «$pt» and «$en»', () {
        String when(String locale) => formatWhen(
          date,
          now: now,
          locale: locale,
          l10n: lookupAppLocalizations(Locale(locale)),
        );

        expect((when('pt'), when('en')), (pt, en));
      });
    }

    test('every language says the minutes and the hours', () {
      for (final locale in AppLocalizations.supportedLocales) {
        final l10n = lookupAppLocalizations(locale);
        String when(DateTime date) => formatWhen(
          date,
          now: afternoon,
          locale: locale.languageCode,
          l10n: l10n,
        );

        expect(when(DateTime(2026, 11, 28, 13, 55)), contains('5'));
        expect(when(DateTime(2026, 11, 28, 12)), contains('2'));
        expect(
          {
            when(afternoon),
            when(DateTime(2026, 11, 28, 8)),
            when(DateTime(2026, 11, 27, 20)),
          },
          hasLength(3),
          reason: '$locale',
        );
      }
    });
  });

  group('formatLength, minutes not padded', () {
    for (final (seconds, shown) in [
      (59.0, '0:59'),
      (192.0, '3:12'),
      (3725.0, '1:02:05'),
    ]) {
      test('$seconds s reads $shown', () {
        expect(formatLength(seconds), shown);
      });
    }
  });

  group('hours and minutes, minutes floored', () {
    final pt = lookupAppLocalizations(const Locale('pt'));

    for (final (seconds, shown, spoken) in [
      (0.0, '0 min', '0 minutos'),
      (59.0, '0 min', '0 minutos'),
      (60.0, '1 min', '1 minuto'),
      (3000.0, '50 min', '50 minutos'),
      (3599.0, '59 min', '59 minutos'),
      (3600.0, '1 h', '1 hora'),
      (7200.0, '2 h', '2 horas'),
      (3660.0, '1 h 1 min', '1 hora e 1 minuto'),
      (11400.0, '3 h 10 min', '3 horas e 10 minutos'),
      (18659.0, '5 h 10 min', '5 horas e 10 minutos'),
      (40200.0, '11 h 10 min', '11 horas e 10 minutos'),
      (360000.0, '100 h', '100 horas'),
      (363000.0, '100 h 50 min', '100 horas e 50 minutos'),
    ]) {
      test('$seconds s reads «$shown» and is heard «$spoken»', () {
        expect(formatHoursMinutes(seconds), shown);
        expect(spokenHoursMinutes(pt, seconds), spoken);
      });
    }

    for (final locale in AppLocalizations.supportedLocales) {
      test('$locale hears nothing recorded as 0, not as one minute', () {
        final l10n = lookupAppLocalizations(locale);

        expect(spokenHoursMinutes(l10n, 0), contains('0'));
        expect(
          spokenHoursMinutes(l10n, 0),
          isNot(spokenHoursMinutes(l10n, 60)),
        );
      });
    }
  });

  test('the page date reads day, short month and year, as on the board', () {
    final date = DateTime(2026, 11, 23);

    expect(formatDayMonthYear(date, 'pt'), '23 nov 2026');
  });
}
