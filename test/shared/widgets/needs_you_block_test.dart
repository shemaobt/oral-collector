import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/app_colors.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/shared/widgets/app_button.dart';
import 'package:oral_collector/shared/widgets/hand_cut_rect.dart';
import 'package:oral_collector/shared/widgets/needs_you_block.dart';

import '../../support/text_scale.dart';

const _longLabel =
    'Um rótulo bem longo que precisa quebrar em duas linhas ou mais no botão';

Widget _block() => NeedsYouBlock(
  title: 'Precisa de você',
  text: 'Algo precisa da sua atenção.',
  action: FilledButton(onPressed: () {}, child: const Text(_longLabel)),
);

void main() {
  testWidgets('sizes to its content inside a bounded-height parent', (
    tester,
  ) async {
    await pumpAtTextScale(
      tester,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [Expanded(child: _block())],
      ),
    );
    final blockHeight = tester.getSize(find.byType(NeedsYouBlock)).height;
    expect(blockHeight, lessThan(kPhoneSize.height / 2));
  });

  testWidgets('button grows with a two-line label at 2.0x on 320dp', (
    tester,
  ) async {
    await pumpAtTextScale(
      tester,
      scale: 2.0,
      size: const Size(320, 640),
      child: SingleChildScrollView(child: _block()),
    );
    await tester.pump();
    expectNoOverflow(tester);
    final label = tester.getSize(find.text(_longLabel));
    final button = tester.getSize(find.byType(FilledButton));
    expect(button.height, greaterThanOrEqualTo(label.height));
    expect(button.height, greaterThan(44));
  });

  HandCutRectPainter painterOf(WidgetTester tester) {
    final paint = find.descendant(
      of: find.byType(AppButton),
      matching: find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is HandCutRectPainter,
      ),
    );
    return tester.widget<CustomPaint>(paint).painter! as HandCutRectPainter;
  }

  Future<void> pumpBlock(
    WidgetTester tester,
    ThemeData theme, {
    bool enabled = true,
  }) async {
    await pumpAtTextScale(
      tester,
      theme: theme,
      child: NeedsYouBlock(
        title: 'Precisa de você',
        text: 'O envio parou em 42%.',
        action: AppButton(
          label: 'Tentar de novo',
          onPressed: enabled ? () {} : null,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('its button is note ink with a warm shadow in dark mode', (
    tester,
  ) async {
    await pumpBlock(tester, AppTheme.darkTheme);
    final dark = painterOf(tester);
    await pumpBlock(tester, AppTheme.lightTheme);
    final light = painterOf(tester);

    expect(
      [dark.fill, dark.shadow, light.fill],
      [
        AppColors.dark.noteInk,
        const Color(0xFFC99F82),
        AppColors.light.primary,
      ],
    );
  });

  double contrast(Color a, Color b) {
    final (x, y) = (a.computeLuminance() + 0.05, b.computeLuminance() + 0.05);
    return max(x, y) / min(x, y);
  }

  Color inkOf(WidgetTester tester, String text) =>
      tester.renderObject<RenderParagraph>(find.text(text)).text.style!.color!;

  testWidgets('its switched-off button reads on the peach block in dark '
      'mode', (tester) async {
    await pumpBlock(tester, AppTheme.darkTheme, enabled: false);
    final ground = Color.alphaBlend(
      painterOf(tester).fill,
      AppColors.dark.soft,
    );

    expect(
      contrast(inkOf(tester, 'Tentar de novo'), ground),
      greaterThanOrEqualTo(4.0),
    );
  });

  testWidgets('what it holds reads on the peach block in dark mode, and '
      'light keeps its own ink', (tester) async {
    Future<List<Color>> inksIn(ThemeData theme) async {
      await pumpAtTextScale(
        tester,
        theme: theme,
        child: NeedsYouBlock(
          title: 'Precisa de você',
          text: 'Dois aparelhos precisam de nome.',
          action: Builder(
            builder: (context) {
              final colors = AppColors.of(context);
              return Column(
                children: [
                  Text(
                    'Microfone USB',
                    style: TextStyle(color: colors.foreground),
                  ),
                  Text('Sem nome', style: TextStyle(color: colors.secondary)),
                ],
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      return [inkOf(tester, 'Microfone USB'), inkOf(tester, 'Sem nome')];
    }

    final dark = await inksIn(AppTheme.darkTheme);
    expect(
      [for (final ink in dark) contrast(ink, AppColors.dark.soft) >= 4.0],
      [true, true],
    );
    expect(await inksIn(AppTheme.lightTheme), [
      AppColors.light.foreground,
      AppColors.light.secondary,
    ]);
  });
}
