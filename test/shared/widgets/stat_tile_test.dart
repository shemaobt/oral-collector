import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:oral_collector/shared/widgets/brush_number.dart';
import 'package:oral_collector/shared/widgets/brush_sign.dart';
import 'package:oral_collector/shared/widgets/stat_tile.dart';

import '../../support/text_scale.dart';

void main() {
  testWidgets('a tile says what it is told to say, apart from what it shows', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpAtTextScale(
      tester,
      child: const Scaffold(
        body: StatTile(
          value: '9',
          label: 'sem ficha',
          semanticLabel: '9 gravações sem ficha completa',
        ),
      ),
    );

    expect(
      find.bySemanticsLabel('9 gravações sem ficha completa'),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('a tile that opens ends in the next sign', (tester) async {
    Future<void> pump({required bool opens}) => pumpAtTextScale(
      tester,
      child: Scaffold(
        body: StatTile(value: '9', label: 'sem ficha', opens: opens),
      ),
    );
    bool endsInNext() => find
        .byWidgetPredicate((w) => w is BrushSign && w.sign == Sign.next)
        .evaluate()
        .isNotEmpty;

    await pump(opens: false);
    expect(endsInNext(), isFalse);
    await pump(opens: true);
    expect(endsInNext(), isTrue);
  });

  testWidgets('a tile with a tap is one button the whole tile wide', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;
    await pumpAtTextScale(
      tester,
      child: Scaffold(
        body: StatTile(
          value: '9',
          label: 'sem ficha',
          opens: true,
          semanticLabel: '9 gravações sem ficha completa. Ver quais',
          onTap: () => taps++,
        ),
      ),
    );

    expect(
      tester.getSemantics(
        find.bySemanticsLabel('9 gravações sem ficha completa. Ver quais'),
      ),
      isSemantics(isButton: true, hasTapAction: true),
    );
    final corner =
        tester.getTopLeft(find.byType(StatTile)) + const Offset(2, 2);
    await tester.tapAt(corner);
    expect(taps, 1);
    semantics.dispose();
  });

  testWidgets('a tile without a tap is not a button', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpAtTextScale(
      tester,
      child: const Scaffold(
        body: StatTile(value: '9', label: 'sem ficha'),
      ),
    );

    expect(
      tester.getSemantics(find.bySemanticsLabel('9 sem ficha')),
      isNot(isSemantics(isButton: true)),
    );
    semantics.dispose();
  });

  testWidgets('a number wider than its tile shrinks to fit, never cut', (
    tester,
  ) async {
    await pumpAtTextScale(
      tester,
      child: const Scaffold(
        body: SizedBox(
          width: 120,
          child: StatTile(value: '1240 h 20 min', label: 'horas gravadas'),
        ),
      ),
    );

    final tile = tester.getRect(find.byType(StatTile));
    final numbers = find.byType(BrushNumber).evaluate();
    expect(numbers, isNotEmpty);
    for (final number in numbers) {
      final finder = find.byWidget(number.widget);
      final rect = tester.getRect(finder);
      expect(rect.height, lessThan(tester.getSize(finder).height));
      expect(rect.left, greaterThanOrEqualTo(tile.left));
      expect(rect.right, lessThanOrEqualTo(tile.right));
    }
    expect(tester.takeException(), isNull);
  });

  for (final scale in const [1.0, 1.3, 2.0]) {
    testWidgets('at 360 dp and ${scale}x no label is split inside a word', (
      tester,
    ) async {
      await pumpAtTextScale(
        tester,
        size: const Size(360, 640),
        scale: scale,
        child: const Scaffold(
          body: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: [
                  Expanded(
                    flex: 100,
                    child: StatTile(value: '18', label: 'gravações'),
                  ),
                  Expanded(
                    flex: 145,
                    child: StatTile(
                      value: '2 h 5 min',
                      label: 'horas gravadas',
                    ),
                  ),
                  Expanded(
                    flex: 100,
                    child: StatTile(
                      value: '3',
                      label: 'sem ficha',
                      opens: true,
                      onTap: _noop,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      for (final label in const ['gravações', 'horas gravadas', 'sem ficha']) {
        for (final word in label.split(' ')) {
          final painter = TextPainter(
            text: TextSpan(text: word, style: _styleOf(tester, label)),
            textDirection: TextDirection.ltr,
          )..layout();
          expect(
            painter.width,
            lessThanOrEqualTo(_widthOf(tester, label) + 0.5),
            reason: '«$word» does not fit its line',
          );
        }
      }
    });
  }
}

void _noop() {}

TextStyle _styleOf(WidgetTester tester, String label) {
  final paragraph = tester.renderObject<RenderParagraph>(find.text(label));
  return paragraph.text.style!.copyWith(
    fontSize:
        (paragraph.text.style!.fontSize ?? 13) * paragraph.textScaler.scale(1),
  );
}

double _widthOf(WidgetTester tester, String label) =>
    tester.renderObject<RenderParagraph>(find.text(label)).size.width;
