import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/errors/app_exception.dart';
import 'package:oral_collector/core/network/authenticated_client.dart';
import 'package:oral_collector/core/observability/error_reporter.dart';
import 'package:oral_collector/core/router/app_router.dart';
import 'package:oral_collector/core/theme/app_colors.dart';
import 'package:oral_collector/features/auth/data/providers/role_provider.dart';
import 'package:oral_collector/features/home/presentation/notifiers/home_notifier.dart';
import 'package:oral_collector/features/home/presentation/notifiers/home_state.dart';
import 'package:oral_collector/features/project/data/providers.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/project/domain/repositories/project_repository.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_notifier.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_state.dart';
import 'package:oral_collector/features/project/presentation/project_settings_screen.dart';
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/data/repositories/local_recording_repository.dart';
import 'package:oral_collector/features/recording/domain/entities/pending_metadata_field.dart';
import 'package:oral_collector/features/recording/domain/entities/recording_filter.dart';
import 'package:oral_collector/features/recording/domain/entities/server_recording.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recordings_list_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recordings_list_state.dart';
import 'package:oral_collector/features/recording/presentation/recordings_list_screen.dart';
import 'package:oral_collector/features/storyteller/data/providers.dart';
import 'package:oral_collector/features/storyteller/data/repositories/local_storyteller_repository.dart';
import 'package:oral_collector/features/storyteller/data/repositories/storyteller_api_repository_impl.dart';
import 'package:oral_collector/features/storyteller/domain/entities/storyteller.dart';
import 'package:oral_collector/features/storyteller/domain/repositories/storyteller_repository.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/project_storytellers_notifier.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/project_storytellers_state.dart';
import 'package:oral_collector/features/storyteller/presentation/storyteller_form.dart';
import 'package:oral_collector/features/storyteller/presentation/storyteller_form_screen.dart';
import 'package:oral_collector/features/storyteller/presentation/storytellers_list_screen.dart';
import 'package:oral_collector/features/sync/data/pending_metadata_request.dart';
import 'package:oral_collector/l10n/app_localizations_en.dart';
import 'package:oral_collector/shared/utils/error_helpers.dart';
import 'package:oral_collector/shared/widgets/app_field.dart';
import 'package:oral_collector/shared/widgets/app_window.dart';

import '../../../support/notice_fill.dart';
import '../../../support/router_app.dart';

const _consent =
    'I confirm that the person agreed to be recorded, with a signed form or '
    'consent spoken and recorded.';

class _EmptyServer implements StorytellerRepository {
  @override
  Future<List<Storyteller>> listByProject(String projectId) async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not expected in test');
}

class _Server extends _EmptyServer {
  _Server(this.held);

  final List<Storyteller> held;
  final asked = <String>[];
  Completer<void>? answer;

  @override
  Future<List<Storyteller>> listByProject(String projectId) async => [...held];

  @override
  Future<void> delete(String storytellerId) async {
    asked.add(storytellerId);
    await answer?.future;
    held.removeWhere((s) => s.id == storytellerId);
  }
}

final _iraci = _iraciAs('s1');

Storyteller _iraciAs(String id) => Storyteller(
  id: id,
  projectId: 'p1',
  name: 'Dona Iraci',
  sex: StorytellerSex.female,
  externalAcceptanceConfirmed: true,
  createdAt: DateTime(2026),
  createdByUserId: 'u1',
);

late LocalRecordingRepository _recordings;

Future<List<LocalRecording>> _seedRecordings(List<String> storytellers) async {
  for (final (i, storyteller) in storytellers.indexed) {
    for (final (id, status) in [('waiting', 'local'), ('sent', 'uploaded')]) {
      await _recordings.insertRecording(
        LocalRecordingsCompanion.insert(
          id: '$id$i',
          projectId: 'p1',
          genreId: 'g1',
          format: const Value('m4a'),
          localFilePath: '/$id$i.m4a',
          uploadStatus: Value(status),
          storytellerId: Value(storyteller),
          recordedAt: DateTime(2026),
        ),
      );
    }
  }
  await _recordings.markMetadataPending('sent0', {
    PendingMetadataField.storyteller,
  }, editedBy: 'u1');
  return _rows(storytellers.length);
}

Future<List<LocalRecording>> _rows(int pairs) async => [
  for (var i = 0; i < pairs; i++)
    for (final id in ['waiting$i', 'sent$i'])
      (await _recordings.getRecordingById(id))!,
];

List<LocalRecording> _withNobody(List<LocalRecording> rows) => [
  for (final row in rows) row.copyWith(storytellerId: const Value(null)),
];

