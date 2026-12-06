import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/shared/widgets/big_choice.dart';
import 'package:oral_collector/shared/widgets/brush_sign.dart';

import '../../support/text_scale.dart';

const _names = [
  'Narrativa',
  'Poético / Canção',
  'Instrucional / Regulatório',
  'Discurso Oral',
];

bool _wrapsOnWords(RenderParagraph paragraph) {
  final text = paragraph.text.toPlainText();
  final painter = TextPainter(
    text: paragraph.text,
    textDirection: TextDirection.ltr,
    textScaler: paragraph.textScaler,
    textAlign: paragraph.textAlign,
  )..layout(maxWidth: paragraph.constraints.maxWidth);
  addTearDown(painter.dispose);
  var offset = 0;
  while (offset < text.length) {
    final line = painter.getLineBoundary(TextPosition(offset: offset));
    if (line.end >= text.length) return true;
    if (text[line.end] != ' ' && text[line.end - 1] != ' ') return false;
    offset = line.end + 1;
  }
  return true;
}

void main() {
  setUpAll(() async {
    final loader = FontLoader('Geist');
    for (final weight in ['Medium', 'SemiBold']) {
      final bytes = File('assets/fonts/Geist-$weight.ttf').readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  });

  testWidgets('at twice the text size, long genre names wrap on words', (
    tester,
  ) async {
    await pumpAtTextScale(
      tester,
      scale: 2,
      theme: AppTheme.lightTheme,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: BigChoiceRow(
          choices: [
            for (final name in _names)
              BigChoice.genre(
                label: name,
                sign: Sign.next,
                chosen: false,
                onTap: () {},
              ),
          ],
        ),
      ),
    );

    for (final name in _names) {
      final paragraph = tester.renderObject<RenderParagraph>(find.text(name));
      expect(_wrapsOnWords(paragraph), isTrue, reason: name);
      expect(paragraph.didExceedMaxLines, isFalse, reason: name);
    }
  });
}
