import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/app_colors.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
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

  testWidgets('a muted row writes its name in the muted colour', (t) async {
    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(body: AppRow(title: 'Untitled', muted: true)),
      ),
    );

    expect(
      t.widget<Text>(find.text('Untitled')).style?.color,
      AppColors.of(t.element(find.byType(AppRow))).secondary,
    );
  });

  testWidgets('a status row wraps its words and sets what is below', (t) async {
    const title = 'Three files waiting for internet';
    const below = Key('below');
    await t.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 300,
              child: AppRow(
                kind: AppRowKind.status,
                title: title,
                lead: SizedBox(height: 18),
                detail: 'Last upload',
                below: SizedBox(key: below, width: 140, height: 10),
              ),
            ),
          ),
        ),
      ),
    );

    final words = t.getRect(find.text(title));
    final detail = t.getRect(find.text('Last upload'));
    final under = t.getRect(find.byKey(below));
    final paragraph = t.renderObject<RenderParagraph>(
      find.descendant(of: find.text(title), matching: find.byType(RichText)),
    );
    expect(paragraph.didExceedMaxLines, isFalse);
    expect(detail.top - words.bottom, 2);
    expect(under.left, words.left);
    expect(words.left, 42);
    expect(t.getRect(find.byType(AppRow)).bottom - under.bottom, 10);
  });

  testWidgets('a status row of one line is 58 high', (t) async {
    await t.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: AppRow(kind: AppRowKind.status, title: 'T'),
          ),
        ),
      ),
    );

    expect(t.getSize(find.byType(AppRow)).height, 58);
  });
}
