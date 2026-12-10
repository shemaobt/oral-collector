/// What the list itself has to say once a pendency filter is on (ENG-381).
///
/// Landing in a narrowed list with nothing on screen to say so is the worst
/// outcome of this feature: the user reads a short list as the whole project.
library;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/auth/auth_state.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/features/auth/data/providers/role_provider.dart';
import 'package:oral_collector/features/auth/domain/entities/user.dart';
import 'package:oral_collector/features/genre/domain/entities/genre.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_notifier.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_state.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_notifier.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_state.dart';
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/data/repositories/local_recording_repository.dart';
import 'package:oral_collector/features/recording/domain/entities/classification.dart';
import 'package:oral_collector/features/recording/domain/entities/local_recording_entity.dart';
import 'package:oral_collector/features/recording/domain/entities/pending_metadata_field.dart';
import 'package:oral_collector/features/recording/domain/entities/recording_filter.dart';
import 'package:oral_collector/features/recording/domain/entities/review_pendency.dart';
import 'package:oral_collector/features/recording/domain/entities/server_recording.dart';
import 'package:oral_collector/features/recording/domain/repositories/recording_api_repository.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/filter_storytellers.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recordings_list_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recordings_list_state.dart';
import 'package:oral_collector/features/recording/presentation/recordings_list_screen.dart';
import 'package:oral_collector/features/recording/presentation/widgets/filter_sheet.dart';
import 'package:oral_collector/features/storyteller/domain/entities/storyteller.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/recent_storytellers.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/l10n/app_localizations_en.dart';
import 'package:oral_collector/shared/widgets/app_button.dart';
import 'package:oral_collector/shared/widgets/app_filter_choice.dart';
import 'package:oral_collector/shared/widgets/app_selector.dart';
import 'package:oral_collector/shared/widgets/still_rows.dart';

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
    String? uploadStatus,
    bool anyReviewFlag = false,
    RecordingFilter filter = noRecordingFilter,
    String search = '',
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
  Future<LocalRecording?> getRecordingById(String id) async => null;

  @override
  Future<LocalRecording?> getRecordingByServerId(String id) async => null;

  @override
  Future<bool> deleteRecording(String id) async => false;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not expected in test');
}

class _FakeProjectNotifier extends ProjectNotifier {
  _FakeProjectNotifier([
    this._initial = const ProjectState(activeProject: _project),
  ]);

  final ProjectState _initial;

  @override
  ProjectState build() => _initial;

  @override
  Future<void> fetchProjects() async {
    state = state.copyWith(isLoading: true, clearError: true);
  }
}

class _FakeGenreNotifier extends GenreNotifier {
  _FakeGenreNotifier([this._genres = const []]);

  final List<Genre> _genres;

  @override
  GenreState build() => GenreState(genres: _genres);

  @override
  Future<void> fetchGenres() async {}
}

class _SyncNotifierAt extends SyncNotifier {
  _SyncNotifierAt({required bool online}) : _online = online;

  final bool _online;

  @override
  SyncState build() => SyncState(isOnline: _online, connectivityKnown: true);

  @override
  Future<void> processQueue() async {}
}

/// A settled list. The filter is not preset: the screen is expected to apply
/// the one it was opened with, and a preset would hide it failing to.
class _SettledListNotifier extends RecordingsListNotifier {
  _SettledListNotifier(this._initial);

  final RecordingsListState _initial;

  @override
  RecordingsListState build() => _initial;

  void show(RecordingsListState next) => state = next;

  @override
  Future<void> fetchRecordings() async => fetchCount++;
}

var fetchCount = 0;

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

List<Override> _overrides({
  bool online = false,
  ProjectState? projects,
  List<Genre> genres = const [],
}) => [
  recordingApiRepositoryProvider.overrideWithValue(_FakeApi()),
  localRecordingRepositoryProvider.overrideWithValue(_FakeLocal()),
  projectNotifierProvider.overrideWith(
    () => projects == null
        ? _FakeProjectNotifier()
        : _FakeProjectNotifier(projects),
  ),
  genreNotifierProvider.overrideWith(() => _FakeGenreNotifier(genres)),
  syncNotifierProvider.overrideWith(() => _SyncNotifierAt(online: online)),
];

