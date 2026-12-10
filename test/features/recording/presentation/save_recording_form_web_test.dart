import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/auth/auth_state.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/database/database_provider.dart';
import 'package:oral_collector/core/errors/app_exception.dart';
import 'package:oral_collector/core/platform/file_source.dart';
import 'package:oral_collector/core/theme/app_motion.dart';
import 'package:oral_collector/features/auth/domain/entities/user.dart';
import 'package:oral_collector/features/genre/domain/entities/genre.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_notifier.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_state.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_notifier.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_state.dart';
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/data/repositories/local_recording_repository.dart';
import 'package:oral_collector/features/recording/data/repositories/recording_session_repository.dart';
import 'package:oral_collector/features/recording/data/services/confirmation_draft_store.dart';
import 'package:oral_collector/features/recording/data/services/direct_recording_uploader.dart';
import 'package:oral_collector/features/recording/data/services/recovery_coordinator.dart';
import 'package:oral_collector/features/recording/domain/entities/recording_filter.dart';
import 'package:oral_collector/features/recording/domain/entities/server_recording.dart';
import 'package:oral_collector/features/recording/domain/entities/update_recording_request.dart';
import 'package:oral_collector/features/recording/domain/repositories/recording_api_repository.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/interrupted_sessions_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_player_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_state.dart';
import 'package:oral_collector/features/recording/presentation/save_recording/save_recording_form.dart';
import 'package:oral_collector/features/recording/presentation/save_recording/save_recording_notifier.dart';
import 'package:oral_collector/features/recording/presentation/widgets/recording_player_controls.dart';
import 'package:oral_collector/features/storyteller/domain/entities/storyteller.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/project_storytellers_notifier.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/project_storytellers_state.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/recent_storytellers.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/app_button.dart';
import 'package:oral_collector/shared/widgets/app_filter_choice.dart';
import 'package:oral_collector/shared/widgets/app_labelled.dart';
import 'package:oral_collector/shared/widgets/app_word_button.dart';
import 'package:oral_collector/shared/widgets/big_choice.dart';
import 'package:oral_collector/shared/widgets/pressable.dart';
import 'package:oral_collector/shared/widgets/section_header.dart';
import 'package:oral_collector/shared/widgets/waveform_visualizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

import '../../../support/pump_until.dart';
import '../../../support/wide_page.dart';

const _projectId = 'proj-1';
const _thirtyTwoLetters = 'A festa do milho na beira do rio';

class _SignedIn extends AuthNotifier {
  @override
  AuthState build() => const AuthState(
    currentUser: User(id: 'u1', email: 'u1@x.org', isPlatformAdmin: false),
  );
}

class _ActiveProject extends ProjectNotifier {
  @override
  ProjectState build() => const ProjectState(
    activeProject: Project(id: _projectId, name: 'P', languageId: 'l'),
  );
}

class _IdleSync extends SyncNotifier {
  @override
  SyncState build() => const SyncState(isOnline: true);

  @override
  Future<void> processQueue() async {}
}

class _Genres extends GenreNotifier {
  @override
  GenreState build() => const GenreState();

  @override
  Future<void> fetchGenres() async => state = const GenreState(
    genres: [
      Genre(id: 'unclassified', name: 'Unclassified'),
      Genre(
        id: 'g-narrative',
        name: 'Narrative',
        subcategories: [
          Subcategory(
            id: 's-origin',
            genreId: 'g-narrative',
            name: 'Origin / Creation Story',
          ),
        ],
      ),
      Genre(
        id: 'g-discourse',
        name: 'Oral Discourse',
        subcategories: [
          Subcategory(id: 's-prayer', genreId: 'g-discourse', name: 'Prayer'),
        ],
      ),
      Genre(
        id: 'g-poetic',
        name: 'Poetic / Song',
        subcategories: [
          Subcategory(id: 's-lament', genreId: 'g-poetic', name: 'Lament'),
        ],
      ),
    ],
  );
}

class _FullStorage extends InMemorySharedPreferencesStore {
  _FullStorage() : super.empty();

  @override
  Future<bool> setValue(String valueType, String key, Object value) =>
      Future.error(StateError('QuotaExceededError'));
}

final _refusedChange = throwsA(
  isA<ValidationException>().having((e) => e.retryable, 'retryable', false),
);

class _Server implements DirectRecordingUploader, RecordingApiRepository {
  final sent = <DirectUploadMetadata>[];
  final bytes = <List<int>>[];
  final held = <ServerRecording>[];
  bool titleTaken = false;
  int lostAnswers = 0;
  Completer<void>? answer;
  int cutShort = 0;
  int reached = 42;
  int refusedChanges = 0;
  bool detailsLost = false;
  bool lookupsMissCut = false;
  bool lookupsFail = false;
  bool deletesFail = false;
  final rowsAtDelete = <int>[];
  late LocalRecordingRepository local;

  @override
  Future<String> upload({
    required FileSource source,
    required DirectUploadMetadata meta,
    void Function(int sent, int total)? onProgress,
    void Function()? onDetailsNotSaved,
  }) async {
    sent.add(meta);
    bytes.add(await source.readRange(0, source.length));
    onProgress?.call(reached, 100);
    await answer?.future;
    final cut = held.indexWhere(
      (r) => r.title == meta.title && r.uploadStatus == 'uploading',
    );
    if (cut >= 0) {
      held[cut] = _with(held[cut], uploadStatus: 'uploaded');
      if (detailsLost) onDetailsNotSaved?.call();
      detailsLost = false;
      return held[cut].id;
    }
    if (titleTaken || held.any((r) => r.title == meta.title)) {
      throw const ConflictException(code: kDuplicateRecordingTitleCode);
    }
    if (lostAnswers-- > 0) {
      held.add(_onServer(meta.title!, meta));
      throw Exception('answer lost');
    }
    if (cutShort-- > 0) {
      held.add(_with(_onServer(meta.title!, meta), uploadStatus: 'uploading'));
      await local.upsertRecording(
        LocalRecordingsCompanion.insert(
          id: webShadowRecordingId('srv-1'),
          projectId: meta.projectId,
          genreId: meta.genreId,
          userId: Value(meta.userId),
          title: Value(meta.title),
          durationSeconds: Value(meta.durationSeconds),
          fileSizeBytes: const Value(100),
          uploadedBytes: Value(reached),
          format: Value(meta.format),
          localFilePath: source.storageKey!,
          serverId: const Value('srv-1'),
          uploadStatus: const Value('web_uploading'),
          recordedAt: meta.recordedAt,
        ),
      );
      throw Exception('cut short');
    }
    held.add(_onServer(meta.title!, meta));
    return 'srv-1';
  }

  @override
  Future<ServerRecording> getRecording(String serverId) async {
    if (deletesFail) throw const NetworkException();
    return held.firstWhere(
      (r) => r.id == serverId,
      orElse: () => throw const ValidationException(statusCode: 404),
    );
  }

