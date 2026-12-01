/// What the list itself has to say once a pendency filter is on (ENG-381).
///
/// Landing in a narrowed list with nothing on screen to say so is the worst
/// outcome of this feature: the user reads a short list as the whole project.
library;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/features/auth/data/providers/role_provider.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_notifier.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_state.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_notifier.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_state.dart';
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/data/repositories/local_recording_repository.dart';
import 'package:oral_collector/features/recording/domain/entities/local_recording_entity.dart';
import 'package:oral_collector/features/recording/domain/entities/recording_filter.dart';
import 'package:oral_collector/features/recording/domain/entities/review_pendency.dart';
import 'package:oral_collector/features/recording/domain/entities/server_recording.dart';
import 'package:oral_collector/features/recording/domain/repositories/recording_api_repository.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recordings_list_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recordings_list_state.dart';
import 'package:oral_collector/features/recording/presentation/recordings_list_screen.dart';
import 'package:oral_collector/features/recording/presentation/widgets/filter_sheet.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/l10n/app_localizations_en.dart';
import 'package:oral_collector/shared/widgets/app_selector.dart';

import '../../../support/text_scale.dart';

final _l10n = AppLocalizationsEn();

const _project = Project(id: 'p1', name: 'Kwanga stories', languageId: 'l1');

class _FakeApi implements RecordingApiRepository {
  @override
  Future<List<ServerRecording>> listRecordings(
    String projectId, {
    int offset = 0,
    int limit = 50,
    String? title,
    String? reviewFlag,
    bool anyReviewFlag = false,
    RecordingFilter filter = noRecordingFilter,
  }) async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not expected in test');
}

class _FakeLocal implements LocalRecordingRepository {
  @override
  Future<List<LocalRecording>> getAllRecordings(String projectId) async =>
      const [];

  @override
  Future<List<LocalRecording>> getPendingWebUploads() async => const [];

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

/// Counts refetches. Kept outside the notifier: a public field on a Notifier
/// trips `avoid_public_notifier_properties`.
var _fetchCalls = 0;

/// A settled list. The filter is not preset: the screen is expected to apply
/// the one it was opened with, and a preset would hide it failing to.
class _SettledListNotifier extends RecordingsListNotifier {
  _SettledListNotifier(this._initial);

  final RecordingsListState _initial;

  @override
  RecordingsListState build() => _initial;

  @override
  Future<void> fetchRecordings() async {
    _fetchCalls++;
  }
}

const _settledEmpty = RecordingsListState(isLoading: false, hasMore: false);

LocalRecordingEntity _entity(String id) => LocalRecordingEntity(
  id: id,
  projectId: 'p1',
  genreId: 'g1',
  title: 'Story $id',
  durationSeconds: 30,
  fileSizeBytes: 1024,
  format: 'm4a',
  localFilePath: '/tmp/$id.m4a',
  uploadStatus: 'uploaded',
  cleaningStatus: 'none',
  recordedAt: DateTime(2026, 1, 1),
  createdAt: DateTime(2026, 1, 1),
  retryCount: 0,
  uploadedBytes: 0,
);

List<Override> _overrides({bool online = false}) => [
  recordingApiRepositoryProvider.overrideWithValue(_FakeApi()),
  localRecordingRepositoryProvider.overrideWithValue(_FakeLocal()),
  projectNotifierProvider.overrideWith(_FakeProjectNotifier.new),
  genreNotifierProvider.overrideWith(_FakeGenreNotifier.new),
  syncNotifierProvider.overrideWith(() => _SyncNotifierAt(online: online)),
];

/// Pumps the list screen already opened on a pendency filter, over [listState].
Future<void> pumpList(
  WidgetTester tester, {
  required RecordingsListState listState,
  bool online = false,
  PendencyKind? flag = PendencyKind.classification,
  bool manager = false,
  Locale locale = const Locale('en'),
  double scale = 1.0,
  bool web = false,
}) async {
  await pumpAtTextScale(
    tester,
    locale: locale,
    scale: scale,
    overrides: [
      ..._overrides(online: online),
      roleNotifierProvider.overrideWith(() => _RoleAt(manager: manager)),
      isWebPlatformProvider.overrideWithValue(web),
      recordingsListNotifierProvider.overrideWith(
        () => _SettledListNotifier(listState),
      ),
    ],
    child: RecordingsListScreen(initialReviewFlag: flag),
  );
  await tester.pump();
  await tester.pump();
}

class _RoleAt extends RoleNotifier {
  _RoleAt({required bool manager}) : _manager = manager;

