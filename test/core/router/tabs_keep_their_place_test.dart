import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/router/app_router.dart';
import 'package:oral_collector/features/genre/domain/entities/genre.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_notifier.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_state.dart';
import 'package:oral_collector/features/home/presentation/home_screen.dart';
import 'package:oral_collector/features/home/presentation/notifiers/home_notifier.dart';
import 'package:oral_collector/features/home/presentation/notifiers/home_state.dart';
import 'package:oral_collector/features/home/presentation/notifiers/latest_recordings_provider.dart';
import 'package:oral_collector/features/profile/presentation/profile_screen.dart';
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/data/services/storage_guard.dart';
import 'package:oral_collector/features/recording/domain/entities/recording_filter.dart';
import 'package:oral_collector/features/recording/domain/entities/server_recording.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/interrupted_sessions_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_state.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recordings_list_notifier.dart';
import 'package:oral_collector/features/recording/presentation/recordings_list_screen.dart';
import 'package:oral_collector/features/recording/presentation/widgets/recording_row.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/shared/widgets/app_shell/floating_nav_bar.dart';

import '../../support/router_app.dart';

class _QuietHome extends HomeNotifier {
  _QuietHome([this._onRefresh]);

  final void Function()? _onRefresh;

  @override
  HomeState build() => const HomeState();

  @override
  Future<void> refreshAll() async => _onRefresh?.call();
}

class _GrowingServer extends FakeApi {
  int calls = 0;
  final recordings = <ServerRecording>[];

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
    calls++;
    return [...recordings];
  }
}

class _GrowingStorage extends OnlineSync {
  _GrowingStorage(this._bytes);

  final int Function() _bytes;

  @override
  Future<({int usedBytes, int freeBytes, int totalBytes})>
  getStorageSnapshot() async =>
      (usedBytes: _bytes(), freeBytes: 0, totalBytes: 8192);
}

class _OneGenre extends FakeGenreNotifier {
  @override
  GenreState build() => const GenreState(
    genres: [
      Genre(id: 'g1', name: 'Folk Tale', sortOrder: 1, subcategories: []),
    ],
  );
}

ServerRecording _recorded(String id, String genreId, [String? sub]) =>
    ServerRecording(
      id: id,
      projectId: 'p1',
      genreId: genreId,
      subcategoryId: sub,
      title: 'Story $id',
      durationSeconds: 30,
      fileSizeBytes: 1024,
      format: 'm4a',
      uploadStatus: 'uploaded',
      cleaningStatus: 'none',
      recordedAt: DateTime(2026, 1, 2),
    );

Future<ProviderContainer> _openSubcategoryFromHome(WidgetTester tester) async {
  final server = _GrowingServer()
    ..recordings.addAll([
      _recorded('r1', 'g1'),
      _recorded('r2', 'g1', 's1'),
      _recorded('r3', 'g2'),
    ]);
  final app = await _pump(
    tester,
    at: '/home',
    overrides: [recordingApiRepositoryProvider.overrideWithValue(server)],
  );
  app.read(routerProvider).go('/recordings?genreId=g1&subcategoryId=s1');
  await settle(tester);
  expect(find.text('Story r2'), findsOneWidget);
  return app;
}

Future<void> _visitHomeAndComeBack(WidgetTester tester) async {
  await _tapTab(tester, 'Home');
  await _tapTab(tester, 'Recordings');
}

Future<void> _tapTab(WidgetTester tester, String label) async {
  await tester.tap(find.bySemanticsLabel('$label tab'));
  await settle(tester);
}

class _NoMicrophone extends RecordingSessionNotifier {
  @override
  RecordingState build() => const RecordingState();

  @override
  Future<StorageCheck<PreStartSeverity>> checkStorageBeforeStart() async =>
      const StorageCheck(
        severity: PreStartSeverity.ok,
        freeBytes: 1 << 40,
        estimatedSeconds: 1 << 20,
      );

  @override
  Future<bool> askBeforeStart() async => false;
}

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  required String at,
  List<Override> overrides = const [],
  void Function()? onHomeRefresh,
}) => pumpApp(
  tester,
  at: at,
  overrides: [
    homeNotifierProvider.overrideWith(() => _QuietHome(onHomeRefresh)),
    latestRecordingsProvider.overrideWith((ref) => const AsyncData([])),
    ...overrides,
  ],
);

State _stateOf(WidgetTester tester, Type screen) =>
    tester.state(find.byType(screen, skipOffstage: false));

