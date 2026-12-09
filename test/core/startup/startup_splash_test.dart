/// The splash must not rewrite the browser's address bar.
///
/// On web the splash is on screen while the session restores, before the router
/// exists. Anything it reports over the navigation channel lands in the address
/// bar, and the router later reads the address bar as the page to open. A splash
/// that reports `/` turns every opened link — the password-reset link from the
/// email first of all — into `/`, and the redirect then sends a logged-out user
/// to the login screen instead of the page the link names.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:oral_collector/core/startup/app_startup.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/core/theme/theme_mode_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('the splash reports nothing to the address bar', (tester) async {
    final reported = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.navigation,
      (call) async {
        reported.add(call.method);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.navigation,
        null,
      ),
    );

    await tester.pumpWidget(const ProviderScope(child: StartupSplash()));

    expect(reported, isEmpty);
  });

  for (final (system, saved, shown) in [
    (Brightness.light, ThemeMode.dark, AppTheme.darkTheme),
    (Brightness.dark, ThemeMode.light, AppTheme.lightTheme),
  ]) {
    testWidgets('system ${system.name}, «${saved.name}» chosen: the splash is '
        '${shown.brightness.name}', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await container.read(themeModeProvider.notifier).setThemeMode(saved);
      tester.platformDispatcher.platformBrightnessTestValue = system;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const StartupSplash(),
        ),
      );

      expect(
        tester.widget<Material>(find.byType(Material)).color,
        shown.scaffoldBackgroundColor,
      );
    });
  }

  testWidgets('a saved «dark» is read before the first frame', (tester) async {
    SharedPreferences.setMockInitialValues({'app_theme_mode': 'dark'});
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final first = <ThemeMode>[];

    await runAppWithSavedTheme(
      container,
      Consumer(
        builder: (context, ref, _) {
          first.add(ref.watch(themeModeProvider));
          return const SizedBox();
        },
      ),
    );

    expect(first.first, ThemeMode.dark);
  });
}
