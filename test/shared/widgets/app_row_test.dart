import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/shared/widgets/app_row.dart';

const _detail =
    'Relatos de acontecimentos, guerras e momentos marcantes da história';

void main() {
  testWidgets('a choice row shows its detail whole on two lines', (t) async {
    await t.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 500,
            child: AppRow(kind: AppRowKind.choice, title: 'T', detail: _detail),
          ),
        ),
      ),
    );

    final text = t.renderObject<RenderParagraph>(
      find.descendant(of: find.text(_detail), matching: find.byType(RichText)),
    );
    expect(text.didExceedMaxLines, isFalse);
    expect(text.size.height, greaterThan(text.preferredLineHeight * 1.5));
  });

  testWidgets('a choice row of a name alone is 56 high, padding included', (
    t,
  ) async {
    await t.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [AppRow(kind: AppRowKind.choice, title: 'Informal')],
          ),
        ),
      ),
    );

    expect(t.getSize(find.byType(AppRow)).height, 56);
  });
}
