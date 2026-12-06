import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/recording/presentation/widgets/web_part_row.dart';

import '../../../../support/text_scale.dart';

void main() {
  Future<void> pumpRow(WidgetTester tester, {required bool out}) =>
      pumpAtTextScale(
        tester,
        locale: const Locale('pt'),
        size: const Size(360, 200),
        child: Material(
          child: WebPartRow(
            number: 3,
            times: '2:05 – 3:12',
            classification: 'Igual à gravação',
            out: out,
            playing: false,
            onListen: () {},
            onTakeOut: () {},
            onBringBack: () {},
          ),
        ),
      );

  testWidgets('a kept part is heard as «Ouvir a parte 3» and «Tirar a parte '
      '3», with its classification', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpRow(tester, out: false);

    expect(
      find.textContaining('Parte 3 · 2:05 – 3:12', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('Igual à gravação'), findsOneWidget);
    expect(find.bySemanticsLabel('Ouvir a parte 3'), findsOneWidget);
    expect(find.bySemanticsLabel('Tirar a parte 3'), findsOneWidget);
    expect(find.text('Voltar'), findsNothing);
    handle.dispose();
  });

  testWidgets('a part taken out reads «Tirada» with «Voltar», and cannot be '
      'heard or taken out', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpRow(tester, out: true);

    expect(find.text('Tirada'), findsOneWidget);
    expect(find.text('Voltar'), findsOneWidget);
    expect(find.text('Igual à gravação'), findsNothing);
    expect(find.bySemanticsLabel('Ouvir a parte 3'), findsNothing);
    expect(find.bySemanticsLabel('Tirar a parte 3'), findsNothing);
    expect(tester.takeException(), isNull);
    handle.dispose();
  });
}
