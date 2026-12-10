import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_notifier.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_state.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_notifier.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_state.dart';
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/data/repositories/local_recording_repository.dart';
import 'package:oral_collector/features/recording/domain/entities/local_recording_entity.dart';
import 'package:oral_collector/features/recording/domain/entities/recording_filter.dart';
import 'package:oral_collector/features/recording/domain/entities/server_recording.dart';
import 'package:oral_collector/features/recording/domain/repositories/recording_api_repository.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recordings_list_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recordings_list_state.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/stopped_web_sends_provider.dart';
import 'package:oral_collector/features/recording/presentation/recordings_list_screen.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/app_shell.dart';

const _project = Project(id: 'p1', name: 'P', languageId: 'l1');

class _GatedApi implements RecordingApiRepository {
  _GatedApi(this.count);

  int count;
  final gate = Completer<void>();

  @override
  Future<List<ServerRecording>> listRecordings(
    String projectId, {
    int offset = 0,
    int limit = 50,
    String? title,
    String? uploadStatus,
    bool anyReviewFlag = false,
    RecordingFilter filter = noRecordingFilter,
    String search = '',
  }) async {
    await gate.future;
    if (offset > 0) return const [];
    return [
      for (var i = 0; i < count; i++)
        ServerRecording(
          id: 'r$i',
          projectId: 'p1',
          genreId: 'g1',
          title: 'Story $i',
          durationSeconds: 42,
          fileSizeBytes: 2048,
          format: 'm4a',
          uploadStatus: 'uploaded',
          cleaningStatus: 'none',
          recordedAt: DateTime(2026, 1, 1),
        ),
    ];
  }

  @override
  Future<int> countRecordings(
    String projectId, {
    bool anyReviewFlag = false,
    RecordingFilter filter = noRecordingFilter,
    String search = '',
  }) async => count;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

class _FakeLocal implements LocalRecordingRepository {
  @override
  Future<List<LocalRecording>> getAllRecordings(String projectId) async =>
      const [];

  @override
  Future<List<LocalRecording>> getPendingWebUploads() async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

class _FakeProjectNotifier extends ProjectNotifier {
  @override
  ProjectState build() => const ProjectState(activeProject: _project);
}

class _FakeGenreNotifier extends GenreNotifier {
  @override
  GenreState build() => const GenreState();

  @override
  Future<void> fetchGenres() async {}
}

class _OnlineSync extends SyncNotifier {
  @override
  SyncState build() => const SyncState(isOnline: true);