  @override
  Future<void> deleteRecording(String serverId) async {
    if (deletesFail) throw const NetworkException();
    rowsAtDelete.add((await local.getPendingWebUploads()).length);
    held.removeWhere((r) => r.id == serverId);
  }

  void colleagueHolds(String title, DirectUploadMetadata like) =>
      held.add(_onServer(title, like, userId: 'colleague', id: 'srv-other'));

  ServerRecording _onServer(
    String title,
    DirectUploadMetadata meta, {
    String? userId,
    String id = 'srv-1',
  }) => ServerRecording(
    id: id,
    projectId: meta.projectId,
    genreId: meta.genreId,
    subcategoryId: meta.subcategoryId,
    registerId: meta.registerId,
    storytellerId: meta.storytellerId,
    description: meta.description,
    userId: userId ?? meta.userId,
    title: title,
    durationSeconds: meta.durationSeconds,
    fileSizeBytes: meta.fileSizeBytes,
    format: meta.format,
    uploadStatus: 'uploaded',
    cleaningStatus: 'none',
    recordedAt: meta.recordedAt,
  );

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
    if (lookupsFail) throw const NetworkException();
    if (lookupsMissCut && uploadStatus == 'uploading') {
      lookupsMissCut = false;
      return [];
    }
    return [
      for (final r in held)
        if (r.title == title && r.uploadStatus == (uploadStatus ?? 'uploaded'))
          r,
    ];
  }

  @override
  Future<UpdateRecordingOutcome> updateRecording(
    String serverId,
    UpdateRecordingRequest request,
  ) async {
    if (refusedChanges-- > 0) return (success: false, reviewFlags: null);
    if (held.any((r) => r.id != serverId && r.title == request.title)) {
      throw const ConflictException();
    }
    final at = held.indexWhere((r) => r.id == serverId);
    held[at] = _with(held[at], change: request);
    return (success: true, reviewFlags: null);
  }

  ServerRecording _with(
    ServerRecording old, {
    UpdateRecordingRequest change = const UpdateRecordingRequest(),
    String? uploadStatus,
    String? id,
  }) => ServerRecording(
    id: id ?? old.id,
    projectId: old.projectId,
    genreId: change.genreId ?? old.genreId,
    subcategoryId: change.subcategoryId ?? old.subcategoryId,
    registerId: change.clearRegister
        ? null
        : change.registerId ?? old.registerId,
    storytellerId: change.storytellerId ?? old.storytellerId,
    description: change.description ?? old.description,
    userId: old.userId,
    title: change.title ?? old.title,
    durationSeconds: old.durationSeconds,
    fileSizeBytes: old.fileSizeBytes,
    format: old.format,
    uploadStatus: uploadStatus ?? old.uploadStatus,
    cleaningStatus: old.cleaningStatus,
    recordedAt: old.recordedAt,
  );

  List<List<String?>> get mine => [
    for (final r in held)
      if (r.userId == 'u1')
        [
          r.title,
          r.genreId,
          r.subcategoryId,
          r.registerId,
          r.storytellerId,
          r.description,
        ],
  ];

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

final _iraci = Storyteller(
  id: 'st-iraci',
  projectId: _projectId,
  name: 'Dona Iraci',
  sex: StorytellerSex.female,
  externalAcceptanceConfirmed: true,
  createdAt: DateTime(2026),
);

final _benedito = Storyteller(
  id: 'st-benedito',
  projectId: _projectId,
  name: 'Seu Benedito',
  sex: StorytellerSex.male,
  externalAcceptanceConfirmed: true,
  createdAt: DateTime(2026),
);

class _Rows extends LocalRecordingRepository {
  _Rows(super.db);

  bool broken = false;

  @override
  Future<List<LocalRecording>> getPendingWebUploads() => broken
      ? Future.error(StateError('database closed'))
      : super.getPendingWebUploads();
}

class _Storytellers extends ProjectStorytellersNotifier {
  @override
  ProjectStorytellersState build() => ProjectStorytellersState(
    projectId: _projectId,
    storytellers: [_iraci, _benedito],
  );

  @override
  Future<void> fetch(String projectId) async {}
}

class _Player extends Mock implements AudioPlayer {
  _Player() {
    when(dispose).thenAnswer((_) async {});
    when(() => durationStream).thenAnswer((_) => const Stream.empty());
    when(() => positionStream).thenAnswer((_) => const Stream.empty());
    when(() => playerStateStream).thenAnswer((_) => const Stream.empty());
    when(
      () => playerState,
    ).thenReturn(PlayerState(false, ProcessingState.ready));
    when(play).thenAnswer((_) async {});
    when(pause).thenAnswer((_) async {});
    when(() => setUrl(any())).thenAnswer((_) async => null);
  }
}

