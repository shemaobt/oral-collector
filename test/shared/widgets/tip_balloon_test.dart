import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/shared/widgets/app_disc.dart';
import 'package:oral_collector/shared/widgets/brush_sign.dart';
import 'package:oral_collector/shared/widgets/screen_tip/tip_balloon.dart';

const _message = 'Tap the wave and the audio goes on from there.';

void main() {
  var closed = 0;

  Future<void> pump(
    WidgetTester tester, {
    double textScale = 1,
    double maxHeight = 600,
  }) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
          child: Center(
            child: SizedBox(
              width: 312,
              child: TipBalloon(
                sign: Sign.play,
                tone: DiscTone.action,
                title: 'Listen from anywhere',
                message: _message,
                button: 'Got it',
                onClose: () => closed++,
                maxHeight: maxHeight,
                pointAt: 156,
                above: true,
              ),
            ),
          ),
        ),
      ),
    ),
  );

  setUp(() => closed = 0);

  testWidgets('at the largest text it keeps its height and the button stays '
      'reachable', (tester) async {
    await pump(tester, textScale: 3, maxHeight: 260);
    await tester.tap(find.text('Got it'));

    expect(tester.getSize(find.byKey(TipBalloon.cardKey)).height, 260);
    expect(tester.takeException(), isNull);
    expect(closed, 1);
  });

  testWidgets('a screen reader hears the title and sentence and reaches the '
      'button', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(tester);

    expect(
      tester.getSemantics(find.text('Listen from anywhere')),
      matchesSemantics(label: 'Listen from anywhere', isHeader: true),
    );
    expect(find.bySemanticsLabel(_message), findsOneWidget);
    expect(
      tester.getSemantics(find.text('Got it')),
      isSemantics(isButton: true, hasTapAction: true),
    );
    semantics.dispose();
  });
}
