import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/shared/widgets/app_share_bar.dart';

const _tones = [Color(0xFF111111), Color(0xFF222222), Color(0xFF333333)];

Future<List<Rect>> _pumpParts(
  WidgetTester tester, {
  required double width,
  required List<double> values,
}) async {
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: SizedBox(
          width: width,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppShareBar(
                parts: [
                  for (var i = 0; i < values.length; i++)
                    AppSharePart(values[i], _tones[i % _tones.length]),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
  final parts = find.descendant(
    of: find.byType(AppShareBar),
    matching: find.byType(DecoratedBox),
  );
  return [
    for (final e in parts.evaluate()) tester.getRect(find.byWidget(e.widget)),
  ]..sort((a, b) => a.left.compareTo(b.left));
}

void main() {
  testWidgets('four parts 12 high, 3 apart, in the ratio of their values', (
    tester,
  ) async {
    final parts = await _pumpParts(
      tester,
      width: 400,
      values: [18600, 7200, 11400, 3000],
    );

    expect(parts, hasLength(4));
    expect(parts.map((p) => p.height), everyElement(12));
    for (var i = 1; i < 4; i++) {
      expect(parts[i].left - parts[i - 1].right, closeTo(3, 1e-9));
    }
    expect(parts.last.right - parts.first.left, closeTo(400, 1e-9));
    final unit = parts.first.width / 310;
    expect(parts[1].width, closeTo(120 * unit, 1e-9));
    expect(parts[2].width, closeTo(190 * unit, 1e-9));
    expect(parts[3].width, closeTo(50 * unit, 1e-9));
  });

  testWidgets('each part has corners of 3 in the colour it was given', (
    tester,
  ) async {
    await _pumpParts(tester, width: 400, values: [2, 1, 1]);

    final boxes = tester.widgetList<DecoratedBox>(
      find.descendant(
        of: find.byType(AppShareBar),
        matching: find.byType(DecoratedBox),
      ),
    );
    expect(
      [for (final b in boxes) b.decoration],
      [
        for (final tone in _tones)
          BoxDecoration(color: tone, borderRadius: BorderRadius.circular(3)),
      ],
    );
  });

  testWidgets('a part at zero is not drawn, and no other is narrower than 6', (
    tester,
  ) async {
    final parts = await _pumpParts(tester, width: 244, values: [3600, 0, 1, 0]);

    expect(parts, hasLength(2));
    expect(parts.last.width, closeTo(6, 1e-9));
    expect(parts.last.right - parts.first.left, closeTo(244, 1e-9));
  });

  testWidgets('with nothing in any part each one keeps an equal share', (
    tester,
  ) async {
    final parts = await _pumpParts(tester, width: 244, values: [0, 0]);

    expect(parts, hasLength(2));
    expect(parts.map((p) => p.width), everyElement(closeTo(120.5, 1e-9)));
  });
}
