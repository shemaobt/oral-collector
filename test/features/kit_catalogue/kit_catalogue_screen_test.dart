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

    final beadItems = find.descendant(
      of: find.byType(KitItem),
      matching: find.byType(ProgressBeads),
    );
    expect(beadItems, findsNWidgets(2));
    for (var i = 0; i < 2; i++) {
      final beads = beadItems.at(i);
      final item = find.ancestor(of: beads, matching: find.byType(KitItem));
      final painted = tester.widget<CustomPaint>(
        find.descendant(of: beads, matching: find.byType(CustomPaint)),
      );
      expect(
        tester.getSize(item).width,
        greaterThanOrEqualTo(painted.size.width),
      );
    }
  });
}
