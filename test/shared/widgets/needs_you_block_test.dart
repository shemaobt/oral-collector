import 'package:flutter/material.dart';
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

  testWidgets('its button is dark on the peach block in dark mode', (
    tester,
  ) async {
    Future<Color> fillIn(ThemeData theme) async {
      await pumpAtTextScale(
        tester,
        theme: theme,
        child: NeedsYouBlock(
          title: 'Precisa de você',
          text: 'O envio parou em 42%.',
          action: AppButton(label: 'Tentar de novo', onPressed: () {}),
        ),
      );
      await tester.pumpAndSettle();
      final paint = find.descendant(
        of: find.byType(AppButton),
        matching: find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is HandCutRectPainter,
        ),
      );
      final painter = tester.widget<CustomPaint>(paint).painter;
      return (painter! as HandCutRectPainter).fill;
    }

    expect(
      [await fillIn(AppTheme.darkTheme), await fillIn(AppTheme.lightTheme)],
      [AppColors.dark.background, AppColors.light.primary],
    );
  });
}
