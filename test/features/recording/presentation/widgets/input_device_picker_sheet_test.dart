import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/input_device_notifier.dart';
import 'package:oral_collector/features/recording/presentation/widgets/input_device_picker_sheet.dart';
import 'package:oral_collector/shared/widgets/app_sheet.dart';
import 'package:record/record.dart';

import '../../../../support/text_scale.dart';

class _TwoMicrophones extends InputDeviceNotifier {
  @override
  InputDeviceState build() => const InputDeviceState(
    availableDevices: [
      InputDevice(id: 'usb', label: 'USB Microphone'),
      InputDevice(id: 'hidden', label: ''),
    ],
  );

  @override
  Future<void> refresh() async {}

  @override
  Future<void> setSelected(String? id) async {
    state = state.copyWith(
      selectedDeviceId: id,
      clearSelectedDeviceId: id == null,
    );
  }
}

Future<ProviderContainer> _openSheet(WidgetTester tester) async {
  await pumpAtTextScale(
    tester,
    overrides: [inputDeviceNotifierProvider.overrideWith(_TwoMicrophones.new)],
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
}
