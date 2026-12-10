import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/recording/presentation/widgets/recording_edit_buttons.dart';

import '../../../../support/text_scale.dart';

void main() {
  testWidgets('both buttons are drawn 44 high and are tapped at 48', (
    tester,
  ) async {
    await pumpAtTextScale(
      tester,
      theme: AppTheme.lightTheme,
      child: Column(
        children: [
          RecordingEditButtons(onEditAudio: () {}, onEditDetails: () {}),
        ],
      ),
    );

    final buttons = find.byType(FilledButton);
    expect(buttons, findsNWidgets(2));
    for (var i = 0; i < 2; i++) {
      final button = buttons.at(i);
      final drawn = find.descendant(
        of: button,
        matching: find.byType(Material),
      );
      expect(tester.getSize(drawn).height, 44);
      expect(tester.getSize(button).height, 48);
    }
  });
}
