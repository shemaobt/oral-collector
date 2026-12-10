import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/router/app_router.dart';
import 'package:oral_collector/features/kit_catalogue/presentation/kit_catalogue_screen.dart';

import '../../support/router_app.dart';

void main() {
  testWidgets('a release build has no /kit route', (tester) async {
    await pumpApp(
      tester,
      at: '/kit',
      overrides: [isReleaseBuildProvider.overrideWithValue(true)],
    );

    expect(find.byType(KitCatalogueScreen), findsNothing);
    expect(find.text('Page Not Found'), findsOneWidget);
  });

  testWidgets('a development build opens the catalogue at /kit', (
    tester,
  ) async {
    await pumpApp(
      tester,
      at: '/kit',
      overrides: [isReleaseBuildProvider.overrideWithValue(false)],
    );

    expect(find.byType(KitCatalogueScreen), findsOneWidget);
  });
}
