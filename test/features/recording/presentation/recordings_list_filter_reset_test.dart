/// The list has to follow the URL it was opened with, every time (ENG-383).
///
/// `initState` applies the pendency the route carries, but the tab bar reaches
/// this screen with `context.go('/recordings')` and the State is reused, so
/// `initState` never runs again. The filter from a previous visit survives into
/// a URL that does not name it, and the two disagree — on web a reload then
/// flips what the list shows.
///
/// The fix must not overcorrect: a filter the user applied on this screen has
/// no business in the URL, and a rebuild that does not change the route must
/// leave it alone.
library;

import 'dart:async';

import 'package:flutter/material.dart';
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
import 'package:oral_collector/features/recording/domain/entities/pending_metadata_field.dart';
import 'package:oral_collector/features/recording/domain/entities/recording_filter.dart';
import 'package:oral_collector/features/recording/domain/entities/review_pendency.dart';
import 'package:oral_collector/features/recording/domain/entities/server_recording.dart';
import 'package:oral_collector/features/recording/domain/repositories/recording_api_repository.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recordings_list_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recordings_list_state.dart';
import 'package:oral_collector/features/recording/presentation/recordings_list_screen.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/shared/widgets/app_link.dart';
import 'package:oral_collector/shared/widgets/pressable.dart';

import '../../../support/text_scale.dart';

const _project = Project(id: 'p1', name: 'Kwanga stories', languageId: 'l1');

/// Remembers the `review_flag` of every listing it is asked for, so a test can
/// check the list re-asked the server rather than only that the state changed.
class _FakeApi implements RecordingApiRepository {
  final askedMissing = <bool>[];
  final searched = <String>[];
  final answer = Completer<void>();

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
    askedMissing.add(anyReviewFlag);
    searched.add(search);
    if (search.isNotEmpty) await answer.future;
    return const [];
  }

  @override
  Future<int> countRecordings(
    String projectId, {
    bool anyReviewFlag = false,
    RecordingFilter filter = noRecordingFilter,
    String search = '',
  }) async => 0;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not expected in test');
}

class _FakeLocal implements LocalRecordingRepository {
  @override
  Future<List<LocalRecording>> getAllRecordings(String projectId) async => [
    LocalRecording(
      id: 'r1',
      serverId: 'srv1',
      reviewFlagsJson: '[]',
      projectId: projectId,
      genreId: 'g1',
      title: 'Story',
      durationSeconds: 30,
      fileSizeBytes: 1024,
      format: 'm4a',
      localFilePath: '/tmp/r1.m4a',
      uploadStatus: 'uploaded',
      cleaningStatus: 'none',
      recordedAt: DateTime(2026, 1, 1),
      createdAt: DateTime(2026, 1, 1),
      retryCount: 0,
      uploadedBytes: 0,
      metadataSyncStatus: MetadataSyncStatus.pending,
      pendingMetadataJson: '[]',
      metadataRetryCount: 0,
    ),
  ];

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not expected in test');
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

class _SyncNotifierAt extends SyncNotifier {
  _SyncNotifierAt({required bool online}) : _online = online;

  final bool _online;

  @override
  SyncState build() => SyncState(isOnline: _online);