  @override
  Future<void> processQueue() async {}
}

double _opacityOf(WidgetTester tester, String title) => tester
    .widgetList<Opacity>(
      find.ancestor(of: find.text(title), matching: find.byType(Opacity)),
    )
    .fold(1, (shown, layer) => shown * layer.opacity);

double _shownOf(WidgetTester tester, String title) => tester
    .widgetList<SliverFadeTransition>(
      find.ancestor(
        of: find.text(title),
        matching: find.byType(SliverFadeTransition),
      ),
    )
    .fold(1, (shown, layer) => shown * layer.opacity.value);

void _choose(WidgetTester tester, RecordingsView view) => unawaited(
  ProviderScope.containerOf(
    tester.element(find.byType(RecordingsListScreen)),
  ).read(recordingsListNotifierProvider.notifier).setView(view),
);

Future<GoRouter> _pumpList(
  WidgetTester tester,
  _GatedApi api, {
  List<String>? opened,
  double width = 390,
  bool web = false,
  List<LocalRecordingEntity> stopped = const [],
}) async {
  tester.view.physicalSize = Size(width * 3, 844 * 3);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
  final router = GoRouter(
    initialLocation: '/recordings',
    routes: [
      GoRoute(
        path: '/recordings',
        builder: (_, _) => const RecordingsListScreen(),
      ),
      GoRoute(path: '/elsewhere', builder: (_, _) => const SizedBox()),
      GoRoute(
        path: '/recording/:id',
        builder: (_, state) {
          opened?.add(state.pathParameters['id']!);
          return const SizedBox();
        },
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        recordingApiRepositoryProvider.overrideWithValue(api),
        localRecordingRepositoryProvider.overrideWithValue(_FakeLocal()),
        projectNotifierProvider.overrideWith(_FakeProjectNotifier.new),
        genreNotifierProvider.overrideWith(_FakeGenreNotifier.new),
        syncNotifierProvider.overrideWith(_OnlineSync.new),
        isWebPlatformProvider.overrideWithValue(web),
        stoppedWebSendsProvider.overrideWithValue(stopped),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 500));
  api.gate.complete();
  await tester.pump();
  await tester.pump();
  return router;
}

final _stoppedSend = LocalRecordingEntity(
  id: 'l1',
  projectId: 'p1',
  genreId: 'g1',
  durationSeconds: 10,
  fileSizeBytes: 1024,
  format: 'm4a',
  localFilePath: '',
  uploadStatus: 'failed',
  cleaningStatus: 'none',
  recordedAt: DateTime(2026, 1, 1),
  createdAt: DateTime(2026, 1, 1),
  retryCount: 0,
  uploadedBytes: 0,
);

double _top(WidgetTester tester, Finder finder) =>
    tester.getTopLeft(finder.first).dy;

void main() {
  testWidgets('a refresh, new data and a return leave every row whole', (
    tester,
  ) async {
    final api = _GatedApi(2);
    final router = await _pumpList(tester, api);
    await tester.pumpAndSettle();

    api.count = 3;
    final container = ProviderScope.containerOf(
      tester.element(find.byType(RecordingsListScreen)),
    );
    unawaited(
      container.read(recordingsListNotifierProvider.notifier).fetchRecordings(),
    );
    await tester.pump();
    await tester.pump();
    expect(_opacityOf(tester, 'Story 2'), 1);

    router.go('/elsewhere');
    await tester.pumpAndSettle();
    router.go('/recordings');
    await tester.pump();
    await tester.pump();
    expect(find.text('Story 0'), findsOneWidget);
    expect(_opacityOf(tester, 'Story 0'), 1);
  });

  testWidgets('a row reached by scrolling is whole on its first frame', (
    tester,
  ) async {
    final api = _GatedApi(40);
    await _pumpList(tester, api);
    await tester.pump(const Duration(seconds: 1));

    await tester.scrollUntilVisible(
      find.text('Story 30'),
      300,
      scrollable: find.byType(Scrollable).first,
    );

    expect(_opacityOf(tester, 'Story 30'), 1);
  });

  testWidgets('a tap that spans the end of an arrival opens the recording', (
    tester,
  ) async {
    final opened = <String>[];
    final api = _GatedApi(3);
    await _pumpList(tester, api, opened: opened);
    await tester.pump(const Duration(milliseconds: 500));
    expect(_opacityOf(tester, 'Story 0'), lessThan(1));

    final tap = await tester.startGesture(
      tester.getCenter(find.text('Story 0')),
    );
    await tester.pump(const Duration(milliseconds: 40));
    await tap.up();
    await tester.pumpAndSettle();

    expect(opened, ['r0']);
  });

  testWidgets('a row that has not begun to arrive takes no tap', (
    tester,
  ) async {
    final opened = <String>[];
    await _pumpList(tester, _GatedApi(3), opened: opened);
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.text('Story 2'), warnIfMissed: false);
    await tester.pump();
    expect(opened, isEmpty);

    await tester.pumpAndSettle();
    await tester.tap(find.text('Story 2'));
    await tester.pumpAndSettle();
    expect(opened, ['r2']);
  });

  testWidgets('on the web from 1024 px the recordings are a table', (
    tester,
  ) async {
    final opened = <String>[];
    await _pumpList(
      tester,
      _GatedApi(2),
      opened: opened,
      width: 1024,
      web: true,
    );
    await tester.pumpAndSettle();
    expect(find.text('Recording'), findsOneWidget);

    await tester.tap(find.text('Story 1'));
    await tester.pumpAndSettle();
    expect(opened, ['r1']);
  });

  testWidgets('on the web under 1024 px the phone list', (tester) async {
    await _pumpList(tester, _GatedApi(2), width: 1023, web: true);
    await tester.pumpAndSettle();

    expect(find.text('Story 1'), findsOneWidget);
    expect(find.text('Recording'), findsNothing);
    expect(find.text('Needs you'), findsNothing);
  });

  testWidgets('under 1024 px a stopped send sits under search and the tabs', (
    tester,
  ) async {
    await _pumpList(
      tester,
      _GatedApi(2),
      width: 390,
      web: true,
      stopped: [_stoppedSend],
    );
    await tester.pumpAndSettle();

    final search = _top(tester, find.text('Search'));
    final tabs = _top(tester, find.textContaining('All'));
    final block = _top(tester, find.text('Needs you'));
    final rows = _top(tester, find.text('Story 0'));
    expect(search, lessThan(tabs));
    expect(tabs, lessThan(block));
    expect(block, lessThan(rows));
  });

  testWidgets('from 1024 px a stopped send sits between search and table', (
    tester,
  ) async {
    await _pumpList(
      tester,
      _GatedApi(2),
      width: 1280,
      web: true,
      stopped: [_stoppedSend],
    );
    await tester.pumpAndSettle();

    final search = _top(tester, find.text('Search'));
    final block = _top(tester, find.text('Needs you'));
    final table = _top(tester, find.text('Recording'));
    expect(search, lessThan(block));
    expect(block, lessThan(table));
  });

  testWidgets('off the web, a 1280 px window keeps the phone list', (
    tester,
  ) async {
    await _pumpList(tester, _GatedApi(2), width: 1280);
    await tester.pumpAndSettle();

    expect(find.text('Story 1'), findsOneWidget);
    expect(find.text('Recording'), findsNothing);
  });

  testWidgets('the empty project card shows only for an empty project', (
    tester,
  ) async {
    await _pumpList(tester, _GatedApi(0), width: 1024, web: true);
    await tester.pumpAndSettle();
    expect(find.text('No recordings in this project yet.'), findsOneWidget);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(RecordingsListScreen)),
    );
    var recordRan = 0;
    container.read(recordTabActionProvider.notifier).state = () async {
      recordRan++;
    };
    await tester.tap(find.text('Record'));
    await tester.pumpAndSettle();
    expect(recordRan, 1);

    container.read(recordingsListNotifierProvider.notifier).setSearchQuery('z');
    await tester.pumpAndSettle();
    expect(find.text('No recordings in this project yet.'), findsNothing);
  });

