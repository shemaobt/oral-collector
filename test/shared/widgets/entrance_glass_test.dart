import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:oral_collector/shared/widgets/entrance_glass.dart';

void main() {
  testWidgets('a landscape box shorter than the sheet offset lays out', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(844, 390);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(top: 24);
    tester.view.viewInsets = const FakeViewPadding(bottom: 200);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: EntranceGlass(sheetTop: 178, children: [TextField()]),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
