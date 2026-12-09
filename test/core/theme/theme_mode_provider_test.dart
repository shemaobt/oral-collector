import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/theme_mode_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/failing_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<ProviderContainer> opened() async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await container.read(themeModeProvider.notifier).restore();
    return container;
  }

  test('with no choice saved the app follows the device', () async {
    expect((await opened()).read(themeModeProvider), ThemeMode.system);
  });

  test('the choice is kept; the device again forgets it', () async {
    for (final mode in [ThemeMode.dark, ThemeMode.light, ThemeMode.system]) {
      await (await opened())
          .read(themeModeProvider.notifier)
          .setThemeMode(mode);

      expect((await opened()).read(themeModeProvider), mode);
    }
  });

  test(
    'unreadable preferences leave the device\'s theme and let the app open',
    () async {
      FailingPreferences.install(unreadable: true);
      SharedPreferences.resetStatic();
      addTearDown(SharedPreferences.resetStatic);

      expect((await opened()).read(themeModeProvider), ThemeMode.system);
    },
  );

  test('unwritable preferences keep the choice for the session', () async {
    final container = await opened();
    FailingPreferences.install(unreadable: true);
    SharedPreferences.resetStatic();
    addTearDown(SharedPreferences.resetStatic);

    await container
        .read(themeModeProvider.notifier)
        .setThemeMode(ThemeMode.dark);

    expect(container.read(themeModeProvider), ThemeMode.dark);
  });
}
