import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/profile/presentation/widgets/device_group.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/input_device_notifier.dart';
import 'package:oral_collector/features/recording/presentation/widgets/input_device_picker_sheet.dart';

import '../../../../support/text_scale.dart';

class _NoDevices extends InputDeviceNotifier {
  @override
  InputDeviceState build() => const InputDeviceState();

  @override
  Future<void> refresh() async {}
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
}
