import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/l10n/locale_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<Locale?> _openedWith(Map<String, Object> saved) async {
  SharedPreferences.setMockInitialValues(saved);
  final container = ProviderContainer();
  addTearDown(container.dispose);
  container.read(localeProvider);
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
  return container.read(localeProvider);
}

void main() {
  test(
    'a saved choice is the app language, whatever the device speaks',
    () async {
      expect(await _openedWith({'app_locale': 'es'}), const Locale('es'));
    },
  );

  test(
    'with no saved choice the app leaves the language to the device',
    () async {
      expect(await _openedWith({}), isNull);
    },
  );
}
