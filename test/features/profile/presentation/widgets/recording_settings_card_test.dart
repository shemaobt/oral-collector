import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/app_colors.dart';
import 'package:oral_collector/features/profile/presentation/widgets/recording_settings_card.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/input_device_notifier.dart';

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
          builder: (context) => RecordingSettingsCard(
            theme: Theme.of(context),
            colors: AppColors.of(context),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Default microphone'));
    await tester.pumpAndSettle();

    expect(find.text('Microphone'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(nested),
        matching: find.text('Microphone'),
      ),
      findsNothing,
    );
  });
}
