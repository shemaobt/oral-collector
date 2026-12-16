import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/theme_mode_provider.dart';
import 'package:oral_collector/features/profile/presentation/widgets/device_group.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/input_device_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_state.dart';
import 'package:oral_collector/features/recording/presentation/widgets/input_device_picker_sheet.dart';
import 'package:oral_collector/features/screen_tips/presentation/seen_tips_notifier.dart';
import 'package:oral_collector/shared/widgets/app_window.dart';
import 'package:oral_collector/shared/widgets/theme_mode_picker_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../support/text_scale.dart';

class _NoDevices extends InputDeviceNotifier {
  @override
  InputDeviceState build() => const InputDeviceState();

  @override
  Future<void> refresh() async {}
}

class _NotAllowedYet extends _NoDevices {
  @override
  InputDeviceState build() =>
      const InputDeviceState(permissionNotYetGranted: true);
}

void main() {
  testWidgets('the microphone sheet opens above the bar, on the root '
      'navigator', (tester) async {
    final nested = GlobalKey<NavigatorState>();
    await pumpAtTextScale(
      tester,
      overrides: [inputDeviceNotifierProvider.overrideWith(_NoDevices.new)],
      child: Navigator(
        key: nested,
        onGenerateRoute: (_) => MaterialPageRoute<void>(
          builder: (context) => const Material(child: DeviceGroup()),
        ),
      ),
    );

    expect(find.text('Device default'), findsOneWidget);
    await tester.tap(find.text('Microphone'));
    await tester.pumpAndSettle();

    final inSheet = find.descendant(
      of: find.byType(InputDevicePickerSheet),
      matching: find.text('Microphone'),
    );
    expect(inSheet, findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(nested),
        matching: find.byType(InputDevicePickerSheet),
      ),
      findsNothing,
    );
  });

  for (final row in ['Language', 'Appearance', 'Microphone']) {
    testWidgets('on a wide window «$row» opens a window 480 wide', (
      tester,
    ) async {
      await pumpAtTextScale(
        tester,
        size: const Size(1280, 800),
        overrides: [inputDeviceNotifierProvider.overrideWith(_NoDevices.new)],
        child: const DeviceGroup(),
      );

      await tester.tap(find.text(row));
      await tester.pumpAndSettle();

      final window = find.byType(AppWindow);
      final card = find.descendant(
        of: window,
        matching: find.byType(DecoratedBox),
      );
      expect(tester.getSize(card.first).width, 480);
      final heading = find.descendant(of: window, matching: find.text(row));
      expect(tester.widget<Text>(heading).style?.fontSize, 30);
    });
  }

  testWidgets('«Show the tips again» forgets which tips were seen', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'screen_tips_seen': ['home', 'recordings', 'recording'],
    });
    await pumpAtTextScale(
      tester,
      overrides: [inputDeviceNotifierProvider.overrideWith(_NoDevices.new)],
      child: const DeviceGroup(),
    );
    final app = ProviderScope.containerOf(
      tester.element(find.byType(DeviceGroup)),
    );
    await app.read(seenTipsProvider.notifier).restore();

    await tester.tap(find.text('Show the tips again'));
    await tester.pumpAndSettle();
    await app.read(seenTipsProvider.notifier).restore();

    expect(app.read(seenTipsProvider), isEmpty);
  });

  testWidgets('on the web there is no «Show the tips again»', (tester) async {
    await pumpAtTextScale(
      tester,
      overrides: [
        inputDeviceNotifierProvider.overrideWith(_NoDevices.new),
        isWebPlatformProvider.overrideWithValue(true),
      ],
      child: const DeviceGroup(),
    );

    expect(find.text('Show the tips again'), findsNothing);
  });

  testWidgets('on a short wide window «Microphone» scrolls to its end', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await pumpAtTextScale(
      tester,
      size: const Size(1280, 380),
      overrides: [inputDeviceNotifierProvider.overrideWith(_NotAllowedYet.new)],
      child: const DeviceGroup(),
    );

    await tester.tap(find.text('Microphone'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('High'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('High'));
    await tester.pumpAndSettle();

    final sheet = tester.element(find.byType(InputDevicePickerSheet));
    expect(
      ProviderScope.containerOf(sheet).read(noiseSensitivityProvider).value,
      NoiseSensitivity.high,
    );
  });

  testWidgets('in a browser the input nobody chose is the browser\'s', (
    tester,
  ) async {
    await pumpAtTextScale(
      tester,
      overrides: [
        inputDeviceNotifierProvider.overrideWith(_NoDevices.new),
        isWebPlatformProvider.overrideWithValue(true),
      ],
      child: const DeviceGroup(),
    );
    expect(find.text('Browser default'), findsOneWidget);

    await tester.tap(find.text('Microphone'));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(InputDevicePickerSheet),
        matching: find.text('Browser default'),
      ),
      findsOneWidget,
    );
  });

  for (final size in [kPhoneSize, const Size(1280, 800)]) {
    testWidgets('«Appearance» follows «Language»; each choice is marked and '
        'shown on the row at ${size.width.toInt()}', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await pumpAtTextScale(
        tester,
        size: size,
        overrides: [inputDeviceNotifierProvider.overrideWith(_NoDevices.new)],
        child: const Material(child: DeviceGroup()),
      );
      double top(String t) => tester.getTopLeft(find.text(t)).dy;
      expect(top('Language'), lessThan(top('Appearance')));
      expect(top('Appearance'), lessThan(top('Microphone')));
      final mode = ProviderScope.containerOf(
        tester.element(find.byType(DeviceGroup)),
      ).read;

      for (final (choice, label) in [
        (ThemeMode.dark, 'Dark'),
        (ThemeMode.light, 'Light'),
        (ThemeMode.system, 'Same as device'),
      ]) {
        await tester.tap(find.text('Appearance'));
        await tester.pumpAndSettle();
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(mode(themeModeProvider), choice);
        expect(find.text(label), findsOneWidget);

        await tester.tap(find.text('Appearance'));
        await tester.pumpAndSettle();
        expect(
          isSemantics(isSelected: true).matches(
            tester.getSemantics(
              find.descendant(
                of: find.byType(ThemeModePickerSheet),
                matching: find.bySemanticsLabel(label),
              ),
            ),
            {},
          ),
          isTrue,
          reason: label,
        );
        await tester.tap(find.text(label).last);
        await tester.pumpAndSettle();
      }
    });
  }
}
