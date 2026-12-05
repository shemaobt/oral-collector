import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/admin/data/providers.dart';
import 'package:oral_collector/features/admin/presentation/admin_dashboard_screen.dart';
import 'package:oral_collector/features/admin/presentation/widgets/cleaning_section.dart';
import 'package:oral_collector/features/admin/presentation/widgets/overview_section.dart';
import 'package:oral_collector/features/admin/presentation/widgets/projects_section.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/l10n/app_localizations.dart';

import '../../../support/admin_data.dart';
import '../../../support/router_app.dart';
import '../../../support/text_scale.dart';

void main() {
  testWidgets('on the phone the admin screen has three tabs and no Genres, '
      'and a tab change swaps only what is under them', (tester) async {
    tester.view.physicalSize = kPhoneSize;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authNotifierProvider.overrideWith(PlatformAdmin.new),
          syncNotifierProvider.overrideWith(OnlineSync.new),
          adminRepositoryProvider.overrideWithValue(FakeAdminData()),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const AdminDashboardScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Administration'), findsOneWidget);
    expect(find.byType(Tab), findsNWidgets(3));
    expect(find.widgetWithText(Tab, 'Genres'), findsNothing);
    expect(find.byType(OverviewSection), findsOneWidget);
    final tabs = tester.getTopLeft(find.byType(TabBar));

    await tester.tap(find.widgetWithText(Tab, 'Projects'));
    await tester.pumpAndSettle();
    expect(find.byType(ProjectsSection), findsOneWidget);

    await tester.tap(find.widgetWithText(Tab, 'Cleaning'));
    await tester.pumpAndSettle();
    expect(find.byType(CleaningSection), findsOneWidget);
    expect(find.byType(OverviewSection), findsNothing);
    expect(tester.getTopLeft(find.byType(TabBar)), tabs);
  });
}
