import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/shared/widgets/brush_sign.dart';
import 'package:oral_collector/shared/widgets/screen_tip/screen_tip_layer.dart';
import 'package:oral_collector/shared/widgets/screen_tip/tip_balloon.dart';

const _phone = Size(360, 740);
const _disc = Rect.fromLTWH(140, 640, 80, 80);
const _selector = Rect.fromLTWH(16, 80, 328, 48);

void main() {
  var closed = 0;

  Future<void> pump(
    WidgetTester tester, {
    Rect target = _disc,
    double textScale = 1,
  }) async {
    tester.view.physicalSize = _phone;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            size: _phone,
            textScaler: TextScaler.linear(textScale),
          ),
          child: ScreenTipLayer(
            target: target,
            animation: kAlwaysCompleteAnimation,
            round: true,
            sign: Sign.mic,
            title: 'Record here',
            message: 'Tap the microphone. Recording starts after 3, 2, 1.',
            button: 'Got it',
            onClose: () => closed++,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }

  setUp(() => closed = 0);

  for (final target in [_disc, _selector]) {
    testWidgets('at the largest text the balloon leaves $target uncovered', (
      tester,
    ) async {
      await pump(tester, target: target, textScale: 3);

      final balloon = tester.getRect(find.byKey(TipBalloon.cardKey));
      expect(balloon.overlaps(target), isFalse);
      expect(balloon.intersect(Offset.zero & _phone), balloon);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a tap on the balloon does not close it', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Record here'));

    expect(closed, 0);
  });
}
