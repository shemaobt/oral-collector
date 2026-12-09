import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/project/presentation/widgets/project_numbers.dart';
import 'package:oral_collector/shared/widgets/brush_number.dart';
import 'package:oral_collector/shared/widgets/brush_sign.dart';

import '../../../../support/text_scale.dart';

const _project = Project(
  id: 'p1',
  name: 'P',
  languageId: 'l1',
  recordingCount: 1240,
  totalDurationSeconds: 37200,
);

Future<void> _pump(WidgetTester tester, int? withoutRecord) => pumpAtTextScale(
  tester,
  child: Scaffold(
    body: ProjectNumbers(
      project: _project,
      withoutRecord: withoutRecord,
      onIncomplete: () {},
    ),
  ),
);

Color? _ink(WidgetTester tester, String digits) => tester
    .widget<BrushNumber>(
      find.byWidgetPredicate((w) => w is BrushNumber && w.text == digits),
    )
    .color;

void main() {
  testWidgets('one recording is spoken in the singular', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, 1);

    expect(
      find.bySemanticsLabel('1 recording without a complete record. See which'),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('with nothing missing the number keeps its sign, in plain ink', (
    tester,
  ) async {
    await _pump(tester, 0);

    expect(_ink(tester, '0'), _ink(tester, '1240'));
    expect(
      find.byWidgetPredicate((w) => w is BrushSign && w.sign == Sign.next),
      findsOneWidget,
    );
  });

  testWidgets('with something missing the number is in the accent', (
    tester,
  ) async {
    await _pump(tester, 3);

    expect(_ink(tester, '3'), isNot(_ink(tester, '1240')));
  });

  testWidgets('a wide number on a phone shrinks to fit, never cut', (
    tester,
  ) async {
    await _pump(tester, 1240);

    expect(tester.takeException(), isNull);
    final row = tester.getRect(find.byType(ProjectNumbers));
    final numbers = find.byType(BrushNumber).evaluate();
    expect(numbers, isNotEmpty);
    for (final number in numbers) {
      final finder = find.byWidget(number.widget);
      final rect = tester.getRect(finder);
      expect(rect.right, lessThanOrEqualTo(row.right));
    }
    final wide = find
        .byWidgetPredicate((w) => w is BrushNumber && w.text == '1240')
        .first;
    expect(tester.getRect(wide).height, lessThan(tester.getSize(wide).height));
  });

  group('the labels', () {
    setUpAll(() async {
      final loader = FontLoader('Geist')
        ..addFont(rootBundle.load('assets/fonts/Geist-Medium.ttf'))
        ..addFont(rootBundle.load('assets/fonts/Geist-SemiBold.ttf'));
      await loader.load();
    });

    Future<void> pumpAt(WidgetTester tester, double width, double scale) =>
        pumpAtTextScale(
          tester,
          size: Size(width, 640),
          scale: scale,
          theme: AppTheme.lightTheme,
          locale: const Locale('pt'),
          child: Scaffold(
            body: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ProjectNumbers(
                project: _project,
                withoutRecord: 3,
                onIncomplete: () {},
              ),
            ),
          ),
        );

    RenderParagraph label(WidgetTester tester, String text) =>
        tester.renderObject<RenderParagraph>(find.text(text));

    for (final scale in const [1.0, 1.3, 2.0]) {
      testWidgets('at 360 dp and ${scale}x no word is split', (tester) async {
        await pumpAt(tester, 360, scale);

        for (final text in const ['gravações', 'horas gravadas', 'sem ficha']) {
          final paragraph = label(tester, text);
          expect(
            paragraph.size.width,
            greaterThanOrEqualTo(
              paragraph.getMinIntrinsicWidth(double.infinity) - 0.01,
            ),
            reason: text,
          );
        }
        expectNoOverflow(tester);
      });
    }

    testWidgets('at 390 dp and the default size nothing shrinks', (
      tester,
    ) async {
      await pumpAt(tester, 390, 1.0);

      for (final text in const ['gravações', 'horas gravadas', 'sem ficha']) {
        expect(
          tester.getRect(find.text(text)).width,
          closeTo(label(tester, text).size.width, 0.01),
          reason: text,
        );
      }
    });
  });
}
