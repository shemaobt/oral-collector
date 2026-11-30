import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/kit_catalogue/presentation/kit_catalogue_screen.dart';
import 'package:oral_collector/l10n/app_localizations.dart';

void main() {
  testWidgets('every section lays out to the end without an exception', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 40000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: KitCatalogueScreen(),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Carregando'), findsOneWidget);
  });
}