/// Pumps the list screen already opened on a pendency filter, over [listState].
Future<void> pumpList(
  WidgetTester tester, {
  required RecordingsListState? listState,
  bool online = false,
  PendencyKind? flag = PendencyKind.classification,
  bool manager = false,
  Locale locale = const Locale('en'),
  double scale = 1.0,
  bool web = false,
  Size size = kPhoneSize,
  List<Override> extra = const [],
  ProjectState? projects,
  List<Genre> genres = const [],
}) async {
  await pumpAtTextScale(
    tester,
    size: size,
    locale: locale,
    scale: scale,
    overrides: [
      ..._overrides(online: online, projects: projects, genres: genres),
      roleNotifierProvider.overrideWith(() => _RoleAt(manager: manager)),
      isWebPlatformProvider.overrideWithValue(web),
      if (listState != null)
        recordingsListNotifierProvider.overrideWith(
          () => _SettledListNotifier(listState),
        ),
      ...extra,
    ],
    child: RecordingsListScreen(initialReviewFlag: flag),
  );
  await tester.pump();
  await tester.pump();
}

class _SignedIn extends AuthNotifier {
  @override
  AuthState build() => const AuthState(
    currentUser: User(id: 'u1', email: 'u1@x.org', isPlatformAdmin: false),
  );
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
  group('the «Precisa de você» block in «Tudo»', () {
    RecordingsListState settled(List<LocalRecordingEntity> recordings) =>
        _settledEmpty.copyWith(recordings: recordings, device: recordings);

    LocalRecordingEntity stopped(String id) =>
        _entity(id).copyWith(uploadStatus: 'failed_conflict');

    Future<void> openAll(
      WidgetTester tester,
      List<LocalRecordingEntity> recordings, {
      bool manager = true,
    }) => pumpList(
      tester,
      flag: null,
      online: true,
      manager: manager,
      listState: settled(recordings),
      extra: [authNotifierProvider.overrideWith(_SignedIn.new)],
    );

    testWidgets('names each stopped recording with its reason and button, '
        'and lists it only there', (tester) async {
      await openAll(tester, [stopped('r1'), stopped('r2'), _entity('r3')]);

      expect(find.text(_l10n.sendState_needsYou), findsOneWidget);
      expect(find.text(_l10n.recording_needNameTaken), findsNWidgets(2));
      expect(find.text(_l10n.recording_needRename), findsNWidgets(2));
      expect(find.text('Story r1'), findsOneWidget);
      expect(find.text('Story r2'), findsOneWidget);
      expect(find.text('Story r3'), findsOneWidget);
    });

    testWidgets('is absent for three takes parked for a description nobody '
        'wrote', (tester) async {
      await openAll(tester, [
        for (final id in ['r1', 'r2', 'r3'])
          _entity(id).copyWith(uploadStatus: 'failed_description'),
      ]);

      expect(find.text(_l10n.sendState_needsYou), findsNothing);
      expect(find.text('Story r1'), findsOneWidget);
    });

    testWidgets('is absent when nothing needs the person', (tester) async {
      await openAll(tester, [_entity('r1')]);

      expect(find.text(_l10n.sendState_needsYou), findsNothing);
    });

    testWidgets('switches the button off for a person who may not edit', (
      tester,
    ) async {
      await openAll(tester, [stopped('r1')], manager: false);

      final button = tester.widget<AppButton>(
        find.widgetWithText(AppButton, _l10n.recording_needRename),
      );
      expect(button.onPressed, isNull);
    });

    testWidgets('the button runs the page\'s action from the list', (
      tester,
    ) async {
      await openAll(tester, [stopped('r1')]);

      await tester.tap(find.text(_l10n.recording_needRename));
      await tester.pumpAndSettle();

      expect(find.text(_l10n.recording_editDetails), findsOneWidget);
    });

    testWidgets('holds a recording whose details were refused, with «Editar de '
        'novo» off even for a manager', (tester) async {
      await openAll(tester, [
        _entity(
          'r1',
        ).copyWith(metadataSyncStatus: MetadataSyncStatus.failedForbidden),
      ]);

      final button = tester.widget<AppButton>(
        find.widgetWithText(AppButton, _l10n.recording_needEditAgain),
      );
      expect(button.onPressed, isNull);
    });

    testWidgets('is absent in «Falta algo» and «Esperando»', (tester) async {
      for (final view in [RecordingsView.missing, RecordingsView.waiting]) {
        await pumpList(
          tester,
          flag: null,
          online: true,
          listState: settled([stopped('r1')]).copyWith(view: view),
        );

        expect(find.text(_l10n.sendState_needsYou), findsNothing);
      }
    });
  });

