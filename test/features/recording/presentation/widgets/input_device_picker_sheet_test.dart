import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/input_device_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_state.dart';
import 'package:oral_collector/features/recording/presentation/widgets/input_device_picker_sheet.dart';
import 'package:oral_collector/shared/widgets/app_sheet.dart';
import 'package:record/record.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../support/text_scale.dart';

class _Inputs extends InputDeviceNotifier {
  _Inputs(this._initial, this._asked);

  final InputDeviceState _initial;
  final VoidCallback _asked;

  @override
  InputDeviceState build() => _initial;

  @override
  Future<void> refresh() async {}

  @override
  Future<void> requestPermissionThenRefresh() async => _asked();

  @override
  Future<void> setSelected(String? id) async {
    state = state.copyWith(
      selectedDeviceId: id,
      clearSelectedDeviceId: id == null,
    );
  }
}

const _usb = InputDevice(id: 'usb', label: 'USB Microphone');

Future<ProviderContainer> _openSheet(
  WidgetTester tester, {
  InputDeviceState inputs = const InputDeviceState(
    availableDevices: [
      _usb,
      InputDevice(id: 'hidden', label: ''),
    ],
  ),
  VoidCallback? onPermissionAsked,
}) async {
  SharedPreferences.setMockInitialValues({});
  final notifier = _Inputs(inputs, onPermissionAsked ?? () {});
  await pumpAtTextScale(
    tester,
    overrides: [inputDeviceNotifierProvider.overrideWith(() => notifier)],
    child: Builder(
      builder: (context) => TextButton(
        onPressed: () => showAppSheet<void>(
          context: context,
          builder: (_) => const InputDevicePickerSheet(),
        ),
        child: const Text('open'),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(
    tester.element(find.byType(InputDevicePickerSheet)),
  );
}

void main() {
  testWidgets('lists the device default first, then each named microphone', (
    tester,
  ) async {
    await _openSheet(tester);

    expect(find.text('Microphone'), findsOneWidget);
    final labels = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data)
        .toList();
    expect(labels, containsAllInOrder(['Device default', 'USB Microphone']));
    expect(find.text(''), findsNothing);
  });

  testWidgets('a row chooses that microphone and closes the sheet', (
    tester,
  ) async {
    final container = await _openSheet(tester);

    await tester.tap(find.text('USB Microphone'));
    await tester.pumpAndSettle();

    expect(container.read(inputDeviceNotifierProvider).selectedDeviceId, 'usb');
    expect(find.byType(InputDevicePickerSheet), findsNothing);
  });

  testWidgets('the selector chooses the sensitivity and keeps the sheet', (
    tester,
  ) async {
    final container = await _openSheet(tester);

    expect(
      container.read(noiseSensitivityProvider).value,
      NoiseSensitivity.medium,
    );
    await tester.tap(find.text('High'));
    await tester.pumpAndSettle();

    expect(
      container.read(noiseSensitivityProvider).value,
      NoiseSensitivity.high,
    );
    expect(find.byType(InputDevicePickerSheet), findsOneWidget);
  });

  testWidgets('before the permission it asks for it', (tester) async {
    var asked = 0;
    await _openSheet(
      tester,
      inputs: const InputDeviceState(permissionNotYetGranted: true),
      onPermissionAsked: () => asked++,
    );

    expect(find.text('Needs you'), findsOneWidget);
    expect(find.text('Allow the microphone to see the list.'), findsOneWidget);
    await tester.tap(find.text('Allow'));

    expect(asked, 1);
  });

  testWidgets('a refused microphone says so, with no button', (tester) async {
    await _openSheet(
      tester,
      inputs: const InputDeviceState(permissionDenied: true),
    );

    expect(
      find.text('The microphone is blocked in the device settings.'),
      findsOneWidget,
    );
    expect(find.byType(FilledButton), findsNothing);
  });

  testWidgets('with no named microphone the device default stays', (
    tester,
  ) async {
    await _openSheet(tester, inputs: const InputDeviceState());

    expect(
      find.text('No microphone found. The device default stays.'),
      findsOneWidget,
    );
  });
}
