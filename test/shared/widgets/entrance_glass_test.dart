import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:oral_collector/core/theme/app_colors.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/l10n/app_localizations_en.dart';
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

  testWidgets('the photo fades from the top of the sheet, inset included', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(top: 59);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: EntranceGlass(sheetTop: 178, children: [TextField()]),
        ),
      ),
    );

    final fade = tester
        .widgetList<DecoratedBox>(find.byType(DecoratedBox))
        .map((w) => w.decoration)
        .whereType<BoxDecoration>()
        .map((d) => d.gradient)
        .whereType<LinearGradient>()
        .single;
    expect(fade.stops!.first, (59 + 178) / EntranceGlass.photoHeight);
  });

  for (final (window, panel) in const [
    (1024.0, 540.0),
    (1280.0, 576.0),
    (1440.0, 648.0),
    (1920.0, 760.0),
  ]) {
    testWidgets(
      'on a $window wide window the photo panel is $panel wide and names the app '
      'on a ringed glass card',
      (tester) async {
        tester.view.physicalSize = Size(window, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: Locale('en'),
            home: Scaffold(
              body: Row(
                children: [
                  EntrancePhotoPanel(),
                  Expanded(child: SizedBox()),
                ],
              ),
            ),
          ),
        );

        expect(
          tester.getSize(find.byType(EntrancePhotoPanel)),
          Size(panel, 800),
        );
        expect(find.text('Oral Collector'), findsOneWidget);
        expect(
          find.text(AppLocalizationsEn().auth_heroTagline),
          findsOneWidget,
        );
        final card = find.byWidgetPredicate(
          (w) =>
              w is DecoratedBox &&
              w.decoration ==
                  BoxDecoration(
                    color: AppColors.glassCard,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.glassRing),
                  ),
        );
        expect(card, findsOneWidget);
      },
    );
  }
}
