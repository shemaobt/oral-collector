import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/recording/presentation/widgets/leave_recording_dialog.dart';

import '../../../../support/text_scale.dart';

const _narrowPhone = Size(320, 640);

Future<void> _openDialog(WidgetTester tester, {required double scale}) async {
  await pumpAtTextScale(
    tester,
    scale: scale,
    size: _narrowPhone,
    child: Builder(
      builder: (context) => TextButton(
        onPressed: () => showLeaveRecordingDialog(context),
        child: const Text('open'),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  for (final scale in const [1.0, 1.3, 2.0]) {
    testWidgets('the discard question has no overflow at ${scale}x on 320dp', (
      tester,
    ) async {
      await _openDialog(tester, scale: scale);
      expectNoOverflow(tester);
      expect(find.text('Discard Recording?'), findsOneWidget);
      for (final label in const ['Cancel', 'Discard']) {
        final rect = tester.getRect(find.text(label));
        expect(rect.left, greaterThanOrEqualTo(0.0), reason: label);
        expect(
          rect.right,
          lessThanOrEqualTo(_narrowPhone.width),
          reason: label,
        );
      }
    });
  }
}