void main() {
  testWidgets('each tab is the same screen after a visit to the other', (
    tester,
  ) async {
    await _pump(tester, at: '/home');
    final home = _stateOf(tester, HomeScreen);
    await _tapTab(tester, 'Recordings');
    final recordings = _stateOf(tester, RecordingsListScreen);

    await _tapTab(tester, 'Home');
    await _tapTab(tester, 'Recordings');

    expect(identical(_stateOf(tester, HomeScreen), home), isTrue);
    expect(
      identical(_stateOf(tester, RecordingsListScreen), recordings),
      isTrue,
    );
  });

  testWidgets('coming back to Recordings asks the server again and shows '
      'what it gained', (tester) async {
    final server = _GrowingServer();
    await _pump(
      tester,
      at: '/home',
      overrides: [recordingApiRepositoryProvider.overrideWithValue(server)],
    );
    await _tapTab(tester, 'Recordings');
    expect(server.calls, 1);

    await _tapTab(tester, 'Home');
    server.recordings.add(serverRecording);
    await _tapTab(tester, 'Recordings');

    expect(server.calls, 2);
    expect(find.byType(RecordingRow), findsOneWidget);
  });

  testWidgets('coming back to Home reads its numbers again', (tester) async {
    var refreshes = 0;
    await _pump(tester, at: '/recordings', onHomeRefresh: () => refreshes++);
    await _tapTab(tester, 'Home');
    expect(refreshes, 1);

    await _tapTab(tester, 'Recordings');
    await _tapTab(tester, 'Home');

    expect(refreshes, 2);
  });

  testWidgets('a filter cleared on Recordings stays cleared after a visit '
      'to Home', (tester) async {
    final app = await _openSubcategoryFromHome(tester);
    final list = app.read(recordingsListNotifierProvider.notifier);
    await list.setGenreFilter(null);
    await list.setSubcategoryFilter(null);
    await settle(tester);

    await _visitHomeAndComeBack(tester);

    expect(find.byType(RecordingRow), findsNWidgets(3));
  });

  testWidgets('a genre picked in the sheet stays after a visit to Home', (
    tester,
  ) async {
    final app = await _openSubcategoryFromHome(tester);
    final list = app.read(recordingsListNotifierProvider.notifier);
    await list.setSubcategoryFilter(null);
    await list.setGenreFilter('g2');
    await settle(tester);

    await _visitHomeAndComeBack(tester);

    expect(find.byType(RecordingRow), findsOneWidget);
    expect(find.text('Story r3'), findsOneWidget);
  });

  testWidgets('a genre opens its recordings filtered on a list kept alive', (
    tester,
  ) async {
    final server = _GrowingServer()
      ..recordings.addAll([serverRecording, _recorded('r2', 'g1', 's1')]);
    final app = await _pump(
      tester,
      at: '/recordings',
      overrides: [recordingApiRepositoryProvider.overrideWithValue(server)],
    );
    expect(find.byType(RecordingRow), findsNWidgets(2));
    await _tapTab(tester, 'Home');

    Future<void> openSubcategory() async {
      app.read(routerProvider).go('/recordings?genreId=g1&subcategoryId=s1');
      await settle(tester);
    }

    await openSubcategory();
    expect(find.byType(RecordingRow), findsOneWidget);
    expect(find.text('Story r2'), findsOneWidget);

    final list = app.read(recordingsListNotifierProvider.notifier);
    await list.setGenreFilter(null);
    await list.setSubcategoryFilter(null);
    await settle(tester);
    expect(find.byType(RecordingRow), findsNWidgets(2));
    await _tapTab(tester, 'Home');
    await openSubcategory();

    expect(find.byType(RecordingRow), findsOneWidget);
  });

  testWidgets('coming back to Home keeps its genres on screen', (tester) async {
    await _pump(
      tester,
      at: '/home',
      overrides: [genreNotifierProvider.overrideWith(_OneGenre.new)],
    );
    await _tapTab(tester, 'Recordings');
    await _tapTab(tester, 'Home');

    expect(find.text('Folk Tale'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('Home\'s initials open Profile and its back disc returns Home', (
    tester,
  ) async {
    final app = await pumpApp(
      tester,
      at: '/home',
      settled: false,
      overrides: [
        homeNotifierProvider.overrideWith(_QuietHome.new),
        syncNotifierProvider.overrideWith(() => _GrowingStorage(() => 0)),
      ],
    );
    await tester.pump();
    await tester.pump();

    await tester.tap(find.bySemanticsLabel(RegExp('^Profile of')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.byType(FloatingNavBar), findsNothing);
    expect(app.read(routerProvider).canPop(), isTrue);

    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(ProfileScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('opening Profile again reads the storage used again', (
    tester,
  ) async {
    var bytes = 2048;
    final app = await pumpApp(
      tester,
      at: '/home',
      settled: false,
      overrides: [
        homeNotifierProvider.overrideWith(_QuietHome.new),
        syncNotifierProvider.overrideWith(() => _GrowingStorage(() => bytes)),
      ],
    );
    final router = app.read(routerProvider);

    unawaited(router.push('/profile'));
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('2.0 KB'), findsOneWidget);

    router.pop();
    await tester.pump();
    await tester.pump();
    bytes = 4096;
    unawaited(router.push('/profile'));
    await tester.pump();
    await tester.pump();

    expect(find.textContaining('4.0 KB'), findsOneWidget);
  });

  testWidgets('a second recovery opens on its own recording', (tester) async {
    final app = await _pump(tester, at: '/home');
    Future<RecordingResult> recover(String name) async {
      final result = RecordingResult(filePath: name, durationSeconds: 5);
      app.read(pendingRecoveryProvider.notifier).state = PendingRecovery(
        result: result,
        sessionId: name,
        genreId: 'g1',
        subcategoryId: null,
      );
      app.read(routerProvider).go('/recovery-confirm');
      await settle(tester);
      return result;
    }

    await recover('first');
    app.read(routerProvider).go('/home');
    await settle(tester);
    final second = await recover('second');

    expect(app.read(pendingRecordingDecisionProvider), same(second));
  });

  testWidgets('a new entry into Record leaves no question for the tabs', (
    tester,
  ) async {
    final app = await _pump(
      tester,
      at: '/home',
      overrides: [
        recordingSessionNotifierProvider.overrideWith(_NoMicrophone.new),
      ],
    );
    app.read(pendingRecoveryProvider.notifier).state = const PendingRecovery(
      result: RecordingResult(filePath: 'left', durationSeconds: 5),
      sessionId: 'left',
      genreId: 'g1',
      subcategoryId: null,
    );
    app.read(routerProvider).go('/recovery-confirm');
    await settle(tester);
    app.read(routerProvider).go('/home');
    await settle(tester);
    app.read(routerProvider).go('/record');
    await settle(tester);

    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Minimize'));
    await settle(tester);

    expect(find.text('Cancel'), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
