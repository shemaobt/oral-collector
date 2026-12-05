import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/shared/widgets/app_pick_field.dart';
import 'package:oral_collector/shared/widgets/brush_sign.dart';

import '../../support/text_scale.dart';

void main() {
  testWidgets('a leading sign sits before the value, and the field is heard '
      'with the words given', (tester) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    await pumpAtTextScale(
      tester,
      theme: AppTheme.lightTheme,
      child: AppPickField(
        placeholder: 'Nobody',
        value: 'Seu Antônio',
        sign: Sign.person,
        semanticLabel: 'Narrator: Seu Antônio. Change',
        onTap: () => taps++,
      ),
    );

    final person = tester.getRect(
      find.byWidgetPredicate((w) => w is BrushSign && w.sign == Sign.person),
    );
    expect(
      person.right,
      lessThan(tester.getRect(find.text('Seu Antônio')).left),
    );
    expect(
      tester.getSize(
        find.byWidgetPredicate((w) => w is BrushSign && w.sign == Sign.next),
      ),
      const Size(18, 18),
    );
    expect(
      tester.getSemantics(
        find.bySemanticsLabel('Narrator: Seu Antônio. Change'),
      ),
      isSemantics(isButton: true, hasTapAction: true),
    );

    await tester.tap(find.text('Seu Antônio'));
    expect(taps, 1);
    handle.dispose();
  });
}
