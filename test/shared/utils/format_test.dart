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
      ('pt', '10 de mar., 16:20'),
      ('en', 'Mar 10, 4:20\u202fPM'),
      ('es', '10 mar, 16:20'),
    ]) {
      test('$locale reads $expected', () {
        expect(formatDayAndTime(afternoon, locale), expected);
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
}
