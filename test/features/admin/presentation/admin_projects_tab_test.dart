import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/admin/data/providers.dart';
import 'package:oral_collector/features/admin/presentation/admin_dashboard_screen.dart';
import 'package:oral_collector/features/admin/presentation/notifiers/admin_notifier.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/still_rows.dart';

import '../../../support/admin_data.dart';
import '../../../support/router_app.dart';
import '../../../support/text_scale.dart';

class _OneProject extends FakeAdminData {
  _OneProject({super.failing});

  @override
  Future<List<Project>> fetchAllProjects() async {
    await hold?.future;
    return const [Project(id: 'p1', name: 'Atos', languageId: 'l1')];
  }
}

void main() {
  testWidgets('the projects wait as still rows the first time, and the rows '
      'held stay while the screen asks again', (tester) async {
    tester.view.physicalSize = kPhoneSize;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final data = _OneProject(failing: {#stats})..hold = Completer<void>();
    final container = ProviderContainer(
      overrides: [
        authNotifierProvider.overrideWith(PlatformAdmin.new),
        syncNotifierProvider.overrideWith(OnlineSync.new),
        adminRepositoryProvider.overrideWithValue(data),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const AdminDashboardScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.widgetWithText(Tab, 'Projects'));
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(StillRows), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    data.hold!.complete();
    await tester.pumpAndSettle();
    data.hold = Completer<void>();
    unawaited(container.read(adminNotifierProvider.notifier).fetchAll());
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Atos'), findsOneWidget);
    expect(find.byType(StillRows), findsNothing);

    data.hold!.complete();
    await tester.pumpAndSettle();
  });
}