Future<(LocalStorytellerRepository, ProviderContainer)> _openEdit(
  WidgetTester tester,
  StorytellerRepository server, {
  String syncStatus = 'synced',
  Storyteller? held,
}) async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  addTearDown(db.close);
  final phone = LocalStorytellerRepository(db);
  _recordings = LocalRecordingRepository(db);
  await phone.insertLocal(held ?? _iraci, syncStatus: syncStatus);
  final app = await pumpApp(
    tester,
    at: '/project/p1/storytellers',
    overrides: [
      localStorytellerRepositoryProvider.overrideWithValue(phone),
      storytellerApiRepositoryProvider.overrideWithValue(server),
      localRecordingRepositoryProvider.overrideWithValue(_recordings),
    ],
  );
  await _tap(tester, 'Dona Iraci');
  return (phone, app);
}

List<String> _listed(ProviderContainer app) => [
  for (final s in app.read(projectStorytellersNotifierProvider).storytellers)
    s.id,
];

const _other = Project(id: 'p2', name: 'Elsewhere', languageId: 'l1');
const _door = 'Recordings of Dona Iraci';

final _asked = <(String, RecordingFilter, String)>[];

class _AskedApi extends FakeApi {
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
    _asked.add((projectId, filter, search));
    return [serverRecording];
  }
}

class _Projects extends FakeProjectNotifier {
  _Projects(this._active, this._failure);

  final Project _active;
  final Exception? _failure;

  @override
  ProjectState build() =>
      ProjectState(projects: const [project, _other], activeProject: _active);

  @override
  Future<void> setActiveProject(Project next) async {
    if (_failure case final failure?) throw failure;
    state = state.copyWith(activeProject: next);
  }
}

Future<ProviderContainer> _openDoorPage(
  WidgetTester tester, {
  String id = 's1',
  int? count = 14,
  Project active = project,
  Exception? failure,
  String? at,
}) async {
  _asked.clear();
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  addTearDown(db.close);
  final phone = LocalStorytellerRepository(db);
  final unsent = id.startsWith(localStorytellerIdPrefix);
  if (unsent) await phone.insertLocal(_iraciAs(id));
  final app = await pumpApp(
    tester,
    at: at ?? '/project/p1/storytellers',
    overrides: [
      localStorytellerRepositoryProvider.overrideWithValue(phone),
      storytellerApiRepositoryProvider.overrideWithValue(
        _Server([if (!unsent) _iraciAs(id).copyWith(recordingCount: count)]),
      ),
      recordingApiRepositoryProvider.overrideWithValue(_AskedApi()),
      projectNotifierProvider.overrideWith(() => _Projects(active, failure)),
      homeNotifierProvider.overrideWith(_QuietHome.new),
    ],
  );
  if (at == null) await _tap(tester, 'Dona Iraci');
  return app;
}

class _QuietHome extends HomeNotifier {
  @override
  HomeState build() => const HomeState();

  @override
  Future<void> refreshAll() async {}
}

class _Storage extends Mock implements FlutterSecureStorage {}

const _listedIraci =
    '{"id": "s1", "project_id": "p1", "name": "Dona Iraci", "sex": "female", '
    '"created_by_user_id": "u1", "created_at": "2026-01-01T00:00:00Z"}';

StorytellerRepository _serverThatNoLongerHolds({
  String listed = _listedIraci,
}) => _serverOver(
  (request) async => request.method == 'GET'
      ? http.Response('[$listed]', 200)
      : http.Response('{"detail": "Storyteller not found"}', 404),
);

StorytellerRepository _serverOver(MockClientHandler handler) {
  final storage = _Storage();
  when(
    () => storage.read(key: any(named: 'key')),
  ).thenAnswer((_) async => 'token');
  return StorytellerApiRepositoryImpl(
    client: AuthenticatedClient(client: MockClient(handler), storage: storage),
    reporter: const NoopErrorReporter(),
  );
}

class _FullPhone extends LocalStorytellerRepository {
  _FullPhone(super.db);

  @override
  Future<void> insertLocal(
    Storyteller storyteller, {
    String syncStatus = 'local',
  }) async => throw Exception('disk full');
}

class _Offline extends ProjectStorytellersNotifier {
  _Offline(this._answer, this._updates);

  final Completer<void> _answer;
  final List<String> _updates;

  @override
  ProjectStorytellersState build() => ProjectStorytellersState(
    projectId: 'p1',
    storytellers: [
      Storyteller(
        id: 's1',
        projectId: 'p1',
        name: 'Ana Mbala',
        sex: StorytellerSex.female,
        externalAcceptanceConfirmed: true,
        createdAt: DateTime(2026),
      ),
    ],
  );