final _like = DirectUploadMetadata(
  projectId: _projectId,
  genreId: 'g',
  subcategoryId: '',
  title: '',
  durationSeconds: 1,
  fileSizeBytes: 1,
  format: 'webm',
  recordedAt: DateTime(2000),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory docs;
  late AppDatabase db;
  late RecordingSessionRepository sessions;
  late ProviderContainer container;
  late _Server server;

  setUpAll(initializeDateFormatting);

  late DateTime clockNow;
  late List<_Player> players;
  late List<String> playedTypes;

  ProviderContainer reopened() {
    final opened = ProviderContainer(
      overrides: [
        isWebPlatformProvider.overrideWith((_) => true),
        appDatabaseProvider.overrideWithValue(db),
        localRecordingRepositoryProvider.overrideWith((_) => _Rows(db)),
        authNotifierProvider.overrideWith(_SignedIn.new),
        projectNotifierProvider.overrideWith(_ActiveProject.new),
        syncNotifierProvider.overrideWith(_IdleSync.new),
        genreNotifierProvider.overrideWith(_Genres.new),
        directRecordingUploaderProvider.overrideWithValue(server),
        recordingApiRepositoryProvider.overrideWithValue(server),
        recordingClockProvider.overrideWithValue(() => clockNow),
        projectStorytellersNotifierProvider.overrideWith(_Storytellers.new),
        audioPlayerFactoryProvider.overrideWithValue(() {
          final player = _Player();
          players.add(player);
          return player;
        }),
        recentStorytellersProvider.overrideWith((_) async => [_iraci]),
        audioPathResolverProvider.overrideWithValue((_) async => null),
        readFileBytesProvider.overrideWithValue(
          (path) async => File(path).readAsBytesSync(),
        ),
        playableUrlProvider.overrideWithValue((_, type) {
          playedTypes.add(type);
          return 'blob:$type';
        }),
      ],
    );
    server.local = opened.read(localRecordingRepositoryProvider);
    return opened;
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    docs = Directory.systemTemp.createTempSync('eng3140_');
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (_) async => docs.path);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    db = AppDatabase.forTesting(NativeDatabase.memory());
    sessions = RecordingSessionRepository(db);
    server = _Server();
    players = [];
    playedTypes = [];
    clockNow = DateTime(2026, 12, 5, 11, 0, 7);
    container = reopened();
  });

  tearDown(() async {
    container.dispose();
    await db.close();
    if (docs.existsSync()) docs.deleteSync(recursive: true);
  });

  Future<RecordingResult> stopped({String format = 'webm'}) async {
    final audio = '${docs.path}/recording_sess-1.$format';
    File(audio).writeAsStringSync('audio');
    await sessions.insertSession(
      RecordingSessionsCompanion.insert(
        id: 'sess-1',
        userId: const Value('u1'),
        projectId: _projectId,
        genreId: 'unclassified',
        startedAt: DateTime(2026, 11, 23, 14, 32),
        status: const Value('completed'),
        finalizedAudioPath: Value(audio),
      ),
    );
    return RecordingResult(
      filePath: audio,
      durationSeconds: 192,
      format: format,
      sessionId: 'sess-1',
    );
  }

  SaveRecordingNotifier filled(RecordingResult result) {
    final provider = saveRecordingProvider(result);
    container.listen(provider, (_, _) {});
    return container.read(provider.notifier)
      ..choose('st-iraci')
      ..describe(' $_thirtyTwoLetters\n');
  }

  Future<SaveRecordingNotifier> cameBack(RecordingResult result) async {
    container.dispose();
    container = reopened();
    final provider = saveRecordingProvider(result);
    container.listen(provider, (_, _) {});
    await pumpEventQueue();
    return container.read(provider.notifier);
  }

  List<String> unsaved() => [
    for (final s in container.read(interruptedSessionsProvider)) s.sessionId,
  ];

  Future<List<LocalRecording>> savedRows() => container
      .read(localRecordingRepositoryProvider)
      .getAllRecordings(_projectId);

  List<List<String?>> sentChoices() => [
    for (final m in server.sent)
      [m.genreId, m.subcategoryId, m.registerId, m.title],
  ];

  void expectSentOnce() {
    final meta = server.sent.single;
    expect(
      [meta.storytellerId, meta.description, meta.title],
      ['st-iraci', _thirtyTwoLetters, '23 nov, 14:32'],
    );
    expect(
      [meta.projectId, meta.genreId, meta.subcategoryId, meta.durationSeconds],
      [_projectId, 'unclassified', 'unclassified', 192],
    );
    expect(server.bytes.single, 'audio'.codeUnits);
  }

  test('1 — Salvar e enviar sends the recording to the project once and '
      'drops it from this browser', () async {
    final result = await stopped();
    final notifier = filled(result);

    await Future.wait([
      notifier.save(locale: 'pt'),
      notifier.save(locale: 'pt'),
    ]);

    expectSentOnce();
    final row = (await savedRows()).single;
    expect(
      [row.serverId, row.uploadStatus, row.storytellerId, row.title],
      ['srv-1', 'uploaded', 'st-iraci', '23 nov, 14:32'],
    );
    expect(File(result.filePath).existsSync(), isFalse);
  });

  test('1 — a recording kept in para salvar leaves it once sent', () async {
    final result = await stopped();
    await sessions.markCrashed('sess-1');
    await container.read(recoveryCoordinatorProvider).refresh();
    expect(unsaved(), contains('sess-1'));
    final kept = await container
        .read(interruptedSessionsNotifierProvider.notifier)
        .save('sess-1');

    await filled(kept!).save(locale: 'pt');

    expect(server.sent, hasLength(1));
    expect(File(result.filePath).existsSync(), isFalse);
    expect(unsaved(), isNot(contains('sess-1')));
  });

  test('3 — a name a colleague took is sent again with the seconds the '
      'recording started at, and then with the seconds of the clock', () async {
    final notifier = filled(await stopped());
    server.colleagueHolds('23 nov, 14:32', _like);
    server.colleagueHolds('23 nov, 14:32:00', _like);

    await notifier.save(locale: 'pt');

    expect(
      [for (final m in server.sent) m.title],
      ['23 nov, 14:32', '23 nov, 14:32:00', '23 nov, 14:32:07'],
    );
    expect((await savedRows()).single.title, '23 nov, 14:32:07');
  });

  test('3 — a clock on the same second the recording started never sends '
      'a refused name again', () async {
    final notifier = filled(await stopped());
    server.titleTaken = true;
    clockNow = DateTime(2026, 12, 5, 11, 0, 0);

    await expectLater(
      notifier.save(locale: 'pt'),
      throwsA(predicate(isDuplicateRecordingTitle)),
    );

    final titles = [for (final m in server.sent) m.title];
    expect(titles, hasLength(3));
    expect(titles.toSet(), hasLength(3));
  });

  test('3 — after three refusals nothing is lost and it can be sent '
      'again', () async {
    final result = await stopped();
    final notifier = filled(result);
    server.titleTaken = true;

    await expectLater(
      notifier.save(locale: 'pt'),
      throwsA(predicate(isDuplicateRecordingTitle)),
    );

    expect(server.sent, hasLength(3));
    expect(await savedRows(), isEmpty);
    expect(File(result.filePath).existsSync(), isTrue);
    final state = container.read(saveRecordingProvider(result));
    expect(
      [state.storytellerId, state.description],
      ['st-iraci', ' $_thirtyTwoLetters\n'],
    );

    server.titleTaken = false;
    await notifier.save(locale: 'pt');
    expect(server.sent, hasLength(4));
    expect((await savedRows()).single.uploadStatus, 'uploaded');
  });

  test('a tap after an error first finds what the last tap created, and '
      'counts it as sent', () async {
    final notifier = filled(await stopped());
    server.lostAnswers = 1;

    await expectLater(notifier.save(locale: 'pt'), throwsException);
    await notifier.save(locale: 'pt');

    expect(server.sent, hasLength(1));
    final row = (await savedRows()).single;
    expect([row.serverId, row.uploadStatus], ['srv-1', 'uploaded']);
  });

  const other = 'A pescaria do avô no igarapé grande';

  Future<SaveRecordingNotifier> lostWith(RecordingResult result) async {
    server.lostAnswers = 1;
    final notifier = filled(result)
      ..chooseGenre('g-narrative')
      ..chooseSubcategory('s-origin')
      ..chooseRegister('casual')
      ..retitle('Chegada ao rio');
    await expectLater(notifier.save(locale: 'pt'), throwsException);
    return notifier;
  }

  Future<List<String?>> keptRow() async {
    final row = (await savedRows()).single;
    return [row.title, row.genreId, row.registerId, row.uploadStatus];
  }

  test('what the form shows after a lost answer is what the one recording on '
      'the server holds, even from a reopened page', () async {
    final result = await stopped();
    await lostWith(result);
    final notifier = await cameBack(result)
      ..choose('st-benedito')
      ..describe(other)
      ..chooseGenre('g-discourse')
      ..chooseRegister(null)
      ..retitle('A pescaria');

    await notifier.save(locale: 'pt');

    expect(server.sent, hasLength(1));
    expect(server.mine, [
      ['A pescaria', 'g-discourse', 'unclassified', null, 'st-benedito', other],
    ]);
    expect(await keptRow(), ['A pescaria', 'g-discourse', null, 'uploaded']);
  });

  test('a change that does not go through stops the send, and the next try '
      'asks again', () async {
    final notifier = await lostWith(await stopped());
    notifier.retitle('A pescaria');
    server.refusedChanges = 1;

    await expectLater(notifier.save(locale: 'pt'), _refusedChange);
    expect(await savedRows(), isEmpty);
    await notifier.save(locale: 'pt');

    expect([for (final r in server.mine) r.first], ['A pescaria']);
    expect(server.sent, hasLength(1));
  });

  test('a new title a colleague holds is reported, and another one then '
      'names the same recording', () async {
    final notifier = await lostWith(await stopped());
    server.colleagueHolds('A pescaria', _like);
    notifier.retitle('A pescaria');

    await expectLater(
      notifier.save(locale: 'pt'),
      throwsA(predicate(isDuplicateRecordingTitle)),
    );
    expect(await savedRows(), isEmpty);
    notifier.retitle('A pescaria grande');
    await notifier.save(locale: 'pt');

    expect([for (final r in server.mine) r.first], ['A pescaria grande']);
    expect(server.sent, hasLength(1));
  });

  test('a title cleared after a lost answer becomes the date title, with '
      'seconds when a colleague holds it', () async {
    final notifier = await lostWith(await stopped());
    server.colleagueHolds('23 nov, 14:32', _like);
    notifier.retitle('');

    await notifier.save(locale: 'pt');

    expect([for (final r in server.mine) r.first], ['23 nov, 14:32:00']);
    expect((await savedRows()).single.title, '23 nov, 14:32:00');
  });

  test('a send cut short and sent again under another title and genre ends '
      'as one recording holding what the form shows', () async {
    final notifier = filled(await stopped());
    server.cutShort = 1;
    await expectLater(notifier.save(locale: 'pt'), throwsException);
    notifier
      ..chooseGenre('g-discourse')
      ..retitle('A pescaria');

    await notifier.save(locale: 'pt');

    expect(
      [for (final r in server.held) (r.title, r.genreId, r.uploadStatus)],
      [('A pescaria', 'g-discourse', 'uploaded')],
    );
    expect((await savedRows()).single.title, 'A pescaria');
  });

  test('details the uploader could not save stop the send, and the next try '
      'finds the recording', () async {
    final notifier = filled(await stopped());
    server.cutShort = 1;
    await expectLater(notifier.save(locale: 'pt'), throwsException);
    server
      ..lookupsMissCut = true
      ..detailsLost = true;

    await expectLater(notifier.save(locale: 'pt'), _refusedChange);
    expect(
      [for (final r in await savedRows()) r.uploadStatus],
      ['web_uploading'],
    );
    await notifier.save(locale: 'pt');

    expect(server.held, hasLength(1));
    expect((await savedRows()).single.uploadStatus, 'uploaded');
  });

  test('a date title already sent with seconds is not renamed by the next '
      'try', () async {
    final notifier = filled(await stopped());
    server.colleagueHolds('23 nov, 14:32', _like);
    server.lostAnswers = 1;
    await expectLater(notifier.save(locale: 'pt'), throwsException);
    server.held.removeWhere((r) => r.userId == 'colleague');

    await notifier.save(locale: 'pt');

    expect([for (final r in server.mine) r.first], ['23 nov, 14:32:00']);
  });

  test('a typed title that only begins like the date title is dropped when '
      'the field is cleared', () async {
    final notifier = filled(await stopped())..retitle('23 nov, 14:32 no rio');
    server.lostAnswers = 1;
    await expectLater(notifier.save(locale: 'pt'), throwsException);
    notifier.retitle('');

    await notifier.save(locale: 'pt');

    expect([for (final r in server.mine) r.first], ['23 nov, 14:32']);
  });

  test('when the earlier send cannot be looked up nothing is sent '
      'again', () async {
    final notifier = await lostWith(await stopped());
    notifier.retitle('A pescaria');
    server.lookupsFail = true;

    await expectLater(notifier.save(locale: 'pt'), throwsException);

    expect(server.sent, hasLength(1));
    expect(await savedRows(), isEmpty);
  });

  test('a large send cut short is sent again under the same name, and '
      'nothing is left saying it is still sending', () async {
    final notifier = filled(await stopped());
    server.cutShort = 1;

    await expectLater(notifier.save(locale: 'pt'), throwsException);
    await notifier.save(locale: 'pt');

    final [first, second] = server.sent;
    expect(second.title, first.title);
    final rows = await savedRows();
    expect(
      [for (final r in rows) (r.serverId, r.uploadStatus)],
      [('srv-1', 'uploaded')],
    );
  });

  test('1 — a send that stopped is still stopped where it stopped when the '
      'form opens again, with its answers', () async {
    final result = await stopped();
    server.cutShort = 1;
    final notifier = filled(result)
      ..chooseGenre('g-narrative')
      ..retitle('Chegada ao rio');
    await expectLater(notifier.save(locale: 'pt'), throwsException);

    await cameBack(result);

    final state = container.read(saveRecordingProvider(result));
    expect(
      [state.stoppedAt, state.storytellerId, state.genreId, state.title],
      [42, 'st-iraci', 'g-narrative', 'Chegada ao rio'],
    );
  });

  test('1 — a kept take whose send stopped is out of para salvar at once, '
      'with its audio still stored', () async {
    final result = await stopped();
    await sessions.markCrashed('sess-1');
    await container.read(recoveryCoordinatorProvider).refresh();
    expect(unsaved(), ['sess-1']);
    server.cutShort = 1;

    await expectLater(filled(result).save(locale: 'pt'), throwsException);
    await pumpEventQueue();

    expect(unsaved(), isEmpty);
    expect(File(result.filePath).existsSync(), isTrue);
    expect(
      await container
          .read(localRecordingRepositoryProvider)
          .getPendingWebUploads(),
      hasLength(1),
    );
  });

  test('3 — a kept take whose send failed before the server knew of it stays '
      'in para salvar', () async {
    final result = await stopped();
    await sessions.markCrashed('sess-1');
    server.titleTaken = true;

    await expectLater(
      (filled(result)..retitle('Chegada ao rio')).save(locale: 'pt'),
      throwsException,
    );
    await container.read(recoveryCoordinatorProvider).refresh();

    expect(unsaved(), ['sess-1']);
    expect(
      await container
          .read(localRecordingRepositoryProvider)
          .getPendingWebUploads(),
      isEmpty,
    );
  });

  test('a send that fails while this browser cannot be read is no longer '
      'sending', () async {
    final notifier = filled(await stopped());
    await pumpEventQueue();
    server.cutShort = 1;
    (server.local as _Rows).broken = true;

    await expectLater(notifier.save(locale: 'pt'), throwsA(anything));

    expect(
      container.read(saveRecordingProvider(notifier.arg)).sending,
      isFalse,
    );
  });

  test('an audio this browser no longer holds is not sent', () async {
    final result = await stopped();
    File(result.filePath).writeAsStringSync('');

    await expectLater(
      filled(result).save(locale: 'pt'),
      throwsA(isA<ValidationException>()),
    );

    expect(server.sent, isEmpty);
    expect(await savedRows(), isEmpty);
  });

  test('1 — the genre, subcategory, register and title chosen are sent '
      'with the recording and kept with it', () async {
    final notifier = filled(await stopped())
      ..chooseGenre('g-narrative')
      ..chooseSubcategory('s-origin')
      ..chooseRegister('casual')
      ..retitle(' Chegada ao rio ');

    await notifier.save(locale: 'pt');

    expect(sentChoices(), [
      ['g-narrative', 's-origin', 'casual', 'Chegada ao rio'],
    ]);
    final row = (await savedRows()).single;
    expect(
      [row.genreId, row.subcategoryId, row.registerId, row.title],
      ['g-narrative', 's-origin', 'casual', 'Chegada ao rio'],
    );
    expect(row.automaticTitle, isNull);
  });

  test('2 — another genre drops the subcategory of the first, and a title '
      'of spaces is the date title', () async {
    final notifier = filled(await stopped())
      ..chooseGenre('g-narrative')
      ..chooseSubcategory('s-origin')
      ..chooseGenre('g-discourse')
      ..retitle('   ');

    await notifier.save(locale: 'pt');

    expect(sentChoices(), [
      ['g-discourse', 'unclassified', null, '23 nov, 14:32'],
    ]);
  });

  test('a genre or subcategory the list no longer has is not sent', () async {
    await container.read(genreNotifierProvider.notifier).fetchGenres();
    final notifier = filled(await stopped())
      ..chooseGenre('g-gone')
      ..chooseSubcategory('s-origin');
    server.lostAnswers = 1;
    await expectLater(notifier.save(locale: 'pt'), throwsException);
    server.held.clear();
    notifier
      ..chooseGenre('g-narrative')
      ..chooseSubcategory('s-gone');

    await notifier.save(locale: 'pt');

    expect(
      [for (final m in server.sent) (m.genreId, m.subcategoryId)],
      [('unclassified', 'unclassified'), ('g-narrative', 'unclassified')],
    );
  });

  test('a typed title a colleague holds is never renamed', () async {
    final result = await stopped();
    final notifier = filled(result)..retitle('Chegada ao rio');
    server.colleagueHolds('Chegada ao rio', _like);

    await expectLater(
      notifier.save(locale: 'pt'),
      throwsA(predicate(isDuplicateRecordingTitle)),
    );

    expect([for (final m in server.sent) m.title], ['Chegada ao rio']);
    expect(await savedRows(), isEmpty);
    expect(File(result.filePath).existsSync(), isTrue);
  });

  test('a reopened page keeps the choices and the title', () async {
    final result = await stopped();
    filled(result)
      ..chooseGenre('g-narrative')
      ..chooseSubcategory('s-origin')
      ..chooseRegister('casual')
      ..retitle('Chegada ao rio');
    await pumpEventQueue();

    await (await cameBack(result)).save(locale: 'pt');

    expect(sentChoices(), [
      ['g-narrative', 's-origin', 'casual', 'Chegada ao rio'],
    ]);
  });

  test('a browser that refuses to store the draft still sends the '
      'recording', () async {
    final result = await stopped();
    SharedPreferencesStorePlatform.instance = _FullStorage();
    final notifier = filled(result);

    await notifier.save(locale: 'pt');

    expect(server.sent.single.storytellerId, 'st-iraci');
    expect((await savedRows()).single.uploadStatus, 'uploaded');
  });

  test('a genre chosen before anything else is kept too', () async {
    final result = await stopped();
    final provider = saveRecordingProvider(result);
    container.listen(provider, (_, _) {});
    container.read(provider.notifier).chooseGenre('g-narrative');
    await pumpEventQueue();
    final notifier = await cameBack(result)
      ..choose('st-iraci')
      ..describe(_thirtyTwoLetters);

    await notifier.save(locale: 'pt');

    expect(server.sent.single.genreId, 'g-narrative');
  });

  group('the page', () {
    var left = 0;

    Future<void> settle(WidgetTester tester) async {
      await tester.pump();
      await tester.runAsync(() => Future<void>.delayed(Durations.short4));
      await tester.pump(Durations.long2);
    }

    Future<RecordingResult> openPage(
      WidgetTester tester, {
      double width = 1280,
      bool still = false,
      String format = 'webm',
      bool menu = false,
    }) async {
      left = 0;
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final result = (await tester.runAsync(() => stopped(format: format)))!;
      late final GoRouter router;
      Widget form(RecordingResult target) {
        final page = SaveRecordingForm(
          target: target,
          onSaved: () => router.go('/recordings'),
          onLater: () {
            left++;
            router.go('/home');
          },
          onDiscarded: () => router.go('/home'),
          onGivenBack: () => router.go('/recovery-confirm'),
        );
        return Scaffold(body: menu ? BesideMenu(child: page) : page);
      }

      router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, _) => form(result)),
          GoRoute(
            path: '/recovery-confirm',
            builder: (_, _) =>
                form(container.read(pendingRecoveryProvider)!.result),
          ),
          GoRoute(path: '/home', builder: (_, _) => const Text('Início')),
          GoRoute(
            path: '/recordings',
            builder: (_, _) => const Text('Gravações'),
          ),
        ],
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            locale: const Locale('pt'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            routerConfig: router,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: still),
              child: child!,
            ),
          ),
        ),
      );
      await settle(tester);
      return result;
    }

    Future<void> tap(WidgetTester tester, String text) async {
      await tester.runAsync(() async {
        await tester.tap(find.text(text));
        await Future<void>.delayed(Durations.short4);
      });
      await settle(tester);
    }

    Future<void> fill(WidgetTester tester, String text) async {
      await tester.enterText(find.byType(TextField).first, text);
      await settle(tester);
    }

    testWidgets('1 — Dona Iraci, 32 letters, Salvar e enviar: sent, '
        'announced, and on to Gravações', (tester) async {
      await openPage(tester);
      await tap(tester, 'Dona Iraci');
      await fill(tester, _thirtyTwoLetters);

      await tap(tester, 'Salvar e enviar');
      await pumpUntil(
        tester,
        () => find.text('Gravações').evaluate().isNotEmpty,
      );

      expectSentOnce();
      expect(find.text('Gravação salva e enviada'), findsOneWidget);
    });

    testWidgets('1 — the label under the squares names the genre by its short '
        'name', (tester) async {
      await openPage(tester);

      await tap(tester, 'Poético');

      expect(find.text('Subcategoria de Poético'), findsOneWidget);
    });

    testWidgets('1 — a storyteller chosen through Outro, not among the '
        'recent ones, shows on the page as chosen', (tester) async {
      await openPage(tester);

      await tap(tester, 'Outro');
      await tap(tester, 'Seu Benedito');

      expect(
        tester
            .widget<BigChoice>(find.widgetWithText(BigChoice, 'Seu Benedito'))
            .chosen,
        isTrue,
      );
    });

    testWidgets('the page keeps one player for the recording while it is '
        'open, and play reaches it', (tester) async {
      await openPage(tester);

      await tester.runAsync(() async {
        await tester.tap(find.byType(PlayPauseDisc));
        await Future<void>.delayed(Durations.short4);
      });
      await settle(tester);

      final [player] = players;
      verifyNever(player.dispose);
      verify(player.play).called(1);
    });

    testWidgets('an m4a recording is given to the player as audio/mp4', (
      tester,
    ) async {
      await openPage(tester, format: 'm4a');
      await settle(tester);

      expect(playedTypes, ['audio/mp4']);
    });

    testWidgets('Depois sits at the start, the recording shows its length '
        "on the kit's wave, and the description field is named", (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await openPage(tester);

      expect(tester.getCenter(find.text('Depois')).dx, lessThan(640));
      expect(find.text('3:12'), findsWidgets);
      expect(find.textContaining(RegExp(r'\d ?/ ?\d')), findsNothing);
      final wave = tester.widget<WaveformVisualizer>(
        find.byType(WaveformVisualizer),
      );
      expect(
        [for (final a in wave.amplitudes!.take(3)) 2 + a * 26],
        [closeTo(10.92, 0.01), closeTo(7.84, 0.01), closeTo(19.32, 0.01)],
      );
      expect(
        tester.getSemantics(find.byType(EditableText).first),
        isSemantics(label: 'Descrição', isTextField: true),
      );
      semantics.dispose();
    });

    testWidgets('2 — with no storyteller, or 19 letters, Salvar e enviar '
        'is off and nothing is sent', (tester) async {
      await openPage(tester);
      await fill(tester, _thirtyTwoLetters);
      await tap(tester, 'Salvar e enviar');

      await tap(tester, 'Dona Iraci');
      await fill(tester, 'a' * 19);
      await tap(tester, 'Salvar e enviar');

      expect(server.sent, isEmpty);
      expect(
        tester
            .widget<AppButton>(
              find.widgetWithText(AppButton, 'Salvar e enviar'),
            )
            .onPressed,
        isNull,
      );
    });

    double pageTop(WidgetTester tester) => tester
        .getTopLeft(
          find
              .descendant(
                of: find.byType(SingleChildScrollView),
                matching: find.byType(Column),
              )
              .first,
        )
        .dy;

    testWidgets('on a wide window the page starts about 40 below the top', (
      tester,
    ) async {
      await openPage(tester);

      expect(pageTop(tester), 36);
    });

    testWidgets('on a narrow window the page starts at the top as before', (
      tester,
    ) async {
      await openPage(tester, width: 390);

      expect(pageTop(tester), 0);
    });

    (double, double, double) edges(WidgetTester tester) => (
      tester.getTopLeft(find.widgetWithText(AppButton, 'Depois')).dx,
      tester.getTopLeft(find.text('Quem contou?')).dx,
      tester.getTopRight(find.byType(SectionHeader)).dx,
    );

    testWidgets('at 1920 px the page is centred in the 1100 px frame', (
      tester,
    ) async {
      await openPage(tester, width: 1920, menu: true);

      expect(edges(tester), (618, 618, 1566));
    });

    testWidgets('a page just wider than 1140 px centres the block in the '
        'frame\'s own sides', (tester) async {
      await openPage(tester, width: 1408, menu: true);

      expect(edges(tester), (362, 362, 1310));
    });

    for (final (width, end) in [
      (1099.0, 1067.0),
      (1280.0, 1228.0),
      (1388.0, 1228.0),
    ]) {
      testWidgets('at $width px the page stays at the start', (tester) async {
        await openPage(tester, width: width, menu: true);

        expect(edges(tester), (280, 280, end));
      });
    }

    testWidgets('a window too narrow for two columns puts the recording '
        'under the description', (tester) async {
      await openPage(tester, width: 640);

      expect(tester.takeException(), isNull);
      expect(
        tester.getTopLeft(find.text('A gravação')).dy,
        greaterThan(tester.getBottomLeft(find.byType(TextField).first).dy),
      );
    });

    Future<void> scrollAndTap(WidgetTester tester, String text) async {
      await tester.ensureVisible(find.text(text));
      await tester.pump();
      await tap(tester, text);
    }

    Future<void> sendFilled(
      WidgetTester tester, {
      String until = 'Gravações',
    }) async {
      await scrollAndTap(tester, 'Dona Iraci');
      await fill(tester, _thirtyTwoLetters);
      await scrollAndTap(tester, 'Salvar e enviar');
      await pumpUntil(tester, () => find.text(until).evaluate().isNotEmpty);
    }

    testWidgets('1 — Narrativa, História de origem, Informal and a title are '
        'what the uploader is asked with', (tester) async {
      await openPage(tester);
      await scrollAndTap(tester, 'Narrativa');
      await scrollAndTap(tester, 'História de Origem / Criação');
      await scrollAndTap(tester, 'Informal');
      await tester.enterText(find.byType(TextField).last, 'Chegada ao rio');
      await settle(tester);

      await sendFilled(tester);

      expect(sentChoices(), [
        ['g-narrative', 's-origin', 'casual', 'Chegada ao rio'],
      ]);
    });

    testWidgets('2 — a genre and no subcategory is sent as that genre with '
        'subcategory unclassified', (tester) async {
      await openPage(tester);
      await scrollAndTap(tester, 'Narrativa');

      await sendFilled(tester);

      expect(sentChoices(), [
        ['g-narrative', 'unclassified', null, '23 nov, 14:32'],
      ]);
    });

    testWidgets('2 — a second tap unchooses a genre, a subcategory and a '
        'register', (tester) async {
      await openPage(tester);
      await scrollAndTap(tester, 'Narrativa');
      await scrollAndTap(tester, 'História de Origem / Criação');
      await scrollAndTap(tester, 'História de Origem / Criação');
      await scrollAndTap(tester, 'Informal');
      await scrollAndTap(tester, 'Informal');
      await scrollAndTap(tester, 'Narrativa');

      await sendFilled(tester);

      expect(sentChoices(), [
        ['unclassified', 'unclassified', null, '23 nov, 14:32'],
      ]);
    });

    testWidgets('the subcategories show only once a genre is chosen, and are '
        'those of that genre', (tester) async {
      await openPage(tester);
      expect(find.textContaining('Subcategoria de'), findsNothing);

      await scrollAndTap(tester, 'Narrativa');
      expect(find.text('Subcategoria de Narrativa'), findsOneWidget);
      expect(find.text('História de Origem / Criação'), findsOneWidget);

      await scrollAndTap(tester, 'Discurso');
      expect(find.text('Subcategoria de Narrativa'), findsNothing);
      expect(find.text('Subcategoria de Discurso'), findsOneWidget);
      expect(find.text('História de Origem / Criação'), findsNothing);
    });

    testWidgets('wrapped rows of choices show 10 apart and each keeps a 44 '
        'touch height', (tester) async {
      await openPage(tester);
      final choices = find.descendant(
        of: find.widgetWithText(AppLabelled, 'Como foi a fala'),
        matching: find.byType(AppFilterChoice),
      );
      Iterable<Rect> rects(Type part) => [
        for (var i = 0; i < choices.evaluate().length; i++)
          tester.getRect(
            find.descendant(of: choices.at(i), matching: find.byType(part)),
          ),
      ];

      final chips = rects(CustomPaint);
      final tops = {for (final r in chips) r.top}.toList()..sort();
      expect(tops.length, greaterThan(1));
      final firstRow = chips.firstWhere((r) => r.top == tops[0]);
      expect(tops[1] - firstRow.bottom, 10);
      expect({for (final r in rects(Pressable)) r.height}, {44});
    });

    testWidgets('an empty title field offers the date title', (tester) async {
      await openPage(tester);

      expect(find.text('23 nov, 14:32'), findsOneWidget);
    });

    testWidgets('a title kept for later is in the field when the page opens '
        'again', (tester) async {
      await const ConfirmationDraftStore().write(
        'u1',
        '${docs.path}/recording_sess-1.webm',
        const ConfirmationDraft(
          title: 'Chegada ao rio',
          description: '',
          storytellerId: null,
        ),
      );

      await openPage(tester);

      expect(find.text('Chegada ao rio'), findsOneWidget);
    });

    testWidgets('3 — after three refusals of its name the page stays filled '
        'and says so', (tester) async {
      final result = await openPage(tester);
      server.titleTaken = true;
      await tap(tester, 'Dona Iraci');
      await fill(tester, _thirtyTwoLetters);

      await tap(tester, 'Salvar e enviar');

      expect(server.sent, hasLength(3));
      expect(
        find.text('Já existe uma gravação com esse nome. Escolha outro.'),
        findsOneWidget,
      );
      expect(find.text(_thirtyTwoLetters), findsOneWidget);
      expect(
        container.read(saveRecordingProvider(result)).storytellerId,
        'st-iraci',
      );
      expect(File(result.filePath).existsSync(), isTrue);
    });

    testWidgets('4 — Depois sends nothing and keeps the audio and what was '
        'typed in para salvar', (tester) async {
      final result = await openPage(tester);
      await tap(tester, 'Dona Iraci');
      await fill(tester, _thirtyTwoLetters);

      await tester.runAsync(() async {
        await tester.tap(
          find.bySemanticsLabel(
            'Depois. A gravação fica em «para salvar», neste navegador',
          ),
        );
        await Future<void>.delayed(Durations.short4);
      });
      await pumpUntil(tester, () => left == 1);

      expect(server.sent, isEmpty);
      expect(unsaved(), contains('sess-1'));
      expect(File(result.filePath).existsSync(), isTrue);
      final draft = await tester.runAsync(
        () => const ConfirmationDraftStore().read('u1', result.filePath),
      );
      expect(
        [draft?.storytellerId, draft?.description],
        ['st-iraci', _thirtyTwoLetters],
      );
    });

    testWidgets('5 — Descartar, then Desfazer within 6 s: the page is back '
        'with its audio', (tester) async {
      final result = await openPage(tester);
      await tap(tester, 'Descartar');
      expect(find.text('Início'), findsOneWidget);
      expect(unsaved(), isNot(contains('sess-1')));

      await tap(tester, 'Desfazer');
      await pumpUntil(
        tester,
        () => find.text('Salvar e enviar').evaluate().isNotEmpty,
      );
      await tester.pump(MotionScale.noticeStayAction);
      await settle(tester);

      expect(
        container.read(pendingRecoveryProvider)?.result.filePath,
        result.filePath,
      );
      expect(File(result.filePath).existsSync(), isTrue);
    });

    testWidgets('5 — Descartar with no Desfazer: the audio leaves this browser '
        'once the notice closes', (tester) async {
      final result = await openPage(tester);
      await tap(tester, 'Descartar');
      await tester.pump(MotionScale.noticeStayAction - Durations.long2 * 2);
      await settle(tester);
      expect(find.text('Desfazer'), findsOneWidget);
      expect(File(result.filePath).existsSync(), isTrue);

      await tester.pump(MotionScale.noticeStayAction);
      await settle(tester);
      await pumpUntil(tester, () => !File(result.filePath).existsSync());

      expect(find.text('Desfazer'), findsNothing);
    });

    testWidgets('Desfazer with motion off still gives the audio back', (
      tester,
    ) async {
      final result = await openPage(tester, still: true);
      await tap(tester, 'Descartar');

      await tap(tester, 'Desfazer');
      await pumpUntil(
        tester,
        () => find.text('Salvar e enviar').evaluate().isNotEmpty,
      );
      await tester.pump(MotionScale.noticeStayAction);
      await settle(tester);

      expect(File(result.filePath).existsSync(), isTrue);
    });

    testWidgets('while sending, the page says so, and Salvar e enviar, '
        'Depois and Descartar are off until it is sent', (tester) async {
      final result = await openPage(tester);
      await tap(tester, 'Dona Iraci');
      await fill(tester, _thirtyTwoLetters);
      server.answer = Completer<void>();

      await tap(tester, 'Salvar e enviar');

      VoidCallback? pressOf<T extends Widget>(String label) {
        final widget = tester.widget(find.widgetWithText(T, label));
        return widget is AppButton
            ? widget.onPressed
            : (widget as AppWordButton).onPressed;
      }

      expect(
        [pressOf<AppButton>('Enviando 42%'), pressOf<AppButton>('Depois')],
        [null, null],
      );
      final sending = find.widgetWithText(AppButton, 'Enviando 42%');
      expect(tester.widget<AppButton>(sending).sign, isNull);
      expect(
        find.text('Se fechar a aba, você continua depois em Gravações.'),
        findsOneWidget,
      );
      expect(find.text('Descartar'), findsNothing);
      await tap(tester, 'Enviando 42%');
      await tester.runAsync(() async {
        await tester.tap(
          find.bySemanticsLabel(
            'Depois. A gravação fica em «para salvar», neste navegador',
          ),
        );
        await Future<void>.delayed(Durations.short4);
      });
      await settle(tester);

      expect(find.text('Gravação salva e enviada'), findsNothing);
      expect([left, server.sent.length], [0, 1]);
      expect(File(result.filePath).existsSync(), isTrue);

      server.answer!.complete();
      await pumpUntil(
        tester,
        () => find.text('Gravações').evaluate().isNotEmpty,
      );
      expect(find.text('Gravação salva e enviada'), findsOneWidget);
    });

    testWidgets('1 — a send that stops at 42% needs you and keeps the audio '
        'and the answers, and Tentar de novo sends it from there', (
      tester,
    ) async {
      final result = await openPage(tester);
      await scrollAndTap(tester, 'Narrativa');
      await scrollAndTap(tester, 'História de Origem / Criação');
      await scrollAndTap(tester, 'Informal');
      await tester.enterText(find.byType(TextField).last, 'Chegada ao rio');
      server.cutShort = 1;

      await sendFilled(tester, until: 'Precisa de você');

      expect(
        find.text(
          'O envio parou em 42%. O áudio está guardado neste navegador.',
        ),
        findsOneWidget,
      );
      expect(find.widgetWithText(AppWordButton, 'Descartar'), findsOneWidget);
      expect(find.textContaining('Falha no envio'), findsNothing);
      final row = (await tester.runAsync(savedRows))!.single;
      expect(
        [row.uploadStatus, row.localFilePath],
        ['web_uploading', result.filePath],
      );
      expect(File(result.filePath).existsSync(), isTrue);
      await scrollAndTap(tester, 'Tentar de novo');
      await pumpUntil(
        tester,
        () => find.text('Gravações').evaluate().isNotEmpty,
      );

      expect(find.text('Gravação salva e enviada'), findsOneWidget);
      expect(server.bytes.last, 'audio'.codeUnits);
      expect(server.mine, [
        [
          'Chegada ao rio',
          'g-narrative',
          's-origin',
          'casual',
          'st-iraci',
          _thirtyTwoLetters,
        ],
      ]);
      expect(
        [for (final r in (await tester.runAsync(savedRows))!) r.uploadStatus],
        ['uploaded'],
      );
    });

    Future<RecordingResult> stopSend(
      WidgetTester tester, {
      bool twice = false,
    }) async {
      final result = await openPage(tester);
      server.cutShort = 1;
      await sendFilled(tester, until: 'Precisa de você');
      if (twice) {
        server.held.add(server._with(server.held.single, id: 'srv-0'));
        await tester.runAsync(
          () => server.local.upsertRecording(
            LocalRecordingsCompanion.insert(
              id: webShadowRecordingId('srv-0'),
              projectId: _projectId,
              genreId: 'g',
              localFilePath: result.filePath,
              serverId: const Value('srv-0'),
              userId: const Value('u1'),
              uploadStatus: const Value('web_uploading'),
              recordedAt: DateTime(2026),
            ),
          ),
        );
      }
      await scrollAndTap(tester, 'Descartar');
      expect(find.text('Envio descartado'), findsOneWidget);
      expect(find.text('Início'), findsOneWidget);
      return result;
    }

    Future<void> noticeGone(WidgetTester tester) async {
      await tester.pump(MotionScale.noticeStayAction + Durations.long2);
      await settle(tester);
    }

    Future<List<String>> webSends() async => [
      for (final r
          in await container
              .read(localRecordingRepositoryProvider)
              .getPendingWebUploads())
        r.localFilePath,
    ];

    testWidgets('2, 3 — Descartar a stopped send with no Desfazer: every '
        'recording its sends made leaves the server, then the rows and the '
        'audio leave this browser', (tester) async {
      final result = await stopSend(tester, twice: true);

      await noticeGone(tester);
      await pumpUntil(tester, () => !File(result.filePath).existsSync());

      expect(server.rowsAtDelete, [2, 1]);
      expect(server.held, isEmpty);
      expect(await tester.runAsync(webSends), isEmpty);
    });

    testWidgets(
      '2 — a stopped send finished elsewhere while «Envio descartado» '
      'shows is left on the server',
      (tester) async {
        await stopSend(tester);
        await tester.runAsync(
          () => server.local.deleteRecording(webShadowRecordingId('srv-1')),
        );

        await noticeGone(tester);
        await settle(tester);

        expect(server.rowsAtDelete, isEmpty);
        expect(server.held, hasLength(1));
      },
    );

    testWidgets('2 — Descartar then Desfazer: the row and the audio stay and '
        'the form shows the stopped send again', (tester) async {
      final result = await stopSend(tester);

      await tap(tester, 'Desfazer');
      await pumpUntil(
        tester,
        () => find.text('Precisa de você').evaluate().isNotEmpty,
      );
      await noticeGone(tester);

      expect(find.text('Tentar de novo'), findsOneWidget);
      expect(File(result.filePath).existsSync(), isTrue);
      expect(await tester.runAsync(webSends), [result.filePath]);
      expect(server.held, hasLength(1));
    });

    testWidgets('3 — when the server cannot be reached the discard does not '
        'go through and nothing leaves this browser', (tester) async {
      final result = await stopSend(tester);
      server.deletesFail = true;

      await noticeGone(tester);
      await pumpUntil(
        tester,
        () => find.text('Falha ao excluir gravação').evaluate().isNotEmpty,
      );

      expect(File(result.filePath).existsSync(), isTrue);
      expect(await tester.runAsync(webSends), [result.filePath]);
      expect(server.held, hasLength(1));
      expect(unsaved(), isEmpty);

      final back = await tester.runAsync(
        () => container
            .read(interruptedSessionsNotifierProvider.notifier)
            .save('sess-1'),
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            locale: const Locale('pt'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Scaffold(
              body: SaveRecordingForm(
                target: back!,
                onSaved: () {},
                onLater: () {},
                onDiscarded: () {},
                onGivenBack: () {},
              ),
            ),
          ),
        ),
      );
      await pumpUntil(
        tester,
        () => find.text('Precisa de você').evaluate().isNotEmpty,
      );
      expect(find.text('Tentar de novo'), findsOneWidget);
      expect(find.text('Descartar'), findsOneWidget);
    });

    testWidgets('Salvar e enviar right after Descartar sends nothing', (
      tester,
    ) async {
      await openPage(tester);
      await tap(tester, 'Dona Iraci');
      await fill(tester, _thirtyTwoLetters);

      await tester.runAsync(() async {
        await tester.tap(find.text('Descartar'));
        await tester.tap(find.text('Salvar e enviar'));
        await Future<void>.delayed(Durations.short4);
      });
      await settle(tester);

      expect(server.sent, isEmpty);
      expect(find.text('Gravação descartada'), findsOneWidget);
    });
  });
}