  for (final (layout, width, web) in [
    ('phone', 390.0, false),
    ('wide web', 1280.0, true),
  ]) {
    testWidgets('on the $layout list a change of view fades the old rows out '
        'and the new ones in', (tester) async {
      await _pumpList(tester, _GatedApi(2), width: width, web: web);
      await tester.pumpAndSettle();
      final scrolled = tester.state<ScrollableState>(
        find.byType(Scrollable).first,
      );

      _choose(tester, RecordingsView.missing);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(_shownOf(tester, 'Story 0'), inExclusiveRange(0, 1));

      await tester.pump(const Duration(milliseconds: 200));
      expect(_shownOf(tester, 'Story 0'), inExclusiveRange(0, 1));

      await tester.pumpAndSettle();
      expect(_opacityOf(tester, 'Story 0'), 1);
      expect(_shownOf(tester, 'Story 1'), 1);
      expect(scrolled.position.pixels, 0);
    });

    testWidgets('on the $layout list a change of view with reduced motion '
        'swaps at once', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await _pumpList(tester, _GatedApi(2), width: width, web: web);
      await tester.pumpAndSettle();

      _choose(tester, RecordingsView.missing);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(_shownOf(tester, 'Story 0'), 1);
    });
  }

  testWidgets('a tap on another view while the rows arrive never lifts them '
      'and ends on the last view tapped', (tester) async {
    await _pumpList(tester, _GatedApi(2), width: 1280, web: true);
    await tester.pumpAndSettle();

    _choose(tester, RecordingsView.missing);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final arriving = _shownOf(tester, 'Story 0');
    expect(arriving, inExclusiveRange(0, 1));

    _choose(tester, RecordingsView.all);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(_shownOf(tester, 'Story 0'), lessThanOrEqualTo(arriving));

    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(RecordingsListScreen)),
    );
    expect(
      container.read(recordingsListNotifierProvider).view,
      RecordingsView.all,
    );
    expect(_shownOf(tester, 'Story 0'), 1);
  });

  testWidgets('a change of view keeps the scroll place and the rows', (
    tester,
  ) async {
    await _pumpList(tester, _GatedApi(40), width: 390);
    await tester.pumpAndSettle();
    final scrollable = find.byType(Scrollable).first;
    await tester.drag(scrollable, const Offset(0, -600));
    await tester.pumpAndSettle();
    final place = tester.state<ScrollableState>(scrollable).position.pixels;
    expect(place, greaterThan(0));

    _choose(tester, RecordingsView.missing);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.state<ScrollableState>(scrollable).position.pixels, place);

    await tester.pumpAndSettle();
    expect(tester.state<ScrollableState>(scrollable).position.pixels, place);
    expect(_shownOf(tester, 'Story 20'), 1);
  });
}