  group('on a wide web window', () {
    Future<double> importRight(WidgetTester tester, double width) async {
      await pumpList(
        tester,
        flag: null,
        web: true,
        size: Size(width, 900),
        listState: const RecordingsListState(),
      );
      return tester.getTopRight(find.text(_l10n.recordings_import)).dx;
    }

    testWidgets('the page grows to 1100 px and sits centred', (tester) async {
      final right = await importRight(tester, 1920);

      final left = tester.getTopLeft(find.text(_l10n.recordings_title)).dx;
      expect(left - 28, 1920 - right - 26);
      expect(right + 14 - left, 1100);
    });

    testWidgets('below 1140 px nothing is held in', (tester) async {
      final right = await importRight(tester, 1048);

      expect(right, 1048 - 26);
    });
  });

  group('with no active project', () {
    Future<void> openWithout(
      WidgetTester tester,
      ProjectState projects, {
      bool online = true,
    }) => pumpList(
      tester,
      flag: null,
      online: online,
      projects: projects,
      listState: _settledEmpty,
    );

    for (final (name, projects, online) in [
      (
        'the fetch failed',
        const ProjectState(cacheRead: true, error: 'down'),
        true,
      ),
      ('there is no internet', const ProjectState(cacheRead: true), false),
    ]) {
      testWidgets('when $name it says the project did not load, and «Tentar '
          'de novo» asks again', (tester) async {
        await openWithout(tester, projects, online: online);

        expect(find.text(_l10n.home_loadFailed), findsOneWidget);
        expect(find.text(_l10n.recordings_selectProject), findsNothing);

        await tester.tap(find.text(_l10n.common_retry));
        await tester.pump();

        expect(find.byType(StillRows), findsOneWidget);
        expect(find.text(_l10n.home_loadFailed), findsNothing);
        expect(find.text(_l10n.recordings_selectProject), findsNothing);
      });
    }

    testWidgets('a person in no project is told so', (tester) async {
      await openWithout(
        tester,
        ProjectState(cacheRead: true, lastFetched: DateTime(2026)),
      );

      expect(find.text(_l10n.recordings_selectProject), findsOneWidget);
      expect(find.text(_l10n.home_loadFailed), findsNothing);
    });
  });

