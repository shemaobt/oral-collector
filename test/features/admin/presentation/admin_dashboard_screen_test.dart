import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/router/app_router.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/admin/data/providers.dart';
import 'package:oral_collector/features/admin/domain/entities/admin_stats.dart';
import 'package:oral_collector/features/admin/presentation/admin_dashboard_screen.dart';
import 'package:oral_collector/features/admin/presentation/widgets/admin_tabs.dart';
import 'package:oral_collector/features/admin/presentation/widgets/cleaning_section.dart';
import 'package:oral_collector/features/admin/presentation/widgets/overview_section.dart';
import 'package:oral_collector/features/admin/presentation/widgets/projects_section.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/recording/domain/entities/recording.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/sync/data/providers.dart';
import 'package:oral_collector/features/sync/domain/repositories/connectivity_service.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/app_table.dart';
import 'package:oral_collector/shared/widgets/app_tile.dart';
import 'package:oral_collector/shared/widgets/clay_bar.dart';
import 'package:oral_collector/shared/widgets/still_rows.dart';
import 'package:oral_collector/shared/widgets/updating_line.dart';

import '../../../support/admin_data.dart';
import '../../../support/router_app.dart';
import '../../../support/text_scale.dart';
import '../../../support/wide_page.dart';

const _offline = 'No internet. The numbers return when it is back.';

class _OfflineSync extends OnlineSync {
  @override
  SyncState build() => const SyncState(connectivityKnown: true);

  void reconnect() => state = state.copyWith(isOnline: true);
  void disconnect() => state = state.copyWith(isOnline: false);
}

class _Network implements ConnectivityService {
  bool online = true;

  @override
  Future<bool> get isOnline async => online;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not expected in test');
}

class _OneProject extends FakeAdminData {
  _OneProject({super.failing});

  @override
  Future<List<Project>> fetchAllProjects() async {
    await super.fetchAllProjects();
    return const [Project(id: 'p1', name: 'Atos', languageId: 'l1')];
  }
}

class _Queued extends FakeAdminData {
  @override
  Future<List<Recording>> fetchCleaningQueue() async {
    await super.fetchCleaningQueue();
    return [
      for (final (id, title) in [('a', 'Creation'), ('b', 'Flood')])
        Recording(
          id: id,
          projectId: 'p1',
          genreId: 'g1',
          subcategoryId: 's1',
          userId: 'u1',
          title: title,
          durationSeconds: 192,
          fileSizeBytes: 4404019,
          format: 'm4a',
          uploadStatus: 'verified',
          cleaningStatus: 'needs_cleaning',
          recordedAt: DateTime(2026),
        ),
    ];
  }
}

