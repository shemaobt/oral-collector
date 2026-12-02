import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/shared/widgets/app_row.dart';

const _explanation =
    'Relatos de acontecimentos, guerras e momentos marcantes da história';

RenderParagraph _detail(WidgetTester tester) =>
    tester.renderObject<RenderParagraph>(
      find.descendant(
        of: find.text(_explanation),
        matching: find.byType(RichText),
      ),
    );

void main() {
  testWidgets('a choice row shows its detail whole on two lines', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 500,
            child: AppRow(
              kind: AppRowKind.choice,
              title: 'Narrativa histórica',
              detail: _explanation,
            ),
          ),
        ),
      ),
    );

    final detail = _detail(tester);
    expect(detail.didExceedMaxLines, isFalse);
    expect(
      detail
          .getBoxesForSelection(
            const TextSelection(
              baseOffset: 0,
              extentOffset: _explanation.length,
            ),
          )
          .map((box) => box.top)
          .toSet(),
      hasLength(2),
    );
  });
}
