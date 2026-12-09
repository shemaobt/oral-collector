import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/theme_mode_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<ProviderContainer> opened() async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await container.read(themeModeProvider.notifier).restore();
    return container;
  }

  test('with no choice saved the app follows the device', () async {
    final container = await opened();

    expect(container.read(themeModeProvider), ThemeMode.system);
  });

  for (final mode in [ThemeMode.dark, ThemeMode.light]) {
    test(
      'a saved «${mode.name}» is the choice after the app reopens',
      () async {
        final first = await opened();
        await first.read(themeModeProvider.notifier).setThemeMode(mode);
        expect(first.read(themeModeProvider), mode);

        final reopened = await opened();

        expect(reopened.read(themeModeProvider), mode);
      },
    );
  }

  test('choosing the device again forgets the earlier choice', () async {
    final first = await opened();
    final notifier = first.read(themeModeProvider.notifier);
    await notifier.setThemeMode(ThemeMode.dark);
    await notifier.setThemeMode(ThemeMode.system);

    final reopened = await opened();

    expect(reopened.read(themeModeProvider), ThemeMode.system);
  });
}