  @override
  Future<Storyteller?> update(
    String id, {
    String? name,
    StorytellerSex? sex,
    int? age,
    bool clearAge = false,
    String? location,
    String? dialect,
  }) async {
    _updates.add(id);
    await _answer.future;
    state = state.copyWith(error: const NetworkException());
    return null;
  }
}

Future<LocalStorytellerRepository> _openForm(
  WidgetTester tester, {
  LocalStorytellerRepository Function(AppDatabase) store =
      LocalStorytellerRepository.new,
  StorytellerRepository? server,
  bool web = false,
}) async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  addTearDown(db.close);
  final phone = store(db);
  await pumpApp(
    tester,
    at: '/project/p1/storytellers/new',
    overrides: [
      localStorytellerRepositoryProvider.overrideWithValue(phone),
      storytellerApiRepositoryProvider.overrideWithValue(
        server ?? _EmptyServer(),
      ),
      isWebPlatformProvider.overrideWithValue(web),
    ],
  );
  return phone;
}

class _SilentProjects implements ProjectRepository {
  @override
  Future<Never> getProject(String id) => Completer<Never>().future;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not expected in test');
}

Future<(LocalStorytellerRepository, ProviderContainer)> _openPage(
  WidgetTester tester, {
  StorytellerRepository? server,
  bool web = false,
  List<Override> overrides = const [],
}) async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  addTearDown(db.close);
  final phone = LocalStorytellerRepository(db);
  _recordings = LocalRecordingRepository(db);
  final app = await pumpApp(
    tester,
    at: '/project/p1/settings',
    size: const Size(1280, 998),
    settled: false,
    overrides: [
      localStorytellerRepositoryProvider.overrideWithValue(phone),
      storytellerApiRepositoryProvider.overrideWithValue(
        server ?? _EmptyServer(),
      ),
      localRecordingRepositoryProvider.overrideWithValue(_recordings),
      isWebPlatformProvider.overrideWithValue(web),
      canManageProjectProvider('p1').overrideWithValue(true),
      projectRepositoryProvider.overrideWithValue(_SilentProjects()),
      ...overrides,
    ],
  );
  await _frames(tester);
  return (phone, app);
}

Future<void> _frames(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _press(WidgetTester tester, Finder target) async {
  await tester.tap(target);
  await _frames(tester);
}

Finder _inWindow(Finder target) =>
    find.descendant(of: find.byType(AppWindow), matching: target);

String _address(ProviderContainer app) =>
    app.read(routerProvider).routerDelegate.currentConfiguration.uri.toString();

Future<void> _fillNew(WidgetTester tester) async {
  await _press(tester, find.text('New storyteller'));
  expect(tester.testTextInput.hasAnyClients, isTrue);
  await tester.enterText(_inWindow(find.byType(AppField)).first, 'Beto Nzinga');
  await _press(tester, find.text('Female'));
  await _press(tester, find.text(_consent));
  await _press(tester, find.text('Save'));
}

Finder get _name => find.byType(AppField).at(0);
Finder get _age => find.byType(AppField).at(1);

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await settle(tester);
}