Future<void> _open(
  WidgetTester tester,
  FakeAdminData data, {
  Size size = kPhoneSize,
  bool web = false,
  SyncNotifier Function() sync = OnlineSync.new,
  _Network? network,
  bool menu = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        isWebPlatformProvider.overrideWithValue(web),
        authNotifierProvider.overrideWith(PlatformAdmin.new),
        syncNotifierProvider.overrideWith(sync),
        adminRepositoryProvider.overrideWithValue(data),
        connectivityServiceProvider.overrideWithValue(network ?? _Network()),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: menu
            ? const BesideMenu(child: AdminDashboardScreen())
            : const AdminDashboardScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pull(WidgetTester tester) async {
  await tester.fling(find.byType(OverviewSection), const Offset(0, 400), 1000);
  await tester.pumpAndSettle();
}

Future<void> _pullWhileHeld(WidgetTester tester) async {
  await tester.fling(find.byType(ProjectsSection), const Offset(0, 400), 1000);
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

double _shownOf(WidgetTester tester, Type section) => tester
    .widgetList<FadeTransition>(
      find.ancestor(
        of: find.byType(section, skipOffstage: false),
        matching: find.byType(FadeTransition),
      ),
    )
    .fold(1, (shown, layer) => shown * layer.opacity.value);

void main() {
  testWidgets('each part that did not load is said in its own sentence', (
    tester,
  ) async {
    await _open(tester, FakeAdminData(failing: {#stats, #projects, #cleaning}));

    final said = <String>[];
    while (find.textContaining('Pull to try again').evaluate().isNotEmpty) {
      final notice = find.textContaining('Pull to try again');
      said.add(tester.widget<Text>(notice).data!);
      expect(find.text('Retry'), findsNothing);
      await tester.pump(const Duration(seconds: 15));
      await tester.pumpAndSettle();
    }

    expect(
      said,
      unorderedEquals([
        "Couldn't load the numbers. Pull to try again.",
        "Couldn't load the projects. Pull to try again.",
        "Couldn't load the cleaning queue. Pull to try again.",
      ]),
    );

    await _pull(tester);
    expect(find.textContaining('Pull to try again'), findsOneWidget);
  });

  testWidgets('the overview shows still shapes until the numbers come, then '
      'all five in two columns', (tester) async {
    final data = FakeAdminData(
      stats: const AdminStats(
        totalProjects: 4,
        totalLanguages: 3,
        totalRecordings: 226,
        totalDurationSeconds: 17 * 3600 + 45 * 60,
        activeUsers: 18,
      ),
    )..hold = Completer<void>();
    await _open(tester, data);

    expect(find.bySemanticsLabel('Loading'), findsOneWidget);
    expect(find.byType(ClayBar), findsNWidgets(8));
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(
      tester.getTopLeft(find.byType(ClayBar).first).dx -
          tester.getTopLeft(find.byType(AppTile).first).dx,
      14,
    );

    data.hold!.complete();
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Loading'), findsNothing);
    Rect block(String heard) => tester.getRect(find.bySemanticsLabel(heard));
    final projects = block('4 projects');
    final languages = block('3 languages');
    final recordings = block('226 recordings');
    final users = block('18 active people');
    final hours = block('17 hours and 45 minutes recorded in total');
    expect(tester.getTopLeft(find.text('projects')).dx - projects.left, 14);
    expect(languages.top, projects.top);
    expect(languages.left, projects.right + 12);
    expect(recordings.top, projects.bottom + 12);
    expect(users.top, recordings.top);
    expect(hours.top, recordings.bottom + 12);
    expect(hours.left, projects.left);
    expect(hours.right, languages.right);
  });

  testWidgets('numbers that failed on the first load read a dash, never a '
      'zero, until they are asked again', (tester) async {
    final data = FakeAdminData(failing: {#stats});
    await _open(tester, data);

    expect(find.text('—'), findsNWidgets(5));
    expect(find.text('projects'), findsOneWidget);
    expect(find.bySemanticsLabel('Loading'), findsNothing);
    expect(find.bySemanticsLabel('0 projects'), findsNothing);

    data.hold = Completer<void>();
    await tester.fling(
      find.byType(OverviewSection),
      const Offset(0, 400),
      1000,
    );
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.bySemanticsLabel('Loading'), findsOneWidget);
    expect(find.text('—'), findsNothing);

    data.hold!.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('requests that fail because the internet just dropped say '
      'nothing, even before the app has heard of it', (tester) async {
    final failing = <Symbol>{};
    final data = FakeAdminData(failing: failing);
    final network = _Network();
    await _open(tester, data, network: network);

    data.hold = Completer<void>();
    await tester.fling(
      find.byType(OverviewSection),
      const Offset(0, 400),
      1000,
    );
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    network.online = false;
    failing.addAll({#stats, #projects, #cleaning});
    data.hold!.complete();
    await tester.pumpAndSettle();

    expect(find.textContaining('Pull to try again'), findsNothing);
  });

  testWidgets('totals the server does not send read zero', (tester) async {
    await _open(tester, FakeAdminData());

    expect(find.bySemanticsLabel('0 recordings'), findsOneWidget);
    expect(
      find.bySemanticsLabel('0 minutes recorded in total'),
      findsOneWidget,
    );
  });

  testWidgets('a pull keeps the numbers and shows the thin line, not a '
      'circle', (tester) async {
    final data = FakeAdminData();
    await _open(tester, data);
    UpdatingLine line() => tester.widget(find.byType(UpdatingLine));
    expect(line().checking, isFalse);

    data.hold = Completer<void>();
    await tester.fling(
      find.byType(OverviewSection),
      const Offset(0, 400),
      1000,
    );
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(data.asked.where((part) => part == #stats), hasLength(2));
    expect(line().checking, isTrue);
    expect(find.byType(RefreshProgressIndicator), findsNothing);
    expect(find.text('projects'), findsOneWidget);

    data.hold!.complete();
    await tester.pumpAndSettle();
    expect(line().checking, isFalse);
  });

  testWidgets('the projects wait as still rows the first time, and the rows '
      'held stay while a pull asks again', (tester) async {
    final data = _OneProject(failing: {#stats})..hold = Completer<void>();
    await _open(tester, data);
    await tester.tap(find.widgetWithText(Tab, 'Projects'));
    await tester.pumpAndSettle();

    expect(find.byType(StillRows), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    data.hold!.complete();
    await tester.pumpAndSettle();
    data.hold = Completer<void>();
    await _pullWhileHeld(tester);

    expect(data.asked.where((part) => part == #projects), hasLength(2));
    expect(find.text('Atos'), findsOneWidget);
    expect(find.byType(StillRows), findsNothing);

    data.hold!.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('projects that failed on the first load wait as still rows '
      'when pulled again, though the numbers came', (tester) async {
    final data = FakeAdminData(failing: {#projects});
    await _open(tester, data);
    await tester.tap(find.widgetWithText(Tab, 'Projects'));
    await tester.pumpAndSettle();
    expect(find.byType(StillRows), findsNothing);

    data.hold = Completer<void>();
    await _pullWhileHeld(tester);

    expect(find.byType(StillRows), findsOneWidget);

    data.hold!.complete();
    await tester.pumpAndSettle();
    expect(find.byType(StillRows), findsNothing);
  });

  testWidgets('with no internet a band says so and nothing is asked, until '
      'the internet is back', (tester) async {
    final failing = <Symbol>{};
    final data = FakeAdminData(failing: failing);
    final sync = _OfflineSync();
    await _open(tester, data, sync: () => sync);

    expect(find.text(_offline), findsOneWidget);
    expect(find.bySemanticsLabel('0 projects'), findsNothing);
    expect(find.text('—'), findsNWidgets(5));
    expect(find.bySemanticsLabel('Loading'), findsNothing);
    await _pull(tester);
    expect(data.asked, isEmpty);

    await tester.tap(find.widgetWithText(Tab, 'Projects'));
    await tester.pumpAndSettle();
    expect(find.text(_offline), findsOneWidget);
    expect(find.text('No projects yet.'), findsNothing);
    await tester.tap(find.widgetWithText(Tab, 'Overview'));
    await tester.pumpAndSettle();

    sync.reconnect();
    await tester.pumpAndSettle();
    expect(find.text(_offline), findsNothing);
    expect(data.asked, contains(#stats));

    data.asked.clear();
    data.hold = Completer<void>();
    await tester.fling(
      find.byType(OverviewSection),
      const Offset(0, 400),
      1000,
    );
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(data.asked, contains(#stats));

    sync.disconnect();
    failing.addAll({#stats, #projects, #cleaning});
    data.hold!.complete();
    await tester.pumpAndSettle();
    expect(find.text(_offline), findsOneWidget);
    expect(find.textContaining('Pull to try again'), findsNothing);

    await tester.tap(find.widgetWithText(Tab, 'Projects'));
    await tester.pumpAndSettle();
    expect(find.text(_offline), findsOneWidget);
    expect(find.textContaining('Pull to try again'), findsNothing);
  });

  testWidgets('someone who is not a platform admin asks the admin routes '
      'nothing, even when the internet comes back', (tester) async {
    final data = FakeAdminData(failing: {#stats, #projects, #cleaning});
    final sync = _OfflineSync();
    final router = GoRouter(
      initialLocation: '/admin',
      routes: [
        GoRoute(
          path: '/admin',
          builder: (_, _) => const AdminDashboardScreen(),
        ),
        GoRoute(path: '/profile', builder: (_, _) => const Scaffold()),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authNotifierProvider.overrideWith(FakeAuthNotifier.new),
          syncNotifierProvider.overrideWith(() => sync),
          adminRepositoryProvider.overrideWithValue(data),
          connectivityServiceProvider.overrideWithValue(_Network()),
        ],
        child: MaterialApp.router(
          theme: AppTheme.lightTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    sync.reconnect();
    await tester.pumpAndSettle();

    expect(data.asked, isEmpty);
    expect(find.textContaining('Pull to try again'), findsNothing);
    await tester.pumpAndSettle(const Duration(seconds: 20));
  });

  testWidgets('on the phone the admin screen has three tabs and no Genres, '
      'and a tab change swaps only what is under them', (tester) async {
    await _open(tester, FakeAdminData());

    expect(find.text('Administration'), findsOneWidget);
    expect(find.byType(Tab), findsNWidgets(3));
    expect(find.widgetWithText(Tab, 'Genres'), findsNothing);
    expect(find.textContaining('Pull to try again'), findsNothing);
    expect(find.text(_offline), findsNothing);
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

  for (final (layout, size) in [
    ('wide', const Size(1200, 800)),
    ('narrow', kPhoneSize),
  ]) {
    testWidgets('on the $layout web the admin screen has no Genres, and '
        'Cleaning still opens', (tester) async {
      await _open(tester, FakeAdminData(), size: size, web: true);

      expect(find.text('Genres'), findsNothing);

      await tester.ensureVisible(find.text('Cleaning'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cleaning'));
      await tester.pumpAndSettle();
      expect(find.byType(CleaningSection), findsOneWidget);
    });
  }

  testWidgets('projects that did not load are not said to be none, on the '
      'wide web and on the phone', (tester) async {
    for (final (size, web, sentence) in [
      (const Size(1280, 800), true, "Couldn't load the projects."),
      (kPhoneSize, false, "Couldn't load the projects. Pull to try again."),
    ]) {
      final data = FakeAdminData(failing: {#projects});
      await _open(tester, data, size: size, web: web);
      if (!web) {
        await tester.tap(find.widgetWithText(Tab, 'Projects'));
        await tester.pumpAndSettle();
      }

      expect(find.byType(ProjectsSection), findsOneWidget);
      expect(find.text('No projects yet.'), findsNothing);
      await tester.pump(const Duration(seconds: 15));
      await tester.pumpAndSettle();
      expect(find.text(sentence), findsOneWidget);
      if (web) {
        data.asked.clear();
        await tester.tap(find.text('Retry'));
        await tester.pumpAndSettle();
        expect(data.asked, contains(#projects));
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle(const Duration(seconds: 20));
    }
  });

  testWidgets('on the web, even narrow, each failed part is said without the '
      'pull, and its Retry asks every part again', (tester) async {
    final failing = {#stats, #projects, #cleaning};
    final data = FakeAdminData(failing: failing);
    await _open(tester, data, web: true);

    final said = <String>[];
    while (find.textContaining("Couldn't load").evaluate().isNotEmpty) {
      final notice = find.textContaining("Couldn't load");
      said.add(tester.widget<Text>(notice).data!);
      expect(find.text('Retry'), findsOneWidget);
      await tester.pump(const Duration(seconds: 15));
      await tester.pumpAndSettle();
    }
    expect(
      said,
      unorderedEquals([
        "Couldn't load the numbers.",
        "Couldn't load the projects.",
        "Couldn't load the cleaning queue.",
      ]),
    );

    await _pull(tester);
    data.asked.clear();
    failing.clear();
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(data.asked, unorderedEquals([#stats, #projects, #cleaning]));
    expect(find.textContaining("Couldn't load"), findsNothing);
    await tester.pumpAndSettle(const Duration(seconds: 20));
  });

  testWidgets('the card\'s Retry leaves no failed notice over what then '
      'loaded', (tester) async {
    final failing = {#stats, #projects};
    await _open(
      tester,
      FakeAdminData(failing: failing),
      size: const Size(1280, 800),
      web: true,
    );
    expect(find.text("Couldn't load the numbers."), findsOneWidget);
    failing.clear();

    await tester.tap(
      find.descendant(
        of: find.byType(ProjectsSection),
        matching: find.text('Retry'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining("Couldn't load"), findsNothing);
    await tester.pumpAndSettle(const Duration(seconds: 20));
  });

  testWidgets('a notice\'s Retry tapped after leaving the page asks nothing', (
    tester,
  ) async {
    final data = FakeAdminData(failing: {#stats});
    await _open(tester, data, web: true);
    unawaited(
      tester
          .state<NavigatorState>(find.byType(Navigator))
          .pushReplacement(
            MaterialPageRoute<void>(builder: (_) => const Scaffold()),
          ),
    );
    await tester.pumpAndSettle();
    data.asked.clear();

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(data.asked, isEmpty);
    await tester.pumpAndSettle(const Duration(seconds: 20));
  });

  testWidgets('on the web, coming back to the page from the menu asks every '
      'part again', (tester) async {
    final data = FakeAdminData();
    final app = await pumpApp(
      tester,
      at: '/admin',
      auth: PlatformAdmin.new,
      overrides: [
        isWebPlatformProvider.overrideWithValue(true),
        adminRepositoryProvider.overrideWithValue(data),
        connectivityServiceProvider.overrideWithValue(_Network()),
      ],
    );
    app.read(routerProvider).go('/recordings');
    await tester.pumpAndSettle();
    data.asked.clear();

    app.read(routerProvider).go('/admin');
    await tester.pumpAndSettle();

    expect(data.asked, unorderedEquals([#stats, #projects, #cleaning]));
  });

  testWidgets('narrowing the window keeps the chosen tab highlighted', (
    tester,
  ) async {
    await _open(
      tester,
      FakeAdminData(),
      size: const Size(1280, 800),
      web: true,
    );
    await tester.tap(find.widgetWithText(Tab, 'Cleaning'));
    await tester.pumpAndSettle();

    tester.view.physicalSize = const Size(900, 800);
    await tester.pumpAndSettle();

    expect(find.byType(CleaningSection), findsOneWidget);
    expect(
      DefaultTabController.of(tester.element(find.byType(TabBar))).index,
      2,
    );
  });

  testWidgets('widening the window from the phone\'s Projects tab shows the '
      'overview with the table', (tester) async {
    await _open(tester, _OneProject(), size: const Size(900, 800), web: true);
    await tester.tap(find.widgetWithText(Tab, 'Projects'));
    await tester.pumpAndSettle();

    tester.view.physicalSize = const Size(1280, 800);
    await tester.pumpAndSettle();

    expect(find.byType(OverviewSection), findsOneWidget);
    expect(find.byType(AppTable), findsOneWidget);
    expect(
      DefaultTabController.of(tester.element(find.byType(TabBar))).index,
      0,
    );
  });

  testWidgets('on the phone the first load of the queue is still rows, and a '
      'pull on an empty queue keeps saying it is empty', (tester) async {
    final data = FakeAdminData()..hold = Completer<void>();
    await _open(tester, data);
    await tester.tap(find.widgetWithText(Tab, 'Cleaning'));
    await tester.pumpAndSettle();

    expect(find.byType(StillRows), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    data.hold!.complete();
    await tester.pumpAndSettle();
    data.hold = Completer<void>();
    await tester.fling(
      find.byType(CleaningSection),
      const Offset(0, 400),
      1000,
    );
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(data.asked.where((part) => part == #cleaning), hasLength(2));
    expect(find.byType(StillRows), findsNothing);
    expect(find.text('No recordings flagged for cleaning'), findsOneWidget);

    data.hold!.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('on the web the first load of the queue never reads empty', (
    tester,
  ) async {
    final data = FakeAdminData()..hold = Completer<void>();
    await _open(tester, data, web: true);
    await tester.ensureVisible(find.text('Cleaning'));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Cleaning'));
    await tester.pump();

    expect(find.byType(StillRows), findsOneWidget);
    expect(find.byType(CleaningSection), findsNothing);

    data.hold!.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('on the wide screen a tab change fades the old content out '
      'and the new one in', (tester) async {
    await _open(
      tester,
      FakeAdminData(),
      size: const Size(1280, 800),
      web: true,
    );

    await tester.tap(find.widgetWithText(Tab, 'Cleaning'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(_shownOf(tester, OverviewSection), inExclusiveRange(0, 1));

    await tester.pump(const Duration(milliseconds: 200));
    expect(_shownOf(tester, CleaningSection), inExclusiveRange(0, 1));

    await tester.pumpAndSettle();
    expect(_shownOf(tester, CleaningSection), 1);
    expect(find.byType(OverviewSection), findsNothing);
  });

  testWidgets('on the wide screen a tab change with reduced motion '
      'swaps at once', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await _open(
      tester,
      FakeAdminData(),
      size: const Size(1280, 800),
      web: true,
    );

    await tester.tap(find.widgetWithText(Tab, 'Cleaning'));
    await tester.pump();

    expect(find.byType(OverviewSection), findsNothing);
    expect(_shownOf(tester, CleaningSection), 1);
  });

  testWidgets('a tap on another tab during a change ends on the last tab '
      'tapped', (tester) async {
    await _open(
      tester,
      FakeAdminData(),
      size: const Size(1280, 800),
      web: true,
    );

    await tester.tap(find.widgetWithText(Tab, 'Cleaning'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.widgetWithText(Tab, 'Overview'));
    await tester.pumpAndSettle();

    expect(find.byType(OverviewSection), findsOneWidget);
    expect(find.byType(CleaningSection), findsNothing);
  });

  testWidgets('a recording marked in Cleaning is still marked, and counted by '
      'the button, after a change to Overview and back', (tester) async {
    await _open(tester, _Queued(), size: const Size(1280, 800), web: true);
    await tester.tap(find.widgetWithText(Tab, 'Cleaning'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Mark Flood'));
    await tester.pump();

    await tester.tap(find.widgetWithText(Tab, 'Overview'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(Tab, 'Cleaning'));
    await tester.pumpAndSettle();

    expect(
      tester.getSemantics(find.bySemanticsLabel('Mark Flood')),
      isSemantics(isChecked: true),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Mark Creation')),
      isSemantics(isChecked: false),
    );
    expect(find.text('2 in the queue · 1 marked'), findsOneWidget);
    expect(find.text('Clean Selected (1)'), findsOneWidget);
  });

  for (final (width, start, end) in wideFrame) {
    testWidgets('on the web at $width px both tabs run from $start to $end', (
      tester,
    ) async {
      await _open(
        tester,
        _Queued(),
        size: Size(width, 900),
        web: true,
        menu: true,
      );
      Rect of(Type type) => tester.getRect(find.byType(type));

      for (final section in [AdminTabs, OverviewSection]) {
        expect((of(section).left, of(section).right), (start, end));
      }
      await tester.tap(find.widgetWithText(Tab, 'Cleaning'));
      await tester.pumpAndSettle();

      expect(
        (of(CleaningSection).left, of(CleaningSection).right),
        (start, end),
      );
    });
  }
}
