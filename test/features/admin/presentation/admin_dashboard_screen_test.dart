import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/admin/data/providers.dart';
import 'package:oral_collector/features/admin/domain/entities/admin_stats.dart';
import 'package:oral_collector/features/admin/presentation/admin_dashboard_screen.dart';
import 'package:oral_collector/features/admin/presentation/widgets/cleaning_section.dart';
import 'package:oral_collector/features/admin/presentation/widgets/overview_section.dart';
import 'package:oral_collector/features/admin/presentation/widgets/projects_section.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/sync/data/providers.dart';
import 'package:oral_collector/features/sync/domain/repositories/connectivity_service.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/app_tile.dart';
import 'package:oral_collector/shared/widgets/clay_bar.dart';
import 'package:oral_collector/shared/widgets/still_rows.dart';
import 'package:oral_collector/shared/widgets/updating_line.dart';

import '../../../support/admin_data.dart';
import '../../../support/router_app.dart';
import '../../../support/text_scale.dart';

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

class _Listed extends FakeAdminData {
  _Listed({super.stats});

  @override
  Future<List<Project>> fetchAllProjects() async {
    await super.fetchAllProjects();
    return [
      Project(
        id: 'p1',
        name: 'Atos',
        languageId: 'l1',
        languageName: 'Kosraean',
        memberCount: 8,
        recordingCount: 124,
        totalDurationSeconds: 40200,
        createdAt: DateTime(2026, 3, 12),
      ),
    ];
  }
}

class _OneProject extends FakeAdminData {
  _OneProject({super.failing});

  @override
  Future<List<Project>> fetchAllProjects() async {
    await super.fetchAllProjects();
    return const [Project(id: 'p1', name: 'Atos', languageId: 'l1')];
  }
}

Future<void> _open(
  WidgetTester tester,
  FakeAdminData data, {
  Size size = kPhoneSize,
  bool web = false,
  SyncNotifier Function() sync = OnlineSync.new,
  _Network? network,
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
        home: const AdminDashboardScreen(),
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

void main() {
  testWidgets('each part that did not load is said in its own sentence', (
    tester,
  ) async {
    await _open(tester, FakeAdminData(failing: {#stats, #projects, #cleaning}));

    final said = <String>[];
    while (find.textContaining('Pull to try again').evaluate().isNotEmpty) {
      final notice = find.textContaining('Pull to try again');
      said.add(tester.widget<Text>(notice).data!);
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

  testWidgets('on the wide web the overview is one page: no app bar, no back '
      'arrow, no rail, two tabs, the five numbers in a row over the table of '
      'every project', (tester) async {
    await _open(
      tester,
      _Listed(
        stats: const AdminStats(
          totalProjects: 4,
          totalLanguages: 3,
          totalRecordings: 226,
          totalDurationSeconds: 17 * 3600 + 45 * 60,
          activeUsers: 18,
        ),
      ),
      size: const Size(1280, 800),
      web: true,
    );

    expect(find.byType(AppBar), findsNothing);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.byIcon(LucideIcons.arrowLeft), findsNothing);
    expect(find.text('Administration'), findsOneWidget);
    expect(find.byType(Tab), findsNWidgets(2));
    expect(find.widgetWithText(Tab, 'Overview'), findsOneWidget);
    expect(find.widgetWithText(Tab, 'Cleaning'), findsOneWidget);
    expect(find.widgetWithText(Tab, 'Projects'), findsNothing);

    expect(find.bySemanticsLabel('4 projects'), findsOneWidget);
    expect(find.bySemanticsLabel('18 active people'), findsOneWidget);
    final numbers = tester.getRect(find.byType(OverviewSection));
    expect(numbers.height, lessThan(120));
    expect(find.text('Projects'), findsOneWidget);
    expect(find.text('Atos'), findsOneWidget);
    expect(find.text('12 Mar 2026'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Atos')).dy,
      greaterThan(numbers.bottom),
    );
  });

  testWidgets('on the wide web the first load is five still numbers in a row '
      'and still rows', (tester) async {
    final data = FakeAdminData()..hold = Completer<void>();
    await _open(tester, data, size: const Size(1280, 800), web: true);

    expect(
      find.descendant(
        of: find.byType(OverviewSection),
        matching: find.byType(ClayBar),
      ),
      findsNWidgets(10),
    );
    expect(find.byType(StillRows), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    data.hold!.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('on a web window under 1024 the admin screen has the phone\'s '
      'three tabs', (tester) async {
    await _open(
      tester,
      FakeAdminData(),
      size: const Size(1023, 800),
      web: true,
    );

    expect(find.byType(Tab), findsNWidgets(3));
    expect(find.byIcon(LucideIcons.arrowLeft), findsNothing);
    expect(find.byType(NavigationRail), findsNothing);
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
}