  @override
  Future<void> processQueue() async {}
}

void main() {
  late _FakeApi api;
  late List<Override> overrides;

  // The real notifier throughout: the question is what the screen does to the
  // filter it owns, and a fake notifier would answer a different one.
  void useOverrides({required bool online}) {
    api = _FakeApi();
    overrides = <Override>[
      recordingApiRepositoryProvider.overrideWithValue(api),
      localRecordingRepositoryProvider.overrideWithValue(_FakeLocal()),
      projectNotifierProvider.overrideWith(_FakeProjectNotifier.new),
      genreNotifierProvider.overrideWith(_FakeGenreNotifier.new),
      syncNotifierProvider.overrideWith(() => _SyncNotifierAt(online: online)),
    ];
  }

  setUp(() => useOverrides(online: false));

  Future<void> pumpChild(WidgetTester tester, Widget child) =>
      pumpAtTextScale(tester, overrides: overrides, child: child);

  Future<void> openList(WidgetTester tester, PendencyKind? flag) async {
    await pumpChild(tester, RecordingsListScreen(initialReviewFlag: flag));
    await tester.pump();
    await tester.pump();
  }

  RecordingsView filterOf(WidgetTester tester) => ProviderScope.containerOf(
    tester.element(find.byType(RecordingsListScreen)),
  ).read(recordingsListNotifierProvider).view;

  testWidgets('coming back to the plain list drops the pendency it had', (
    tester,
  ) async {
    await openList(tester, PendencyKind.classification);
    expect(filterOf(tester), RecordingsView.missing);

    // The tab bar's `context.go('/recordings')`: same screen, same State, a
    // route that names no pendency.
    await openList(tester, null);

    expect(filterOf(tester), RecordingsView.all);
  });

  testWidgets('a rebuild that changes no route leaves the user filter alone', (
    tester,
  ) async {
    await openList(tester, null);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(RecordingsListScreen)),
    );
    await container
        .read(recordingsListNotifierProvider.notifier)
        .setView(RecordingsView.missing);
    await tester.pump();

    // Rebuilt for its own reasons, still on `/recordings`. A reset keyed on
    // the route rather than on what changed would wipe a filter the user just
    // chose from the sheet.
    await openList(tester, null);

    expect(filterOf(tester), RecordingsView.missing);
  });

  testWidgets('a filter chosen in the sheet survives leaving and coming back', (
    tester,
  ) async {
    await openList(tester, null);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(RecordingsListScreen)),
    );
    await container
        .read(recordingsListNotifierProvider.notifier)
        .setView(RecordingsView.missing);
    await tester.pump();

    // Away: the State is disposed, as it is when the user leaves for another
    // tab. The container outlives the screen, so the filter is still set.
    await pumpChild(tester, const SizedBox.shrink());
    await tester.pump();
    expect(find.byType(RecordingsListScreen), findsNothing);

    // Back on `/recordings`, a route that names no pendency. `initState` runs
    // again here, and the filter it must not touch is the one the user chose.
    await openList(tester, null);

    expect(filterOf(tester), RecordingsView.missing);
  });

  testWidgets('a search typed stays, and the keyboard stays shut, after '
      '«Filtrar» opens something over the whole app and it closes', (
    tester,
  ) async {
    await pumpChild(
      tester,
      Navigator(
        onGenerateRoute: (_) => MaterialPageRoute<void>(
          builder: (_) => const RecordingsListScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'hunter');
    await tester.pump();

    await tester.tap(
      find.bySemanticsLabel('Filter by genre, storyteller or who recorded'),
    );
    await tester.pump(const Duration(seconds: 1));
    Navigator.of(
      tester.element(find.byType(RecordingsListScreen)),
      rootNavigator: true,
    ).pop();
    await tester.pump(const Duration(seconds: 1));

    final field = tester.widget<EditableText>(find.byType(EditableText));
    expect(field.controller.text, 'hunter');
    expect(field.focusNode.hasFocus, isFalse);

    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(
      tester
          .widget<EditableText>(find.byType(EditableText))
          .focusNode
          .hasPrimaryFocus,
      isTrue,
    );
  });

  testWidgets('a search typed stays, and the keyboard stays shut, after '
      '«Importar» opens its page and it closes', (tester) async {
    final router = GoRouter(
      initialLocation: '/recordings',
      routes: [
        ShellRoute(
          builder: (_, _, child) => child,
          routes: [
            GoRoute(
              path: '/recordings',
              builder: (_, _) => const RecordingsListScreen(),
            ),
          ],
        ),
        GoRoute(
          path: '/import-file',
          builder: (_, _) => const Scaffold(body: Text('import page')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await pumpAtTextScale(tester, overrides: overrides, routerConfig: router);
    await tester.pump();
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'hunter');
    await tester.pump();

    await tester.tap(find.bySemanticsLabel('Import audio'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('import page'), findsOneWidget);
    router.pop();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    final field = tester.widget<EditableText>(find.byType(EditableText));
    expect(field.controller.text, 'hunter');
    expect(field.focusNode.hasFocus, isFalse);
  });

  testWidgets('«Clear» turns every filter off and empties the search', (
    tester,
  ) async {
    await openList(tester, null);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(RecordingsListScreen)),
    );
    await container.read(recordingsListNotifierProvider.notifier).applyFilter((
      genreId: 'g1',
      subcategoryId: null,
      storytellerId: null,
      userId: null,
      onlyNeedsCleaning: false,
    ));
    await tester.enterText(find.byType(TextField), 'hunter');
    await tester.pump();

    await tester.tap(find.widgetWithText(AppLink, 'Clear'));
    await tester.pump();

    final list = container.read(recordingsListNotifierProvider);
    expect(list.filter, noRecordingFilter);
    expect(list.searchQuery, '');
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '',
    );
  });

  testWidgets('clearing the search empties the field on screen', (
    tester,
  ) async {
    await openList(tester, null);
    await tester.enterText(find.byType(TextField), 'hunter');
    await tester.pump();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(RecordingsListScreen)),
    );

    await container
        .read(recordingsListNotifierProvider.notifier)
        .clearAllFilters(clearSearch: true);
    await tester.pump();

    expect(container.read(recordingsListNotifierProvider).searchQuery, '');
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '',
    );
  });

  testWidgets(
    'the clear cross shows only with text, named and 44 wide',
    (tester) async {
      await openList(tester, null);
      final clear = find.bySemanticsLabel('Clear');
      expect(clear, findsNothing);

      await tester.enterText(find.byType(TextField), 'hunter');
      await tester.pump();

      expect(clear, findsOneWidget);
      final size = tester.getSize(
        find.descendant(
          of: find.byType(TextField),
          matching: find.byType(Pressable),
        ),
      );
      expect(size.width, greaterThanOrEqualTo(44));
      expect(size.height, greaterThanOrEqualTo(44));
    },
    variant: TargetPlatformVariant.all(),
  );

  testWidgets('following the route back to no pendency re-asks the server', (
    tester,
  ) async {
    useOverrides(online: true);
    await openList(tester, PendencyKind.classification);
    expect(api.askedMissing.last, isTrue);

    // The tab bar's `context.go('/recordings')`. Clearing the state is not
    // enough: the narrowing lives on the server, so a list left holding the
    // filtered page shows fewer recordings than the URL says it should.
    await openList(tester, null);

    expect(api.askedMissing.last, isFalse);
  });

  testWidgets('the field keeps its text and cursor while the server answers', (
    tester,
  ) async {
    useOverrides(online: true);
    await openList(tester, null);
    final field = tester.widget<TextField>(find.byType(TextField)).controller!;

    await tester.enterText(find.byType(TextField), 'hunter');
    field.selection = const TextSelection.collapsed(offset: 3);
    await tester.pump(const Duration(milliseconds: 300));
    expect(api.searched.last, 'hunter');
    expect(field.text, 'hunter');
    expect(field.selection, const TextSelection.collapsed(offset: 3));

    api.answer.complete();
    await tester.pump();
    await tester.pump();

    expect(field.text, 'hunter');
    expect(field.selection, const TextSelection.collapsed(offset: 3));
  });
}