void main() {
  for (final active in [project, _other]) {
    testWidgets('the door, with ${active.id} active, opens the list of the '
        'storyteller\'s project narrowed to them alone', (tester) async {
      final app = await _openDoorPage(tester, active: active);
      final list = app.read(recordingsListNotifierProvider.notifier);
      await list.setUserFilter('u9');
      await list.setView(RecordingsView.missing);
      list.setSearchQuery('river');
      await settle(tester);
      _asked.clear();

      await _tap(tester, _door);

      const onlyIraci = (
        genreId: null,
        subcategoryId: null,
        storytellerId: 's1',
        userId: null,
        onlyNeedsCleaning: false,
      );
      expect(app.read(projectNotifierProvider).activeProject?.id, 'p1');
      expect(find.byType(RecordingsListScreen), findsOneWidget);
      expect(app.read(recordingsListNotifierProvider).filter, onlyIraci);
      expect(_asked.last, ('p1', onlyIraci, ''));
      expect(app.read(recordingsListNotifierProvider).view, RecordingsView.all);
      expect(_asked.every((a) => a.$1 == 'p1'), isTrue);
    });
  }

  testWidgets('a switch that fails opens no list and says so', (tester) async {
    final failure = Exception('prefs unavailable');
    final app = await _openDoorPage(tester, active: _other, failure: failure);

    await tester.tap(find.text(_door));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(
      noticeFill(tester, friendlyErrorFor(failure, AppLocalizationsEn())),
      AppColors.light.error,
    );
    expect(find.byType(RecordingsListScreen), findsNothing);
    expect(find.byType(StorytellerFormScreen), findsOneWidget);
    expect(app.read(projectNotifierProvider).activeProject?.id, 'p2');
    expect(app.read(recordingsListNotifierProvider).filter, noRecordingFilter);
    await settle(tester);
  });

  testWidgets('back from the list shows her page, and her close still reaches '
      'the storytellers', (tester) async {
    await _openDoorPage(tester);
    await _tap(tester, _door);

    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.byType(StorytellerFormScreen), findsOneWidget);
    expect(find.text(_door), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Close'));
    await settle(tester);
    expect(find.byType(StorytellersListScreen), findsOneWidget);
    expect(find.byType(StorytellerFormScreen), findsNothing);

    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(ProjectSettingsScreen), findsOneWidget);
  });

  testWidgets('opened from the project page, back from the list and close '
      'reach that page', (tester) async {
    await _openDoorPage(
      tester,
      at: '/project/p1/storytellers/s1/edit?from=project',
    );
    await _tap(tester, _door);

    await tester.binding.handlePopRoute();
    await settle(tester);
    await tester.tap(find.bySemanticsLabel('Close'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(ProjectSettingsScreen), findsOneWidget);
    expect(find.byType(StorytellersListScreen), findsNothing);
  });

  for (final (count, said) in [
    (14, '14 recordings'),
    (1, '1 recording'),
    (0, 'No recordings yet'),
    (null, null),
  ]) {
    testWidgets('the door of a storyteller counted $count', (tester) async {
      await _openDoorPage(tester, count: count);

      expect(find.text(_door), findsOneWidget);
      expect(
        find.textContaining(RegExp(r'recordings?( yet)?$')),
        said == null ? findsNothing : findsOneWidget,
      );
      if (said != null) expect(find.text(said), findsOneWidget);
    });
  }

  testWidgets('a storyteller not sent yet has no door', (tester) async {
    await _openDoorPage(tester, id: '${localStorytellerIdPrefix}1');

    expect(find.text('Delete storyteller'), findsOneWidget);
    expect(find.text(_door), findsNothing);
  });

  testWidgets('«Save» waits for the tick, then keeps the storyteller on the '
      'phone once and returns to the list', (tester) async {
    final phone = await _openForm(tester);

    await tester.enterText(_name, 'Beto Nzinga');
    await _tap(tester, 'Female');
    expect(
      tester.getSemantics(find.bySemanticsLabel('Save')),
      isSemantics(isEnabled: false),
    );
    await _tap(tester, 'Save');
    expect(await phone.getPendingSyncs(), isEmpty);

    await _tap(tester, _consent);
    await tester.tap(find.text('Save'));
    await tester.tap(find.text('Save'));
    await settle(tester);

    final [saved] = await phone.getPendingSyncs();
    expect(saved.name, 'Beto Nzinga');
    expect(saved.sex, 'female');
    expect(saved.syncStatus, 'local');
    expect(saved.externalAcceptanceConfirmed, isTrue);
    expect(find.byType(StorytellerFormScreen), findsNothing);
    expect(find.text('Beto Nzinga'), findsOneWidget);
    expect(find.text('Storyteller saved'), findsNothing);
  });

  testWidgets('«New storyteller» has no door', (tester) async {
    await _openForm(tester);
    await tester.enterText(_name, 'Dona Iraci');
    await settle(tester);

    expect(find.textContaining('Recordings of'), findsNothing);
  });

  testWidgets('a save that fails keeps what was typed and says so', (
    tester,
  ) async {
    await _openForm(tester, store: _FullPhone.new);

    await tester.enterText(_name, 'Beto Nzinga');
    await _tap(tester, 'Female');
    await _tap(tester, _consent);
    await tester.tap(find.text('Save'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Could not save. Try again.'), findsOneWidget);
    expect(find.byType(StorytellerFormScreen), findsOneWidget);
    expect(find.text('Beto Nzinga'), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Save')),
      isSemantics(isEnabled: true),
    );
    await settle(tester);
  });

  testWidgets('an edit that fails offline keeps the screen and says it could '
      'not save', (tester) async {
    final answer = Completer<void>();
    final updates = <String>[];
    await pumpApp(
      tester,
      at: '/project/p1/storytellers/s1/edit',
      overrides: [
        projectStorytellersNotifierProvider.overrideWith(
          () => _Offline(answer, updates),
        ),
      ],
    );

    await tester.tap(find.text('Save'));
    await tester.tap(find.text('Save'));
    expect(updates, ['s1']);
    answer.complete();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    const failed = 'Could not save. Try again.';
    expect(noticeFill(tester, failed), AppColors.light.error);
    expect(find.textContaining('connection'), findsNothing);
    expect(find.byType(StorytellerFormScreen), findsOneWidget);
    expect(find.text('Ana Mbala'), findsOneWidget);
    await settle(tester);
  });

  for (final (failure, answer, said) in [
    (
      'with no connection',
      () => throw http.ClientException('XMLHttpRequest error.'),
      'Creating a storyteller requires an internet connection.',
    ),
    (
      'refused by the server',
      () => http.Response('{"detail": "Not a member"}', 403),
      "You don't have permission to perform this action.",
    ),
  ]) {
    testWidgets('on the web a save $failure keeps the form, keeps nothing and '
        'says why', (tester) async {
      final phone = await _openForm(
        tester,
        web: true,
        server: _serverOver((_) async => answer()),
      );

      await tester.enterText(_name, 'Beto Nzinga');
      await _tap(tester, 'Female');
      await _tap(tester, _consent);
      await tester.tap(find.text('Save'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(noticeFill(tester, said), AppColors.light.error);
      expect(find.byType(StorytellerFormScreen), findsOneWidget);
      expect(find.text('Beto Nzinga'), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Save')),
        isSemantics(isEnabled: true),
      );
      expect(await phone.getByProject('p1', 'u1'), isEmpty);
      await settle(tester);
    });
  }

  testWidgets('on the web a save sent again after no connection carries the '
      'same key', (tester) async {
    final keys = <Object?>[];
    await _openForm(
      tester,
      web: true,
      server: _serverOver((request) async {
        if (request.method == 'GET') return http.Response('[]', 200);
        keys.add((jsonDecode(request.body) as Map)['client_key']);
        if (keys.length == 1) {
          throw http.ClientException('XMLHttpRequest error.');
        }
        return http.Response(jsonEncode(_iraci.toJson()), 201);
      }),
    );

    await tester.enterText(_name, 'Dona Iraci');
    await _tap(tester, 'Female');
    await _tap(tester, _consent);
    await tester.tap(find.text('Save'));
    await settle(tester);
    await tester.pump(const Duration(seconds: 30));
    await settle(tester);
    await tester.tap(find.text('Save'));
    await settle(tester);

    expect(keys, hasLength(2));
    expect(keys.first, isA<String>());
    expect(keys.last, keys.first);
  });

  testWidgets('on the web a storyteller renamed after no answer is saved '
      'with the new name', (tester) async {
    final edits = <Object?>[];
    var posts = 0;
    await _openForm(
      tester,
      web: true,
      server: _serverOver((request) async {
        if (request.method == 'GET') return http.Response('[]', 200);
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        if (request.method == 'PATCH') {
          edits.add(body);
          return http.Response(jsonEncode({..._iraci.toJson(), ...body}), 200);
        }
        if (++posts == 1) throw http.ClientException('XMLHttpRequest error.');
        return http.Response(jsonEncode(_iraci.toJson()), 200);
      }),
    );

    await tester.enterText(_name, 'Dona Iraci');
    await _tap(tester, 'Female');
    await _tap(tester, _consent);
    await tester.tap(find.text('Save'));
    await settle(tester);
    await tester.pump(const Duration(seconds: 30));
    await settle(tester);
    await tester.enterText(_name, 'Iraci Terena');
    await tester.tap(find.text('Save'));
    await settle(tester);

    expect(edits, [
      {'name': 'Iraci Terena'},
    ]);
    expect(find.byType(StorytellerFormScreen), findsNothing);
  });

  for (final (held, edits) in [
    (
      {'location': 'Aracaju', 'age': 42},
      [
        {'age': null, 'location': null},
      ],
    ),
    (
      {'sex': 'male'},
      [
        {'sex': 'female'},
      ],
    ),
    ({'location': '', 'dialect': ''}, <Object>[]),
  ]) {
    testWidgets('on the web a storyteller held on the server as $held is '
        'sent again as typed', (tester) async {
      final sent = <Object?>[];
      var posts = 0;
      await _openForm(
        tester,
        web: true,
        server: _serverOver((request) async {
          if (request.method == 'GET') return http.Response('[]', 200);
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          final onServer = {..._iraci.toJson(), ...held};
          if (request.method == 'PATCH') {
            sent.add(body);
            return http.Response(jsonEncode({...onServer, ...body}), 200);
          }
          if (++posts == 1) {
            throw http.ClientException('XMLHttpRequest error.');
          }
          return http.Response(jsonEncode(onServer), 200);
        }),
      );

      await tester.enterText(_name, 'Dona Iraci');
      await _tap(tester, 'Female');
      await _tap(tester, _consent);
      await tester.tap(find.text('Save'));
      await settle(tester);
      await tester.pump(const Duration(seconds: 30));
      await settle(tester);
      await tester.tap(find.text('Save'));
      await settle(tester);

      expect(sent, edits);
      expect(find.byType(StorytellerFormScreen), findsNothing);
    });
  }

  testWidgets('the close disc returns to the list and creates nothing', (
    tester,
  ) async {
    final phone = await _openForm(tester);

    await tester.enterText(_name, 'Beto Nzinga');
    await tester.tap(find.bySemanticsLabel('Close'));
    await settle(tester);

    expect(find.byType(StorytellerFormScreen), findsNothing);
    expect(await phone.getPendingSyncs(), isEmpty);
  });

  testWidgets('an age of 150 is refused under its field and creates nothing', (
    tester,
  ) async {
    final phone = await _openForm(tester);

    await tester.enterText(_name, 'Beto Nzinga');
    await _tap(tester, 'Female');
    await tester.enterText(_age, '150');
    await _tap(tester, _consent);
    await _tap(tester, 'Save');

    expect(find.text('Write an age between 1 and 120.'), findsOneWidget);
    expect(await phone.getPendingSyncs(), isEmpty);

    await tester.enterText(_age, '72');
    await settle(tester);
    expect(find.text('Write an age between 1 and 120.'), findsNothing);
  });

  testWidgets('the explanation of consent opens and «Got it» loses nothing', (
    tester,
  ) async {
    await _openForm(tester);
    const explanation =
        "Before recording, ask for the person's consent: a signed form, or "
        'consent spoken aloud and recorded. Keep that record with whoever '
        'looks after the project.';

    await tester.enterText(_name, 'Beto Nzinga');
    await _tap(tester, 'How to record consent');
    expect(find.text(explanation), findsOneWidget);

    await _tap(tester, 'Got it');
    expect(find.text(explanation), findsNothing);
    expect(find.text('Beto Nzinga'), findsOneWidget);
  });

  for (final (status, asked) in [
    ('synced', ['s1']),
    ('local', <String>[]),
  ]) {
    testWidgets('deleting a $status storyteller asks first, removes them and '
        'returns to the list', (tester) async {
      final server = _Server([if (status == 'synced') _iraci]);
      final (phone, app) = await _openEdit(tester, server, syncStatus: status);
      final before = await _seedRecordings(['s1']);

      await _tap(tester, 'Delete storyteller');
      expect(find.text('Delete storyteller?'), findsOneWidget);
      expect(
        find.text("Dona Iraci's recordings will have no storyteller."),
        findsOneWidget,
      );
      await _tap(tester, 'Delete');

      expect(server.asked, asked);
      expect(_listed(app), isEmpty);
      expect(await phone.getById('s1'), isNull);
      expect(find.byType(StorytellerFormScreen), findsNothing);
      expect(find.byType(StorytellersListScreen), findsOneWidget);
      expect(find.text('Dona Iraci'), findsNothing);
      expect(find.text('Storyteller deleted'), findsOneWidget);
      final after = await _rows(1);
      expect(after, _withNobody(before));
      expect(
        buildPendingMetadataRequest(after.last, {
          PendingMetadataField.storyteller,
        }).storytellerId,
        '',
      );
    });
  }

  testWidgets('a storyteller sent while the screen is open is deleted from the '
      'server by the id it gave', (tester) async {
    final server = _Server([]);
    final (phone, _) = await _openEdit(tester, server, syncStatus: 'local');
    await phone.markUploaded('s1', 'srv-1');
    final before = await _seedRecordings(['s1', 'srv-1']);

    await _tap(tester, 'Delete storyteller');
    await _tap(tester, 'Delete');

    expect(server.asked, ['srv-1']);
    expect(await _rows(2), _withNobody(before));
    expect(await phone.getById('s1'), isNull);
    expect(find.text('Storyteller deleted'), findsOneWidget);
  });

  testWidgets('a storyteller being sent is not deleted yet and the screen says '
      'so', (tester) async {
    final server = _Server([]);
    final (phone, app) = await _openEdit(tester, server, syncStatus: 'local');
    await phone.markUploading('s1');

    await _tap(tester, 'Delete storyteller');
    await _tap(tester, 'Delete');

    const refused = 'Could not delete. Try again.';
    expect(noticeFill(tester, refused), AppColors.light.error);
    expect(find.byType(StorytellerFormScreen), findsOneWidget);
    expect(server.asked, isEmpty);
    expect(_listed(app), ['s1']);
    expect(await phone.getById('s1'), isNotNull);
  });

  testWidgets('a delete the server already did is done on the phone too', (
    tester,
  ) async {
    final (phone, _) = await _openEdit(tester, _serverThatNoLongerHolds());
    final before = await _seedRecordings(['s1']);

    await _tap(tester, 'Delete storyteller');
    await _tap(tester, 'Delete');

    expect(find.text('Storyteller deleted'), findsOneWidget);
    expect(await phone.getById('s1'), isNull);
    expect(await _rows(1), _withNobody(before));
  });

  testWidgets(
    'a storyteller the list renamed to the server\'s id while open is '
    'not reported deleted',
    (tester) async {
      final local = _iraciAs('${localStorytellerIdPrefix}1');
      final (phone, _) = await _openEdit(
        tester,
        _serverThatNoLongerHolds(listed: ''),
        syncStatus: 'local',
        held: local,
      );
      await phone.markUploaded(local.id, 'srv-1');
      await phone.upsertAll([_iraciAs('srv-1')], 'p1');

      await _tap(tester, 'Delete storyteller');
      await _tap(tester, 'Delete');

      expect(find.text('Could not delete. Try again.'), findsOneWidget);
      expect(find.byType(StorytellerFormScreen), findsOneWidget);
      expect(await phone.getById('srv-1'), isNotNull);
    },
  );

  testWidgets('«Cancel» in the question deletes nothing', (tester) async {
    final server = _Server([_iraci]);
    final (phone, app) = await _openEdit(tester, server);

    await _tap(tester, 'Delete storyteller');
    await _tap(tester, 'Cancel');

    expect(find.text('Delete storyteller?'), findsNothing);
    expect(find.byType(StorytellerFormScreen), findsOneWidget);
    expect(server.asked, isEmpty);
    expect(_listed(app), ['s1']);
    expect(await phone.getById('s1'), isNotNull);
  });

  testWidgets('a refused delete keeps the storyteller and the screen and says '
      'so', (tester) async {
    final server = _Server([_iraci])..answer = Completer<void>();
    final (phone, app) = await _openEdit(tester, server);
    final before = await _seedRecordings(['s1']);

    await _tap(tester, 'Delete storyteller');
    await _tap(tester, 'Delete');
    expect(
      tester.getSemantics(find.bySemanticsLabel('Save')),
      isSemantics(isEnabled: false),
    );
    server.answer!.completeError(Exception('refused'));
    await settle(tester);

    const refused = 'Could not delete. Try again.';
    expect(noticeFill(tester, refused), AppColors.light.error);
    expect(find.byType(StorytellerFormScreen), findsOneWidget);
    expect(_listed(app), ['s1']);
    expect(await phone.getById('s1'), isNotNull);
    expect(await _rows(1), before);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Save')),
      isSemantics(isEnabled: true),
    );
  });

  group('the age of a storyteller aged 60', () {
    final aged = _iraci.copyWith(age: 60);

    Future<Map<String, dynamic>> saveOnServer(
      WidgetTester tester, {
      required Finder field,
      required String typed,
      bool phoneHasTheAge = true,
    }) async {
      final sent = <String, dynamic>{};
      var held = jsonDecode(_listedIraci) as Map<String, dynamic>;
      if (phoneHasTheAge) held['age'] = 60;
      final server = _serverOver((request) async {
        if (request.method == 'GET') {
          return http.Response(jsonEncode([held]), 200);
        }
        sent.addAll(jsonDecode(request.body) as Map<String, dynamic>);
        held = {...held, 'age': 60, ...sent};
        return http.Response(jsonEncode(held), 200);
      });
      final (phone, app) = await _openEdit(
        tester,
        server,
        held: phoneHasTheAge ? aged : _iraci,
      );

      await tester.enterText(field, typed);
      await _tap(tester, 'Save');

      final listed = app.read(projectStorytellersNotifierProvider).storytellers;
      final shown = sent.containsKey('age') ? sent['age'] : 60;
      expect((await phone.getById('s1'))?.age, shown);
      expect(listed.single.age, shown);
      return sent;
    }

    testWidgets('emptied, is sent to the server as null', (tester) async {
      final sent = await saveOnServer(tester, field: _age, typed: '');

      expect(sent.containsKey('age'), isTrue);
      expect(sent['age'], isNull);
    });

    testWidgets('untouched, stays when the name changes', (tester) async {
      final sent = await saveOnServer(tester, field: _name, typed: 'Iraci T');

      expect(sent['name'], 'Iraci T');
      expect(sent['age'], 60);
    });

    testWidgets('never seen by the phone, stays when the name changes', (
      tester,
    ) async {
      final sent = await saveOnServer(
        tester,
        field: _name,
        typed: 'Iraci T',
        phoneHasTheAge: false,
      );

      expect(sent['name'], 'Iraci T');
      expect(sent.containsKey('age'), isFalse);
    });

    for (final (what, field, typed, kept) in [
      ('emptied before the send, leaves the row with none', _age, '', null),
      (
        'untouched before the send, stays when the name changes',
        _name,
        'T',
        60,
      ),
    ]) {
      testWidgets(what, (tester) async {
        final (phone, app) = await _openEdit(
          tester,
          _EmptyServer(),
          syncStatus: 'local',
          held: aged,
        );

        await tester.enterText(field, typed);
        await _tap(tester, 'Save');

        expect((await phone.getPendingSyncs()).single.age, kept);
        expect(
          app.read(projectStorytellersNotifierProvider).storytellers.single.age,
          kept,
        );
      });
    }
  });

  group('web window', () {
    testWidgets('«New storyteller» creates her once, closes the window and the '
        'page lists her', (tester) async {
      final posted = <Object?>[];
      final (_, app) = await _openPage(
        tester,
        web: true,
        server: _serverOver((request) async {
          if (request.method == 'GET') return http.Response('[]', 200);
          posted.add(jsonDecode(request.body));
          await Future<void>.delayed(const Duration(milliseconds: 500));
          return http.Response(
            _listedIraci.replaceAll('Dona Iraci', 'Beto Nzinga'),
            201,
          );
        }),
      );

      await _fillNew(tester);

      expect(
        posted.single,
        containsPair('external_acceptance_confirmed', true),
      );
      expect(find.byType(StorytellerForm), findsNothing);
      expect(find.byType(ProjectSettingsScreen), findsOneWidget);
      expect(find.text('Beto Nzinga'), findsOneWidget);
      expect(find.text('Storyteller saved'), findsOneWidget);
      expect(_address(app), '/project/p1/settings');
    });

    testWidgets('a row\'s «Delete» deletes her once, closes the window and her '
        'row leaves the page', (tester) async {
      final server = _Server([_iraci])..answer = Completer<void>();
      final (phone, app) = await _openPage(tester, server: server);

      await _press(tester, find.text('Dona Iraci'));
      expect(tester.testTextInput.hasAnyClients, isFalse);
      await _press(tester, _inWindow(find.text('Delete')));
      expect(find.text('Delete storyteller?'), findsOneWidget);
      await _press(tester, find.text('Delete').last);
      server.answer!.complete();
      await _frames(tester);

      expect(server.asked, ['s1']);
      expect(await phone.getById('s1'), isNull);
      expect(find.byType(StorytellerForm), findsNothing);
      expect(find.text('Dona Iraci'), findsNothing);
      expect(find.text('Storyteller deleted'), findsOneWidget);
      expect(_address(app), '/project/p1/settings');
    });

    testWidgets('a save the server refuses keeps the window and says it could '
        'not save', (tester) async {
      final (phone, _) = await _openPage(
        tester,
        web: true,
        server: _serverOver(
          (_) async => http.Response('{"detail": "Not a member"}', 403),
        ),
      );

      await _fillNew(tester);

      const failed = 'Could not save. Try again.';
      expect(noticeFill(tester, failed), AppColors.light.error);
      expect(_inWindow(find.text('Beto Nzinga')), findsOneWidget);
      expect(await phone.getByProject('p1', 'u1'), isEmpty);
    });

    for (final web in [true, false]) {
      testWidgets('the door closes the window for her recordings, and back '
          'reaches the page (web: $web)', (tester) async {
        _asked.clear();
        await _openPage(
          tester,
          web: web,
          server: _Server([_iraci.copyWith(recordingCount: 14)]),
          overrides: [
            recordingApiRepositoryProvider.overrideWithValue(_AskedApi()),
            projectNotifierProvider.overrideWith(
              () => _Projects(project, null),
            ),
            homeNotifierProvider.overrideWith(_QuietHome.new),
          ],
        );

        await _press(tester, find.text('Dona Iraci'));
        expect(_inWindow(find.text(_door)), findsOneWidget);
        await _press(tester, find.text(_door));

        expect(find.byType(RecordingsListScreen), findsOneWidget);
        expect(find.byType(StorytellerForm), findsNothing);
        expect(_asked.last.$2.storytellerId, 's1');
        if (web) return;

        await tester.binding.handlePopRoute();
        await _frames(tester);
        expect(find.byType(ProjectSettingsScreen), findsOneWidget);
        expect(find.byType(StorytellerForm), findsNothing);
      });
    }
  });
}