  final bool _manager;

  @override
  RoleState build() => const RoleState();

  @override
  bool canManageProject(String projectId) => _manager;
}

void main() {
  testWidgets('offline under a filter explains itself instead of claiming '
      'there are no recordings', (tester) async {
    await pumpList(tester, listState: _settledEmpty);

    expect(find.text(_l10n.recordings_offlineFilterTitle), findsOneWidget);
    expect(find.text(_l10n.recordings_noRecordings), findsNothing);
  });

  testWidgets('offline, the way out of «Falta algo» is «Tudo»', (tester) async {
    await pumpList(tester, listState: _settledEmpty);

    await tester.tap(find.widgetWithText(FilledButton, _l10n.filter_clearAll));
    await tester.pump();

    final list = ProviderScope.containerOf(
      tester.element(find.byType(RecordingsListScreen)),
    ).read(recordingsListNotifierProvider);
    expect(list.view, RecordingsView.all);
  });

  testWidgets('a fetch that failed under a filter is not reported as an '
      'empty project', (tester) async {
    // Online, with a 5xx or a timeout behind the empty list. Saying "no
    // recordings yet" here tells the user the work is finished seconds after
    // the project screen said three recordings still need details.
    await pumpList(
      tester,
      online: true,
      listState: _settledEmpty.copyWith(fetchFailed: true),
    );

    expect(find.text(_l10n.recordings_filterErrorTitle), findsOneWidget);
    expect(find.text(_l10n.recordings_noRecordings), findsNothing);
    // The connection is not the cause and must not be named as one.
    expect(find.text(_l10n.recordings_offlineFilterTitle), findsNothing);
  });

  testWidgets('offline is named as the cause only when it is the cause', (
    tester,
  ) async {
    await pumpList(tester, listState: _settledEmpty);

    expect(find.text(_l10n.recordings_filterErrorTitle), findsNothing);
  });

  testWidgets('the way out of a failed fetch is to ask again, not to give up '
      'the filter', (tester) async {
    await pumpList(
      tester,
      online: true,
      listState: _settledEmpty.copyWith(fetchFailed: true),
    );
    final before = _fetchCalls;

    await tester.tap(find.widgetWithText(FilledButton, _l10n.common_retry));
    await tester.pump();

    expect(_fetchCalls, greaterThan(before));
  });

  testWidgets('a sieve applied on this device is not blamed on the '
      'connection', (tester) async {
    // Offline and filtered, but the list is empty because of the search box,
    // not because the server could not be reached. Blaming connectivity for a
    // local filter sends the user to look for a signal they do not need.
    await pumpList(
      tester,
      listState: _settledEmpty.copyWith(
        recordings: [_entity('r1')],
        searchQuery: 'nothing matches this',
      ),
    );

    expect(find.text(_l10n.recordings_offlineFilterTitle), findsNothing);
    expect(find.text(_l10n.recordings_noRecordings), findsOneWidget);
  });

  testWidgets('the selector names each view, counts only what it knows, and '
      'a tap picks the view', (tester) async {
    await pumpList(
      tester,
      flag: null,
      listState: _settledEmpty.copyWith(view: RecordingsView.waiting),
    );
    final selector = tester.widget<AppSelector>(find.byType(AppSelector));

    expect(selector.labels, [
      _l10n.recordings_viewAll,
      _l10n.recordings_viewMissing,
      _l10n.recordings_viewWaiting,
    ]);
    expect(selector.selectedIndex, RecordingsView.waiting.index);

    await tester.tap(find.text(_l10n.recordings_viewMissing));
    await tester.pump();

    final list = ProviderScope.containerOf(
      tester.element(find.byType(RecordingsListScreen)),
    ).read(recordingsListNotifierProvider);
    expect(list.view, RecordingsView.missing);
  });

  testWidgets('the count line waits for the answer', (tester) async {
    await pumpList(
      tester,
      flag: null,
      listState: _settledEmpty.copyWith(
        recordings: [_entity('r1')],
        isRefreshing: true,
      ),
    );

    expect(find.text(_l10n.recordings_count(1)), findsNothing);
  });

  testWidgets('with nothing waiting the line says 0', (tester) async {
    await pumpList(
      tester,
      flag: null,
      locale: const Locale('pt'),
      listState: _settledEmpty.copyWith(view: RecordingsView.waiting),
    );

    expect(find.text('0 esperando envio'), findsOneWidget);
  });

  for (final manager in [false, true]) {
    testWidgets('«Tentar todos de novo» shows for a manager only '
        '(manager: $manager)', (tester) async {
      await pumpList(
        tester,
        flag: null,
        manager: manager,
        listState: _settledEmpty.copyWith(view: RecordingsView.waiting),
      );

      expect(
        find.text(_l10n.recordings_retryAll),
        manager ? findsOneWidget : findsNothing,
      );
    });
  }

  testWidgets('at large text the waiting line breaks no word', (tester) async {
    await pumpList(
      tester,
      flag: null,
      manager: true,
      locale: const Locale('pt'),
      scale: 2.0,
      listState: _settledEmpty.copyWith(
        view: RecordingsView.waiting,
        device: [
          for (final id in ['a', 'b', 'c'])
            _entity(id).copyWith(uploadStatus: 'local'),
        ],
      ),
    );

    final line = tester.renderObject<RenderParagraph>(
      find.text('3 esperando envio'),
    );
    final lineHeight = line.getFullHeightForCaret(
      const TextPosition(offset: 0),
    );
    expect((line.size.height / lineHeight).round(), lessThanOrEqualTo(2));
  });

  for (final web in [true, false]) {
    testWidgets('the selector has ${web ? 'two' : 'three'} views '
        '(web: $web)', (tester) async {
      await pumpList(tester, flag: null, web: web, listState: _settledEmpty);

      expect(tester.widget<AppSelector>(find.byType(AppSelector)).labels, [
        _l10n.recordings_viewAll,
        _l10n.recordings_viewMissing,
        if (!web) _l10n.recordings_viewWaiting,
      ]);
    });
  }

  group('the active-filter line', () {
    final everyFilter = _settledEmpty.copyWith(
      selectedGenreId: 'g1',
      selectedStorytellerId: 's1',
      selectedUserId: 'u1',
      onlyNeedsCleaning: true,
    );

    testWidgets('names each filter in order and reads as one control', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpList(tester, flag: null, listState: everyFilter);

      expect(
        find.text(
          '${_l10n.filters_sectionGenre} · ${_l10n.filters_sectionStoryteller}'
          ' · ${_l10n.filters_sectionUser} · ${_l10n.recordings_filterCleaning}',
        ),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(
          'Filter on: ${_l10n.filters_sectionGenre}, '
          '${_l10n.filters_sectionStoryteller}, ${_l10n.filters_sectionUser}, '
          '${_l10n.recordings_filterCleaning}. Change',
        ),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('the cleaning switch alone shows the line', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpList(
        tester,
        flag: null,
        listState: _settledEmpty.copyWith(onlyNeedsCleaning: true),
      );

      expect(
        find.bySemanticsLabel(
          'Filter on: ${_l10n.recordings_filterCleaning}. Change',
        ),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('a tap on the line opens «Filtrar»', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpList(tester, flag: null, listState: everyFilter);

      await tester.tap(find.bySemanticsLabel(RegExp('^Filter on: ')));
      await tester.pumpAndSettle();

      expect(find.byType(RecordingsFilterSheet), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('with no filter on there is no line', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpList(tester, flag: null, listState: _settledEmpty);

      expect(find.bySemanticsLabel(RegExp('^Filter on: ')), findsNothing);
      expect(find.text(_l10n.common_clear), findsNothing);
      semantics.dispose();
    });
  });

  group('the count under the list', () {
    final rows = _settledEmpty.copyWith(
      recordings: [_entity('r1'), _entity('r2')],
      allOnServer: 42,
    );

    testWidgets('under a filter it says how many of the project it shows', (
      tester,
    ) async {
      await pumpList(
        tester,
        flag: null,
        listState: rows.copyWith(selectedGenreId: 'g1'),
      );

      expect(find.text('2 of 42 recordings'), findsOneWidget);
    });

    testWidgets('with no filter it says the project\'s total', (tester) async {
      await pumpList(
        tester,
        flag: null,
        listState: rows.copyWith(hasMore: true),
      );

      expect(find.text('42 recordings'), findsOneWidget);
    });

    testWidgets('before the total arrives it says what is loaded, with a +', (
      tester,
    ) async {
      await pumpList(
        tester,
        flag: null,
        listState: rows.copyWith(
          selectedGenreId: 'g1',
          hasMore: true,
          clearAllOnServer: true,
        ),
      );

      expect(find.text('2+'), findsOneWidget);
    });
  });
}
