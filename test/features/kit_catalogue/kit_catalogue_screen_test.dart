import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/kit_catalogue/presentation/kit_catalogue_screen.dart';
import 'package:oral_collector/features/kit_catalogue/presentation/kit_item.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/progress_beads.dart';
import 'package:oral_collector/shared/widgets/still_rows.dart';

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
    expect(find.byType(StillRows), findsOneWidget);

    for (final label in ['Enviando 42%', 'Enviada']) {
      final item = find.ancestor(
        of: find.text(label),
        matching: find.byType(KitItem),
      );
      final beads = find.descendant(
        of: item,
        matching: find.descendant(
          of: find.byType(ProgressBeads),
          matching: find.byType(CustomPaint),
        ),
      );
      expect(
        tester.getSize(item).width,
        greaterThanOrEqualTo(tester.widget<CustomPaint>(beads).size.width),
      );
    }
  });
}