  group('the empty list', () {
    Future<void> openEmpty(
      WidgetTester tester,
      RecordingsListState state, {
      bool online = true,
    }) => pumpList(tester, flag: null, online: online, listState: state);

    Future<void> reload(WidgetTester tester) async {
      final notifier =
          ProviderScope.containerOf(
                tester.element(find.byType(RecordingsListScreen)),
              ).read(recordingsListNotifierProvider.notifier)
              as _SettledListNotifier;
      notifier.show(const RecordingsListState());
      await tester.pump();
    }

    testWidgets('a project with recordings keeps search and selector while '
        'the list reloads', (tester) async {
      await openEmpty(
        tester,
        _settledEmpty.copyWith(recordings: [_entity('r1')]),
      );
      expect(find.byType(AppSelector), findsOneWidget);

      await reload(tester);

      expect(find.byType(AppSelector), findsOneWidget);
    });

    testWidgets('an empty project keeps them hidden while the list reloads', (
      tester,
    ) async {
      await openEmpty(tester, _settledEmpty);

      await reload(tester);

      expect(find.byType(AppSelector), findsNothing);
    });

    for (final (web, width) in const [(false, 390.0), (true, 1000.0)]) {
      testWidgets('an empty project is centred on a ${width.toInt()} dp screen '
          '(web: $web)', (tester) async {
        await pumpList(
          tester,
          flag: null,
          online: true,
          web: web,
          size: Size(width, 844),
          listState: _settledEmpty,
        );

        expect(
          tester.getCenter(find.text(_l10n.recordings_noRecordings)).dx,
          closeTo(width / 2, 1),
        );
      });
    }

    testWidgets('a project with no recordings offers «Gravar», no search', (
      tester,
    ) async {
      await openEmpty(tester, _settledEmpty);

      expect(find.text(_l10n.nav_record), findsOneWidget);
      expect(find.byType(AppSelector), findsNothing);
    });

    for (final web in [false, true]) {
      for (final (name, narrowed) in [
        ('search', _settledEmpty.copyWith(searchQuery: 'xyz')),
        ('filter', _settledEmpty.copyWith(selectedGenreId: 'g2')),
        if (!web)
          ('view', _settledEmpty.copyWith(view: RecordingsView.waiting)),
      ]) {
        testWidgets('a $name that finds nothing says so, with no microphone '
            'hint (web: $web)', (tester) async {
          await pumpList(
            tester,
            flag: null,
            online: true,
            web: web,
            size: web ? const Size(1000, 844) : kPhoneSize,
            listState: narrowed.copyWith(recordings: [_entity('r1')]),
          );

          expect(find.text(_l10n.recordings_count(0)), findsOneWidget);
          expect(find.text(_l10n.recordings_noRecordings), findsNothing);
          expect(
            find.text(_l10n.recordings_noRecordingsSubtitle),
            findsNothing,
          );
          expect(find.text(_l10n.nav_record), findsNothing);
          expect(
            find.text(_l10n.common_clear),
            name == 'filter' ? findsOneWidget : findsNothing,
          );
        });
      }
    }

    testWidgets('offline, an empty answer offers no «Gravar» and keeps the '
        'selector', (tester) async {
      await openEmpty(tester, _settledEmpty, online: false);

      expect(find.text(_l10n.nav_record), findsNothing);
      expect(find.byType(AppSelector), findsOneWidget);
    });

    for (final (name, online, failed, said) in [
      ('a failed read', true, true, _l10n.home_loadFailed),
      ('no internet', false, false, _l10n.home_offline),
    ]) {
      testWidgets('$name with nothing held says it could not read, never '
          '«no recordings», and «Try again» reads again', (tester) async {
        await openEmpty(
          tester,
          _settledEmpty.copyWith(fetchFailed: failed),
          online: online,
        );

        expect(find.text(said), findsOneWidget);
        expect(find.text(_l10n.recordings_noRecordings), findsNothing);
        expect(find.text(_l10n.recordings_noRecordingsSubtitle), findsNothing);

        final before = fetchCount;
        await tester.tap(find.text(_l10n.common_retry));
        expect(fetchCount, before + 1);
      });
    }

    testWidgets('a failed read with rows held shows the rows', (tester) async {
      await openEmpty(
        tester,
        _settledEmpty.copyWith(fetchFailed: true, recordings: [_entity('r1')]),
      );

      expect(find.text('Story r1'), findsOneWidget);
      expect(find.text(_l10n.home_loadFailed), findsNothing);
    });

    for (final online in [true, false]) {
      testWidgets('a search that finds nothing among held rows says 0, not '
          'that the read failed (online: $online)', (tester) async {
        await openEmpty(
          tester,
          _settledEmpty.copyWith(
            fetchFailed: online ? true : false,
            searchQuery: 'xyz',
            recordings: [_entity('r1')],
          ),
          online: online,
        );

        expect(find.text(_l10n.recordings_count(0)), findsOneWidget);
        expect(find.text(_l10n.home_loadFailed), findsNothing);
        expect(find.text(_l10n.home_offline), findsNothing);
      });
    }

    testWidgets('«Waiting» with nothing held and no answer keeps its own '
        'empty line, not the not-loaded block', (tester) async {
      await openEmpty(
        tester,
        _settledEmpty.copyWith(fetchFailed: true, view: RecordingsView.waiting),
      );

      expect(find.text(_l10n.home_loadFailed), findsNothing);
    });

    testWidgets('a failed fetch offers no «Gravar» and keeps the selector', (
      tester,
    ) async {
      await openEmpty(tester, _settledEmpty.copyWith(fetchFailed: true));

      expect(find.text(_l10n.nav_record), findsNothing);
      expect(find.byType(AppSelector), findsOneWidget);
    });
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

  testWidgets('with nothing waiting there is no count line and no retry', (
    tester,
  ) async {
    await pumpList(
      tester,
      flag: null,
      manager: true,
      locale: const Locale('pt'),
      listState: _settledEmpty.copyWith(view: RecordingsView.waiting),
    );

    expect(find.text('0 esperando envio'), findsNothing);
    expect(find.text('Tentar todos de novo'), findsNothing);
  });

  for (final manager in [false, true]) {
    testWidgets('«Tentar todos de novo» shows for a manager only '
        '(manager: $manager)', (tester) async {
      await pumpList(
        tester,
        flag: null,
        manager: manager,
        listState: _settledEmpty.copyWith(
          view: RecordingsView.waiting,
          device: [_entity('a').copyWith(uploadStatus: 'local')],
        ),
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
      await pumpList(
        tester,
        flag: null,
        web: web,
        listState: _settledEmpty.copyWith(recordings: [_entity('r1')]),
      );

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

    testWidgets(
      'names a genre by its short name, on the line and in «Filtrar»',
      (tester) async {
        await pumpList(
          tester,
          flag: null,
          locale: const Locale('pt'),
          genres: const [Genre(id: 'g1', name: 'Poetic / Song')],
          listState: _settledEmpty.copyWith(selectedGenreId: 'g1'),
        );
        expect(find.text('Poético'), findsOneWidget);

        await tester.tap(find.text('Poético'));
        await tester.pumpAndSettle();

        expect(find.text('Subcategoria de Poético'), findsOneWidget);
      },
    );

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

  group('«Falta algo»', () {
    final onDevice = _entity('d1').copyWith(uploadStatus: 'local');
    final fromServer = _entity(
      's1',
    ).copyWith(serverId: 'srv-1', serverUploadStatus: 'uploaded');
    final missingLine = _l10n.recordings_missingLine(
      [
        _l10n.recordings_missingRegister,
        _l10n.recordings_missingStoryteller,
        _l10n.recordings_missingDescription,
      ].join(', '),
    );

    for (final missingView in [true, false]) {
      testWidgets('the row names what is missing only in «Falta algo» '
          '(missing view: $missingView)', (tester) async {
        await pumpList(
          tester,
          online: true,
          flag: missingView ? PendencyKind.classification : null,
          listState: _settledEmpty.copyWith(recordings: [onDevice]),
        );

        expect(
          find.text(missingLine),
          missingView ? findsOneWidget : findsNothing,
        );
      });
    }

    testWidgets('a take parked for a description nobody wrote names it, and a '
        'missing genre in the same row', (tester) async {
      final parked = onDevice.copyWith(uploadStatus: 'failed_description');
      await pumpList(
        tester,
        online: true,
        listState: _settledEmpty.copyWith(
          recordings: [
            parked,
            parked.copyWith(id: 'd2', genreId: kUnclassifiedGenreId),
          ],
        ),
      );

      expect(find.text(missingLine), findsOneWidget);
      expect(
        find.text(
          _l10n.recordings_missingLine(
            [
              _l10n.recordings_missingGenre,
              _l10n.recordings_missingRegister,
              _l10n.recordings_missingStoryteller,
              _l10n.recordings_missingDescription,
            ].join(', '),
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('offline with only this device\'s rows, the list says the rest '
        'needs internet', (tester) async {
      await pumpList(
        tester,
        listState: _settledEmpty.copyWith(recordings: [onDevice]),
      );

      expect(find.text(_l10n.recordings_missingRest), findsOneWidget);
    });

    testWidgets('offline with the server\'s rows on screen, nothing is said '
        'to be left out', (tester) async {
      await pumpList(
        tester,
        listState: _settledEmpty.copyWith(recordings: [onDevice, fromServer]),
      );

      expect(find.text(_l10n.recordings_missingRest), findsNothing);
    });

    testWidgets('after a failed answer with this device\'s rows, the list says '
        'the rest could not be seen', (tester) async {
      await pumpList(
        tester,
        online: true,
        listState: _settledEmpty.copyWith(
          recordings: [onDevice],
          fetchFailed: true,
        ),
      );

      expect(find.text(_l10n.recordings_missingFailedRest), findsOneWidget);
      expect(find.text(_l10n.recordings_missingRest), findsNothing);
    });
  });

  group('the storytellers «Filtrar» offers', () {
    const three = ['Dona Iraci', 'Seu Antônio', 'Seu Joaquim'];

    Future<(ProviderContainer, _SwitchingProject)> openList(
      WidgetTester tester, {
      bool web = true,
      List<Override> extra = const [],
    }) async {
      final project = _SwitchingProject();
      await pumpList(
        tester,
        flag: null,
        online: true,
        web: web,
        size: const Size(1280, 900),
        listState: null,
        extra: [
          recordingApiRepositoryProvider.overrideWithValue(_ToldApi()),
          projectNotifierProvider.overrideWith(() => project),
          metadataOutboxProvider.overrideWith((_) => const Stream.empty()),
          unsettledUploadsProvider.overrideWith((_) => const Stream.empty()),
          ...extra,
        ],
      );
      await tester.pumpAndSettle();
      final screen = tester.element(find.byType(RecordingsListScreen));
      return (ProviderScope.containerOf(screen), project);
    }

    Future<List<AppFilterChoice>> chips(
      WidgetTester tester, [
      Finder? button,
    ]) async {
      await tester.tap(button ?? find.text(_l10n.filters_sheetTitle));
      await tester.pumpAndSettle();
      final all = find.descendant(
        of: find.byType(RecordingsFilterSheet),
        matching: find.byType(AppFilterChoice),
      );
      return [...tester.widgetList<AppFilterChoice>(all)];
    }

    RecordingsListNotifier list(ProviderContainer c) =>
        c.read(recordingsListNotifierProvider.notifier);

    List<String> names(ProviderContainer c) => [
      for (final s in c.read(filterStorytellersProvider)) s.name,
    ];

    for (final (what, teller, genre) in [
      ('nothing', null, null),
      ('a storyteller', 'Dona Iraci', null),
      ('a genre', null, 'g2'),
    ]) {
      testWidgets('in the browser, three, each once, with $what chosen', (
        tester,
      ) async {
        final (container, _) = await openList(tester);
        await list(container).applyFilter((
          genreId: genre,
          subcategoryId: null,
          storytellerId: teller,
          userId: null,
          onlyNeedsCleaning: false,
        ));
        await tester.pumpAndSettle();
        final offered = await chips(tester);

        expect(offered.map((c) => c.label), [
          _l10n.filters_anyStoryteller,
          ...three,
        ]);
        expect(offered.where((c) => c.chosen).map((c) => c.label), [
          teller ?? _l10n.filters_anyStoryteller,
        ]);
        expect(find.text(_l10n.filters_searchOtherStoryteller), findsOneWidget);
      });
    }

    testWidgets('on the phone, those recorded on the device', (tester) async {
      final natalina = Storyteller(
        id: 's9',
        projectId: 'p1',
        name: 'Dona Natalina',
        sex: StorytellerSex.unknown,
        externalAcceptanceConfirmed: true,
        createdAt: DateTime(2026),
      );
      await openList(
        tester,
        web: false,
        extra: [
          recentStorytellersProvider.overrideWith((_) async => [natalina]),
        ],
      );

      final button = find.bySemanticsLabel(_l10n.recordings_filterIdle);
      expect((await chips(tester, button)).map((c) => c.label), [
        _l10n.filters_anyStoryteller,
        'Dona Natalina',
      ]);
    });

    testWidgets('stay the same under a search', (tester) async {
      final (container, _) = await openList(tester);
      list(container).setSearchQuery('natalina');
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      expect(names(container), three);
    });

    testWidgets('leave out who told only a deleted recording', (tester) async {
      final (container, _) = await openList(tester);
      final rows = container.read(recordingsListNotifierProvider).recordings;
      for (final r in rows.where((r) => r.storytellerId == 'Dona Iraci')) {
        await list(container).deleteRecording(r);
      }

      expect(names(container), ['Seu Antônio', 'Seu Joaquim', 'Dona Teresa']);
    });

    testWidgets('are the narrowed list\'s in a project never read whole', (
      tester,
    ) async {
      final (container, project) = await openList(tester);
      await list(container).setGenreFilter('g2');
      project.open('p2');
      await tester.pumpAndSettle();

      expect(names(container), ['Dona Teresa']);
    });
  });
}

class _SwitchingProject extends _FakeProjectNotifier {
  void open(String id) => state = ProjectState(
    activeProject: Project(id: id, name: id, languageId: 'l1'),
  );
}

class _ToldApi extends _FakeApi {
  @override
  Future<void> deleteRecording(String serverId) async {}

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
  }) async => [
    for (final (teller, genre, day) in [
      ('Dona Iraci', 'g1', 9),
      (null, 'g1', 8),
      ('Seu Antônio', 'g1', 7),
      ('Dona Iraci', 'g1', 6),
      ('Seu Joaquim', 'g1', 5),
      ('Dona Teresa', 'g2', 1),
    ])
      if ((filter.storytellerId ?? teller) == teller &&
          (filter.genreId ?? genre) == genre &&
          (teller ?? '').toLowerCase().contains(search))
        ServerRecording(
          id: '$projectId-$day',
          projectId: projectId,
          genreId: genre,
          storytellerId: teller,
          storytellerName: teller,
          durationSeconds: 30,
          fileSizeBytes: 1,
          format: 'm4a',
          uploadStatus: 'uploaded',
          cleaningStatus: 'none',
          recordedAt: DateTime(2026, 1, day),
        ),
  ];
}
