import 'dart:async';
import 'dart:io';

import 'package:cross_file/cross_file.dart';
import 'package:desktop_drop/desktop_drop.dart';
import 'package:drift/native.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;

import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/database/database_provider.dart';
import 'package:oral_collector/core/errors/app_exception.dart';
import 'package:oral_collector/core/platform/ffmpeg_ops.dart';
import 'package:oral_collector/core/platform/file_source.dart';
import 'package:oral_collector/core/theme/tokens.dart';
import 'package:oral_collector/features/genre/domain/entities/genre.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_notifier.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_state.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_notifier.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_state.dart';
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/data/repositories/local_recording_repository.dart';
import 'package:oral_collector/features/recording/data/services/audio_probe.dart';
import 'package:oral_collector/features/recording/data/services/direct_recording_uploader.dart';
import 'package:oral_collector/features/recording/presentation/file_import_screen.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/imported_together_provider.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recordings_list_notifier.dart';
import 'package:oral_collector/features/recording/presentation/widgets/import_drop_zone.dart';
import 'package:oral_collector/features/recording/presentation/widgets/web_import_drop.dart';
import 'package:oral_collector/features/recording/presentation/widgets/web_import_entry.dart';
import 'package:oral_collector/features/storyteller/domain/entities/storyteller.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/project_storytellers_notifier.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/project_storytellers_state.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/l10n/app_localizations_en.dart';
import 'package:oral_collector/shared/widgets/app_button.dart';
import 'package:oral_collector/shared/widgets/app_disc.dart';
import 'package:oral_collector/shared/widgets/app_filter_choice.dart';
import 'package:oral_collector/shared/widgets/app_labelled.dart';
import 'package:oral_collector/shared/widgets/app_pick_field.dart';
import 'package:oral_collector/shared/widgets/app_tile.dart';
import 'package:oral_collector/shared/widgets/app_window.dart';
import 'package:oral_collector/shared/widgets/big_choice.dart';
import 'package:oral_collector/shared/widgets/brush_sign.dart';
import 'package:oral_collector/shared/widgets/round_button.dart';
import 'package:oral_collector/shared/widgets/screen_header.dart';
import 'package:oral_collector/shared/widgets/section_header.dart';
import 'package:oral_collector/shared/widgets/still_rows.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/pump_until.dart';
import '../../../support/system_ffmpeg.dart';
import '../../../support/wide_page.dart';

const _projectId = 'proj-1';

class _FakeProjectNotifier extends ProjectNotifier {
  @override
  ProjectState build() => const ProjectState(
    activeProject: Project(id: _projectId, name: 'P', languageId: 'l1'),
  );
}

class _FakeSyncNotifier extends SyncNotifier {
  _FakeSyncNotifier([this._online = false]);

  final bool _online;

  @override
  SyncState build() => SyncState(isOnline: _online);

  void connect() => state = const SyncState(isOnline: true);

  @override
  Future<void> processQueue() async {}
}

class _FakeRecordingsList extends RecordingsListNotifier {
  @override
  Future<void> fetchRecordings() async {}
}

Storyteller _teller(String id, String name) => Storyteller(
  id: id,
  projectId: _projectId,
  name: name,
  sex: StorytellerSex.female,
  age: 72,
  location: 'Rio das Cobras',
  externalAcceptanceConfirmed: true,
  createdAt: DateTime(2026),
);

class _Genres extends GenreNotifier {
  @override
  GenreState build() => GenreState(
    lastFetched: DateTime(2026),
    genres: const [
      Genre(
        id: 'narrative',
        name: 'Narrative',
        subcategories: [
          Subcategory(
            id: 'personal',
            genreId: 'narrative',
            name: 'Personal Account / Testimony',
          ),
        ],
      ),
      Genre(id: 'poetic', name: 'Poetic / Song'),
      Genre(id: 'unclassified', name: 'Unclassified'),
    ],
  );
}

class _Tellers extends ProjectStorytellersNotifier {
  @override
  ProjectStorytellersState build() => ProjectStorytellersState(
    projectId: _projectId,
    storytellers: [_teller('iraci', 'Dona Iraci')],
  );

  @override
  Future<void> fetch(String projectId) async {}
}

class _UnreadTellers extends ProjectStorytellersNotifier {
  _UnreadTellers(this._error);

  final Object? _error;
  int _fetches = 0;

  @override
  ProjectStorytellersState build() =>
      ProjectStorytellersState(projectId: _projectId, error: _error);

  @override
  Future<void> fetch(String projectId) async {
    if (_fetches++ == 0) return;
    state = ProjectStorytellersState(
      projectId: _projectId,
      storytellers: [_teller('iraci', 'Dona Iraci')],
    );
  }
}

class _Picker extends FilePicker {
  _Picker(this.paths, {this.gate, this.fails = 0});

  final List<String> paths;
  final Future<void>? gate;
  final int fails;
  int calls = 0;

  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    bool allowCompression = true,
    int compressionQuality = 30,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async {
    calls++;
    await gate;
    if (calls <= fails) throw PlatformException(code: 'unknown_path');
    if (paths.isEmpty) return null;
    return FilePickerResult([
      for (final path in paths)
        PlatformFile(
          path: path,
          name: path.split('/').last,
          size: File(path).lengthSync(),
        ),
    ]);
  }
}

class _Repo extends LocalRecordingRepository {
  _Repo(super.db, this.beforeInsert);

  final FutureOr<void> Function(String? title) beforeInsert;

  @override
  Future<void> insertRecording(LocalRecordingsCompanion data) async {
    await beforeInsert(data.title.value);
    await super.insertRecording(data);
  }
}

class _Uploader extends Fake implements DirectRecordingUploader {
  _Uploader({this.hold, this.failsOnce, this.detailsFail});

  final Map<String, Future<void>>? hold;
  String? failsOnce;
  final String? detailsFail;
  final sent = <DirectUploadMetadata>[];
  final refuses = <String>{};
  String? offlineAt;
  final created = <String?, DateTime>{};

  @override
  Future<String> upload({
    required FileSource source,
    required DirectUploadMetadata meta,
    void Function(int sent, int total)? onProgress,
    void Function()? onDetailsNotSaved,
  }) async {
    onProgress?.call(0, source.length);
    await hold?[meta.title];
    final held = created[meta.title];
    if (held != null && held != meta.recordedAt) {
      throw const ConflictException(code: kDuplicateRecordingTitleCode);
    }
    created[meta.title] = meta.recordedAt;
    if (meta.title == offlineAt) throw http.ClientException('offline');
    if (refuses.contains(meta.title)) throw Exception('refused');
    if (meta.title == failsOnce) {
      failsOnce = null;
      throw Exception('refused');
    }
    if (meta.title == detailsFail) onDetailsNotSaved?.call();
    sent.add(meta);
    return 'server-${sent.length}';
  }
}

void main() {
  final l10nEn = AppLocalizationsEn();
  final sources = Directory.systemTemp.createTempSync('eng3190_');
  final wav = '${sources.path}/relato-aldeia.wav';
  final m4a = '${sources.path}/canto-roca.m4a';
  final wma = '${sources.path}/a.wma';
  final mulaw = '${sources.path}/c.wav';
  final adpcm = '${sources.path}/gravador.wav';
  final huge = '${sources.path}/entrevista.wav';
  late AppDatabase db;

  setUpAll(() async {
    await runSystemFFmpeg('-y -f lavfi -i "sine=duration=1" "$wav"');
    await writeToneM4a(m4a, seconds: 2);
    await runSystemFFmpeg(
      '-y -f lavfi -i "sine=duration=1" -c:a pcm_mulaw "$mulaw"',
    );
    await runSystemFFmpeg(
      '-y -f lavfi -i "sine=duration=1" -c:a adpcm_ms "$adpcm"',
    );
    File(wma).writeAsStringSync('wma');
    File(huge).openSync(mode: FileMode.write)
      ..truncateSync(2000000001)
      ..closeSync();
  });

  tearDownAll(() => sources.deleteSync(recursive: true));

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    final docs = sources.createTempSync('docs_');
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (_) async => docs.path);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
  });

  Future<GoRouter> openImport(
    WidgetTester tester,
    List<String> chosen, {
    LocalRecordingRepository? repo,
    FilePicker? picker,
    bool choose = true,
    String? playerOpens,
    Future<bool> Function(String input, String output)? compress,
    _Uploader? uploader,
    ProjectStorytellersNotifier Function()? tellers,
    bool online = false,
    bool menu = false,
    Future<void>? probing,
  }) async {
    FilePicker.platform = picker ?? _Picker(chosen);
    final router = GoRouter(
      initialLocation: '/recordings',
      routes: [
        GoRoute(path: '/recordings', builder: (_, _) => const Text('list')),
        GoRoute(
          path: '/import-file',
          builder: (_, _) => const FileImportScreen(),
        ),
        GoRoute(
          path: '/project/:projectId/storytellers/new',
          builder: (context, _) => TextButton(
            onPressed: () => context.pop(_teller('teresa', 'Dona Teresa')),
            child: const Text('save teller'),
          ),
        ),
        GoRoute(
          path: '/recording/:id',
          builder: (_, state) => Text(
            'ficha ${state.pathParameters['id']} '
            '${state.uri.queryParameters['open']}',
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        projectNotifierProvider.overrideWith(_FakeProjectNotifier.new),
        syncNotifierProvider.overrideWith(() => _FakeSyncNotifier(online)),
        recordingsListNotifierProvider.overrideWith(_FakeRecordingsList.new),
        localRecordingRepositoryProvider.overrideWithValue(
          repo ?? LocalRecordingRepository(db),
        ),
        audioProbeProvider.overrideWithValue(
          AudioProbe(
            player:
                ({required source, required extension, required mime}) async {
                  await probing;
                  return extension == playerOpens
                      ? const AudioProbeResult(
                          durationSeconds: 1,
                          playable: true,
                        )
                      : const AudioProbeResult();
                },
          ),
        ),
        if (uploader != null) ...[
          isWebPlatformProvider.overrideWithValue(true),
          directRecordingUploaderProvider.overrideWithValue(uploader),
          genreNotifierProvider.overrideWith(_Genres.new),
          projectStorytellersNotifierProvider.overrideWith(
            tellers ?? _Tellers.new,
          ),
        ],
        compressToM4aProvider.overrideWithValue(
          compress ??
              (input, output) =>
                  compressToM4a(input, output, runner: runSystemFFmpeg),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: router,
          builder: menu ? (context, child) => BesideMenu(child: child!) : null,
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
        ),
      ),
    );
    unawaited(router.push('/import-file'));
    await tester.pumpAndSettle();
    if (choose) await tester.tap(find.text(l10nEn.import_chooseFiles));
    return router;
  }

  Future<void> waitFor(WidgetTester tester, String text) async {
    await pumpUntil(tester, () => find.text(text).evaluate().isNotEmpty);
    await tester.pumpAndSettle();
    expect(find.text(text), findsOneWidget);
  }

  Future<List<LocalRecording>> rows(WidgetTester tester) async =>
      (await tester.runAsync(() => db.select(db.localRecordings).get()))!;

  testWidgets('chosen files enter the list at once without a ficha', (
    tester,
  ) async {
    await openImport(tester, [wav, m4a]);
    await waitFor(tester, l10nEn.import_importedCount(2));

    expect(find.text('list'), findsOneWidget);
    final written = await rows(tester);
    for (final r in written) {
      expect(r.projectId, _projectId);
      expect([r.genreId, r.subcategoryId], ['unclassified', 'unclassified']);
      expect([
        r.registerId,
        r.storytellerId,
        r.description,
      ], everyElement(null));
      expect(r.uploadStatus, 'local');
      expect(File(r.localFilePath).existsSync(), isTrue);
    }
    expect(
      {for (final r in written) r.title: r.format},
      {'relato-aldeia': 'm4a', 'canto-roca': 'm4a'},
    );
    expect(
      ProviderScope.containerOf(
        tester.element(find.text('list')),
      ).read(importedTogetherProvider).map((ids) => ids.toSet()),
      [
        {for (final r in written) r.id},
      ],
    );

    await tester.tap(find.text(l10nEn.recording_completeFicha));
    await tester.pumpAndSettle();
    expect(find.text('ficha ${written.first.id} ficha'), findsOneWidget);
  });

  testWidgets('the picker opens only from the button and cancelling stays', (
    tester,
  ) async {
    final picker = _Picker([]);
    await openImport(tester, [], picker: picker, choose: false);
    expect(picker.calls, 0);
    expect(find.text(l10nEn.import_introTitle), findsOneWidget);

    await tester.tap(find.text(l10nEn.import_chooseFiles));
    await tester.pumpAndSettle();
    expect(picker.calls, 1);
    expect(find.text(l10nEn.import_introTitle), findsOneWidget);
    expect(find.text('list'), findsNothing);
  });

  testWidgets('a second tap while the picker is open does not open another', (
    tester,
  ) async {
    final gate = Completer<void>();
    final picker = _Picker([m4a], gate: gate.future);
    await openImport(tester, [], picker: picker);
    await tester.tap(find.text(l10nEn.import_chooseFiles));
    await tester.pump();
    expect(picker.calls, 1);

    gate.complete();
    await waitFor(tester, l10nEn.import_importedCount(1));
    expect(find.text('list'), findsOneWidget);
  });

  testWidgets('one file is announced in the singular', (tester) async {
    await openImport(tester, [m4a]);
    await waitFor(tester, l10nEn.import_importedCount(1));
  });

  testWidgets('leaving the screen mid-import still writes every file', (
    tester,
  ) async {
    final gate = Completer<void>();
    var held = false;
    final repo = _Repo(db, (title) {
      if (title != 'canto-roca') return null;
      held = true;
      return gate.future;
    });
    final router = await openImport(tester, [m4a, wav], repo: repo);
    await pumpUntil(tester, () => held);
    router.pop();
    await tester.pumpAndSettle();
    gate.complete();
    await waitFor(tester, l10nEn.import_importedCount(2));

    expect(find.text('list'), findsOneWidget);
    expect((await rows(tester)).map((r) => r.title).toSet(), {
      'canto-roca',
      'relato-aldeia',
    });
  });

  for (final leave in [false, true]) {
    testWidgets('a failed write keeps the first file; retry writes only the '
        'second${leave ? ' after leaving the screen' : ''}', (tester) async {
      var failed = false;
      final repo = _Repo(db, (title) {
        if (title != 'canto-roca' || failed) return;
        failed = true;
        throw const FileSystemException('No space left on device');
      });
      final third = File(m4a).copySync('${sources.path}/terceiro.m4a').path;
      final router = await openImport(tester, [wav, m4a, third], repo: repo);
      await waitFor(tester, l10nEn.import_writeFailed('canto-roca.m4a'));
      final kept = (await rows(tester)).single;
      expect(kept.title, 'relato-aldeia');

      if (leave) {
        router.pop();
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text(l10nEn.common_retry));
      await tester.pump();
      expect(find.text(l10nEn.import_chooseFiles), findsNothing);
      await waitFor(tester, l10nEn.import_importedCount(3));

      final written = await rows(tester);
      expect(written, hasLength(3));
      expect(
        {for (final r in written) r.title: r.id},
        {
          'relato-aldeia': kept.id,
          'canto-roca': isNotNull,
          'terceiro': anything,
        },
      );
    });
  }

  testWidgets('a retry while another save runs writes nothing twice', (
    tester,
  ) async {
    final gate = Completer<void>();
    var cantoWrites = 0;
    final repo = _Repo(db, (title) {
      if (title != 'canto-roca') return null;
      cantoWrites++;
      if (cantoWrites == 1) {
        throw const FileSystemException('No space left on device');
      }
      return cantoWrites == 2 ? gate.future : null;
    });
    await openImport(tester, [wav, m4a], repo: repo);
    await waitFor(tester, l10nEn.common_retry);

    final third = File(m4a).copySync('${sources.path}/terceiro.m4a').path;
    FilePicker.platform = _Picker([third]);
    await tester.tap(find.text(l10nEn.import_chooseFiles));
    await pumpUntil(tester, () => cantoWrites == 2);
    await tester.tap(find.text(l10nEn.common_retry));
    gate.complete();
    await waitFor(tester, l10nEn.import_importedCount(3));

    expect((await rows(tester)).map((r) => r.title).toList()..sort(), [
      'canto-roca',
      'relato-aldeia',
      'terceiro',
    ]);
  });

  testWidgets('a failed picker stays, and retry opens it again', (
    tester,
  ) async {
    final picker = _Picker([m4a], fails: 1);
    await openImport(tester, [], picker: picker);
    await waitFor(tester, l10nEn.import_pickFailed);
    expect(find.text(l10nEn.import_chooseFiles), findsOneWidget);

    await tester.tap(find.text(l10nEn.common_retry));
    await waitFor(tester, l10nEn.import_importedCount(1));
    expect(picker.calls, 2);
    expect(await rows(tester), hasLength(1));
  });

  testWidgets('a drop while another is being read is not read too', (
    tester,
  ) async {
    await openImport(tester, [], choose: false);
    final zone = tester.widget<ImportDropZone>(find.byType(ImportDropZone));
    zone.onFilesDropped([XFile(wma)]);
    zone.onFilesDropped([XFile(wma)]);
    await waitFor(tester, l10nEn.import_didNotOpen(1, 'a.wma'));
    await tester.pump(MotionScale.noticeStay);
    await tester.pumpAndSettle();
    expect(find.text(l10nEn.import_didNotOpen(1, 'a.wma')), findsNothing);
  });

  testWidgets('each kind of refusal is named in turn and the others enter', (
    tester,
  ) async {
    await openImport(tester, [wma, huge, mulaw, m4a]);
    for (final sentence in [
      l10nEn.import_didNotOpen(1, 'a.wma'),
      l10nEn.import_cannotPlay(1, 'c.wav'),
      l10nEn.import_tooLarge(1, 'entrevista.wav'),
    ]) {
      await waitFor(tester, sentence);
      await tester.pump(MotionScale.noticeStay);
      await tester.pumpAndSettle();
    }
    await waitFor(tester, l10nEn.import_importedCount(1));
    expect((await rows(tester)).single.title, 'canto-roca');
    await tester.pump(MotionScale.noticeStayAction);
    await tester.pumpAndSettle();
  });

  testWidgets('a WAV that plays only once converted enters', (tester) async {
    await openImport(tester, [adpcm], playerOpens: 'm4a');
    await waitFor(tester, l10nEn.import_importedCount(1));
    expect((await rows(tester)).single.format, 'm4a');
  });

  testWidgets('leaving while a file is judged converts no other', (
    tester,
  ) async {
    final gate = Completer<bool>();
    var conversions = 0;
    final router = await openImport(
      tester,
      [adpcm, mulaw],
      compress: (input, output) {
        conversions++;
        return gate.future;
      },
    );
    await pumpUntil(tester, () => conversions == 1);
    router.pop();
    await tester.pumpAndSettle();
    gate.complete(false);
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(() => Future<void>.delayed(Durations.short1));
      await tester.pump(Durations.short1);
    }

    expect(conversions, 1);
    expect(await rows(tester), isEmpty);
  });

  testWidgets('off the web at 1366 x 1024 the page is 1100 px in the middle', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1366, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await openImport(tester, [], choose: false);

    final header = tester.getRect(find.byType(ScreenHeader));
    expect((header.left, header.right), (121, 1261));
    final button = tester.getRect(find.byType(AppButton));
    expect((button.left, button.right), (141, 1241));
  });

  testWidgets('a choice where nothing enters stays on the screen', (
    tester,
  ) async {
    await openImport(tester, [huge]);
    await waitFor(tester, l10nEn.import_tooLarge(1, 'entrevista.wav'));

    expect(find.text(l10nEn.import_chooseFiles), findsOneWidget);
    expect(find.text('list'), findsNothing);
    expect(await rows(tester), isEmpty);
    await tester.pump(MotionScale.noticeStay);
    await tester.pumpAndSettle();
  });

  group('on the web', () {
    const told = 'Grandmother Ama retells the flood story at dusk.';

    Future<_Uploader> dropOnWeb(
      WidgetTester tester,
      int count, {
      Map<String, Future<void>>? hold,
      String? failsOnce,
      String? detailsFail,
      ProjectStorytellersNotifier Function()? tellers,
      bool online = false,
      bool menu = false,
      Future<void>? probing,
    }) async {
      final uploader = _Uploader(
        hold: hold,
        failsOnce: failsOnce,
        detailsFail: detailsFail,
      );
      await openImport(
        tester,
        [],
        choose: false,
        playerOpens: 'm4a',
        uploader: uploader,
        tellers: tellers,
        online: online,
        menu: menu,
        probing: probing,
      );
      final names = ['relato-aldeia', 'cantiga', 'conversa', 'historia'];
      final dropped = [
        for (final name in names.take(count))
          XFile(File(m4a).copySync('${sources.path}/$name.m4a').path),
      ];
      tester
          .widget<ImportDropZone>(find.byType(ImportDropZone))
          .onFilesDropped(dropped);
      if (probing == null) {
        await waitFor(tester, l10nEn.import_toSend(count));
      } else {
        await pumpUntil(
          tester,
          () => find.byType(StillRows).evaluate().isNotEmpty,
        );
      }
      return uploader;
    }

    Future<void> describe(WidgetTester tester, int index) async {
      final field = find.byType(TextField).at(index);
      await tester.ensureVisible(field);
      await tester.enterText(field, told);
      await tester.pump();
    }

    Future<void> send(WidgetTester tester, int count) async {
      final button = find.text(l10nEn.import_sendCount(count));
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
    }

    Future<void> sendAll(WidgetTester tester, int count) async {
      await send(tester, count);
      await waitFor(tester, l10nEn.import_sentCount(count));
    }

    Future<void> press(WidgetTester tester, Finder target) async {
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    Finder fieldOf(String label, int file) => find
        .descendant(
          of: find.byWidgetPredicate(
            (w) => w is AppLabelled && w.label == label,
          ),
          matching: find.byType(AppPickField),
        )
        .at(file);

    Future<void> open(WidgetTester tester, String field, int file) =>
        press(tester, fieldOf(field, file));

    String? fieldReads(WidgetTester tester, String field, int file) => tester
        .widget<Text>(
          find.descendant(
            of: fieldOf(field, file),
            matching: find.byType(Text),
          ),
        )
        .data;

    Finder genreSquare(String label) => find.widgetWithText(BigChoice, label);

    Future<void> chooseNarrative(WidgetTester tester) async {
      await press(tester, genreSquare(l10nEn.genre_narrative));
      await press(
        tester,
        find.widgetWithText(AppFilterChoice, l10nEn.sub_personalAccount),
      );
      await press(tester, find.text(l10nEn.import_done));
    }

    Future<void> chooseCasual(WidgetTester tester, int file) async {
      await open(tester, l10nEn.import_speechField, file);
      await press(
        tester,
        find.widgetWithText(AppFilterChoice, l10nEn.register_casual),
      );
      await press(tester, find.text(l10nEn.import_done));
    }

    testWidgets('the page sits 40 under the window top, clear of its title', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await openImport(tester, [], choose: false, uploader: _Uploader());
      await waitFor(tester, l10nEn.import_dropTitle);

      final backDisc = find.descendant(
        of: find.byWidgetPredicate(
          (w) => w is RoundButton && w.sign == Sign.back,
        ),
        matching: find.byType(AppDisc),
      );
      double gapUnderTitle() =>
          tester.getTopLeft(find.byType(AppTile).first).dy -
          tester.getBottomLeft(find.text(l10nEn.import_title)).dy;
      expect(tester.getTopLeft(backDisc).dy, closeTo(40, 1));
      expect(gapUnderTitle(), greaterThanOrEqualTo(16));

      await dropOnWeb(tester, 3);
      expect(tester.getTopLeft(backDisc).dy, closeTo(40, 1));
      expect(gapUnderTitle(), greaterThanOrEqualTo(16));
    });

    testWidgets('at 390 wide the page keeps its top as before', (tester) async {
      tester.view.physicalSize = const Size(390, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await openImport(tester, [], choose: false, uploader: _Uploader());
      await waitFor(tester, l10nEn.import_dropTitle);

      final backDisc = find.descendant(
        of: find.byWidgetPredicate(
          (w) => w is RoundButton && w.sign == Sign.back,
        ),
        matching: find.byType(AppDisc),
      );
      expect(tester.getTopLeft(backDisc).dy, closeTo(2, 1));
      expect(
        tester.getTopLeft(find.byType(AppTile).first).dy -
            tester.getBottomLeft(find.text(l10nEn.import_title)).dy,
        closeTo(-6, 1),
      );
    });

    testWidgets('a file is taken off with the quiet disc', (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await dropOnWeb(tester, 1);

      final take = tester.widget<RoundButton>(
        find.byWidgetPredicate((w) => w is RoundButton && w.sign == Sign.plus),
      );
      expect(take.tone, RoundButtonTone.resting);
    });

    testWidgets('a file held over the page leaves only the drop sentence', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      await openImport(tester, [], choose: false, uploader: _Uploader());
      await waitFor(tester, l10nEn.import_dropTitle);
      final target = tester.widget<DropTarget>(find.byType(DropTarget));
      final over = DropEventDetails(
        localPosition: Offset.zero,
        globalPosition: Offset.zero,
      );

      target.onDragEntered!(over);
      await tester.pump();
      expect(find.text(l10nEn.import_dropHint), findsOneWidget);
      expect(find.text(l10nEn.import_dropTitle), findsNothing);
      expect(find.text(l10nEn.import_chooseFiles), findsNothing);
      expect(find.text(l10nEn.import_formatsLine), findsNothing);

      target.onDragExited!(over);
      await tester.pump();
      expect(find.text(l10nEn.import_dropHint), findsNothing);
      expect(find.text(l10nEn.import_dropTitle), findsOneWidget);
      expect(find.text(l10nEn.import_chooseFiles), findsOneWidget);
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('each described file is sent with what was chosen for it', (
      tester,
    ) async {
      final uploader = await dropOnWeb(tester, 2);
      await describe(tester, 0);
      await describe(tester, 1);
      await open(tester, l10nEn.import_genreField, 0);
      await chooseNarrative(tester);

      await sendAll(tester, 2);

      expect(uploader.sent.map((m) => m.title), ['relato-aldeia', 'cantiga']);
      expect(uploader.sent.map((m) => [m.genreId, m.subcategoryId]), [
        ['narrative', 'personal'],
        ['unclassified', 'unclassified'],
      ]);
      for (final meta in uploader.sent) {
        expect(meta.projectId, _projectId);
        expect([meta.registerId, meta.storytellerId], [null, null]);
        expect(meta.description, told);
      }
    });

    testWidgets('one undescribed file holds back the batch and is marked', (
      tester,
    ) async {
      final uploader = await dropOnWeb(tester, 3);
      await describe(tester, 0);
      await describe(tester, 1);

      await send(tester, 3);
      await tester.pumpAndSettle();

      expect(uploader.sent, isEmpty);
      expect(find.text(l10nEn.import_undescribed(1)), findsOneWidget);
      final error = find.text(l10nEn.import_describeIt);
      expect(error, findsOneWidget);
      expect(
        tester.getTopLeft(error).dy,
        greaterThan(tester.getTopLeft(find.text('conversa')).dy),
      );
      expect(find.text('list'), findsNothing);
      await tester.pump(MotionScale.noticeStay);
      await tester.pumpAndSettle();
    });

    testWidgets('a genre window left for later sends the file unclassified', (
      tester,
    ) async {
      final uploader = await dropOnWeb(tester, 1);
      await describe(tester, 0);
      await open(tester, l10nEn.import_genreField, 0);
      await chooseNarrative(tester);
      await open(tester, l10nEn.import_genreField, 0);
      await press(tester, genreSquare('Poetry'));
      await press(tester, find.text(l10nEn.import_chooseLater).last);

      expect(
        fieldReads(tester, l10nEn.import_genreField, 0),
        l10nEn.import_chooseLater,
      );
      await sendAll(tester, 1);
      expect(
        [uploader.sent.single.genreId, uploader.sent.single.subcategoryId],
        ['unclassified', 'unclassified'],
      );
    });

    testWidgets('a window closed by its disc keeps what the file had', (
      tester,
    ) async {
      await dropOnWeb(tester, 1);
      await open(tester, l10nEn.import_genreField, 0);
      await chooseNarrative(tester);
      await open(tester, l10nEn.import_genreField, 0);
      await press(tester, genreSquare('Poetry'));
      await press(tester, find.bySemanticsLabel(l10nEn.common_close));
      await chooseCasual(tester, 0);
      await open(tester, l10nEn.import_speechField, 0);
      await press(
        tester,
        find.widgetWithText(AppFilterChoice, l10nEn.register_formal),
      );
      await press(tester, find.bySemanticsLabel(l10nEn.common_close));
      await open(tester, l10nEn.import_toldByField, 0);
      await press(tester, find.text('Dona Iraci'));
      await open(tester, l10nEn.import_toldByField, 0);
      await press(tester, find.bySemanticsLabel(l10nEn.common_close));

      expect(
        fieldReads(tester, l10nEn.import_genreField, 0),
        '${l10nEn.genre_narrative} · ${l10nEn.sub_personalAccount}',
      );
      expect(
        fieldReads(tester, l10nEn.import_speechField, 0),
        l10nEn.register_casual,
      );
      expect(fieldReads(tester, l10nEn.import_toldByField, 0), 'Dona Iraci');
    });

    testWidgets('how the speech was is chosen, sent, and may be taken back', (
      tester,
    ) async {
      final uploader = await dropOnWeb(tester, 2);
      await describe(tester, 0);
      await describe(tester, 1);
      await chooseCasual(tester, 0);
      await chooseCasual(tester, 1);
      await open(tester, l10nEn.import_speechField, 1);
      await press(tester, find.text(l10nEn.import_chooseLater).last);

      expect(
        fieldReads(tester, l10nEn.import_speechField, 0),
        l10nEn.register_casual,
      );
      await sendAll(tester, 2);
      expect(uploader.sent.map((m) => m.registerId), ['casual', null]);
    });

    testWidgets('who told is chosen among the storytellers or added', (
      tester,
    ) async {
      final uploader = await dropOnWeb(tester, 2);
      await describe(tester, 0);
      await describe(tester, 1);
      await open(tester, l10nEn.import_toldByField, 0);
      expect(
        find.text('Rio das Cobras · ${l10nEn.storyteller_ageYearsShort(72)}'),
        findsOneWidget,
      );
      await press(tester, find.text('Dona Iraci'));
      await open(tester, l10nEn.import_toldByField, 1);
      await press(tester, find.text(l10nEn.storyteller_newOne));
      await press(tester, find.text('save teller'));

      expect(fieldReads(tester, l10nEn.import_toldByField, 0), 'Dona Iraci');
      expect(fieldReads(tester, l10nEn.import_toldByField, 1), 'Dona Teresa');
      await sendAll(tester, 2);
      expect(uploader.sent.map((m) => m.storytellerId), ['iraci', 'teresa']);
    });

    testWidgets('leaving the new storyteller form returns to the window', (
      tester,
    ) async {
      await dropOnWeb(tester, 1);
      await open(tester, l10nEn.import_toldByField, 0);
      await press(tester, find.text(l10nEn.storyteller_newOne));
      tester.element(find.text('save teller')).pop();
      await tester.pumpAndSettle();

      expect(find.text(l10nEn.saveForm_whoTold), findsOneWidget);
    });

    testWidgets('one link gives every file the genre and the storyteller', (
      tester,
    ) async {
      final uploader = await dropOnWeb(tester, 3);
      for (var i = 0; i < 3; i++) {
        final field = find.byType(TextField).at(i);
        await tester.ensureVisible(field);
        await tester.enterText(field, '$told $i');
        await tester.pump();
      }
      await open(tester, l10nEn.import_genreField, 1);
      await press(tester, genreSquare('Poetry'));
      await press(tester, find.text(l10nEn.import_done));
      await chooseCasual(tester, 2);
      await open(tester, l10nEn.import_toldByField, 0);
      await press(tester, find.text(l10nEn.storyteller_newOne));
      await press(tester, find.text('save teller'));

      await press(tester, find.text(l10nEn.import_sameForAll));
      await chooseNarrative(tester);
      await press(tester, find.text('Dona Iraci'));
      await sendAll(tester, 3);

      expect(
        uploader.sent.map((m) => [m.genreId, m.subcategoryId, m.storytellerId]),
        everyElement(['narrative', 'personal', 'iraci']),
      );
      expect(uploader.sent.map((m) => m.registerId), [null, null, 'casual']);
      expect(uploader.sent.map((m) => m.description), [
        '$told 0',
        '$told 1',
        '$told 2',
      ]);
    });

    testWidgets(
      'the link with the genre left for later unclassifies every file',
      (tester) async {
        final uploader = await dropOnWeb(tester, 2);
        await describe(tester, 0);
        await describe(tester, 1);
        await open(tester, l10nEn.import_genreField, 0);
        await chooseNarrative(tester);
        await open(tester, l10nEn.import_genreField, 1);
        await press(tester, genreSquare('Poetry'));
        await press(tester, find.text(l10nEn.import_done));

        await press(tester, find.text(l10nEn.import_sameForAll));
        await press(tester, find.text(l10nEn.import_chooseLater).last);
        await press(tester, find.text('Dona Iraci'));
        await sendAll(tester, 2);

        expect(
          uploader.sent.map(
            (m) => [m.genreId, m.subcategoryId, m.storytellerId],
          ),
          everyElement(['unclassified', 'unclassified', 'iraci']),
        );
      },
    );

    final ways = <String, Future<void> Function(WidgetTester)>{
      'disc': (tester) =>
          tester.tap(find.bySemanticsLabel(l10nEn.common_close)),
      'ground': (tester) => tester.tapAt(const Offset(10, 10)),
      'Escape key': (tester) => tester.sendKeyEvent(LogicalKeyboardKey.escape),
    };
    for (final (step, way) in [
      for (final step in ['genre', 'storyteller'])
        for (final way in ways.keys) (step, way),
    ]) {
      testWidgets('the link closed by the $way at the $step window changes no '
          'file', (tester) async {
        tester.view.physicalSize = const Size(1280, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await dropOnWeb(tester, 2);
        await open(tester, l10nEn.import_genreField, 0);
        await press(tester, genreSquare('Poetry'));
        await press(tester, find.text(l10nEn.import_done));
        await open(tester, l10nEn.import_toldByField, 0);
        await press(tester, find.text('Dona Iraci'));

        await press(tester, find.text(l10nEn.import_sameForAll));
        if (step == 'storyteller') await chooseNarrative(tester);
        await ways[way]!(tester);
        await tester.pumpAndSettle();
        expect(find.bySemanticsLabel(l10nEn.common_close), findsNothing);

        expect(
          [
            for (var file = 0; file < 2; file++) ...[
              fieldReads(tester, l10nEn.import_genreField, file),
              fieldReads(tester, l10nEn.import_toldByField, file),
            ],
          ],
          [
            l10nEn.genre_poeticSong,
            'Dona Iraci',
            l10nEn.import_chooseLater,
            l10nEn.import_chooseLater,
          ],
        );
      });
    }

    testWidgets('after a failed send a file already sent holds still', (
      tester,
    ) async {
      final uploader = await dropOnWeb(tester, 2, failsOnce: 'cantiga');
      await describe(tester, 0);
      await describe(tester, 1);
      await send(tester, 2);
      await tester.pumpAndSettle();
      await tester.pump(MotionScale.noticeStayMax);
      await tester.pumpAndSettle();
      expect(uploader.sent.map((m) => m.title), ['relato-aldeia']);
      expect(find.bySemanticsLabel(l10nEn.sendState_sent), findsOneWidget);
      expect(
        find.bySemanticsLabel(l10nEn.import_takeOff('relato-aldeia')),
        findsNothing,
      );
      expect(
        find.bySemanticsLabel(l10nEn.import_takeOff('cantiga')),
        findsOneWidget,
      );

      for (final field in [
        l10nEn.import_genreField,
        l10nEn.import_speechField,
        l10nEn.import_toldByField,
      ]) {
        await open(tester, field, 0);
        expect(find.bySemanticsLabel(l10nEn.common_close), findsNothing);
      }
      expect(
        tester
            .widgetList<TextField>(find.byType(TextField))
            .map((f) => f.enabled),
        [false, true],
      );

      await press(tester, find.text(l10nEn.import_sameForAll));
      await chooseNarrative(tester);
      await press(tester, find.text('Dona Iraci'));
      expect(
        [
          for (var file = 0; file < 2; file++)
            fieldReads(tester, l10nEn.import_toldByField, file),
        ],
        [l10nEn.import_chooseLater, 'Dona Iraci'],
      );
      expect(
        fieldReads(tester, l10nEn.import_genreField, 0),
        l10nEn.import_chooseLater,
      );
      await send(tester, 1);
      await waitFor(tester, l10nEn.import_sentCount(1));
      expect(uploader.sent.map((m) => [m.title, m.storytellerId]), [
        ['relato-aldeia', null],
        ['cantiga', 'iraci'],
      ]);
    });

    testWidgets('a file not sent is named, and trying again sends only the '
        'files that did not go up', (tester) async {
      final uploader = await dropOnWeb(tester, 3, failsOnce: 'cantiga');
      for (var i = 0; i < 3; i++) {
        await describe(tester, i);
      }
      await send(tester, 3);
      await waitFor(tester, l10nEn.import_notSentName('cantiga'));
      expect(uploader.sent.map((m) => m.title), ['relato-aldeia', 'conversa']);
      final rows = [
        find.bySemanticsLabel(l10nEn.sendState_sent),
        find.text(l10nEn.sendState_notSent),
      ];
      expect(rows.first, findsNWidgets(2));
      expect(rows.last, findsOneWidget);
      expect(find.text(l10nEn.sendState_queued), findsNothing);
      for (final said in [
        l10nEn.import_toSend(1),
        l10nEn.import_audioCount(1),
        l10nEn.import_sendCount(1),
      ]) {
        expect(find.text(said), findsOneWidget);
      }

      await tester.tap(find.text(l10nEn.common_retry));
      await waitFor(tester, l10nEn.import_sentCount(1));
      expect(uploader.sent.map((m) => m.title), [
        'relato-aldeia',
        'conversa',
        'cantiga',
      ]);
    });

    testWidgets('a file added after a send is counted alone when it goes up', (
      tester,
    ) async {
      final uploader = await dropOnWeb(tester, 2);
      await describe(tester, 0);
      await describe(tester, 1);
      await sendAll(tester, 2);
      await tester.pump(MotionScale.noticeStayMax);
      await tester.pumpAndSettle();

      final third = File(m4a).copySync('${sources.path}/conversa.m4a').path;
      tester.widget<ImportDropZone>(find.byType(ImportDropZone)).onFilesDropped(
        [XFile(third)],
      );
      await waitFor(tester, 'conversa');
      await describe(tester, 2);
      expect(find.text(l10nEn.import_toSend(1)), findsOneWidget);
      expect(find.text(l10nEn.import_audioCount(1)), findsOneWidget);
      await send(tester, 1);
      await waitFor(tester, l10nEn.import_sentCount(1));
      expect(uploader.sent.map((m) => m.title), [
        'relato-aldeia',
        'cantiga',
        'conversa',
      ]);
    });

    testWidgets('a file taken out after a failure is not sent by trying '
        'again', (tester) async {
      final uploader = await dropOnWeb(tester, 3);
      uploader.refuses.addAll({'cantiga', 'conversa'});
      for (var i = 0; i < 3; i++) {
        await describe(tester, i);
      }
      await send(tester, 3);
      await waitFor(tester, l10nEn.import_notSentCount(2));
      await press(
        tester,
        find.bySemanticsLabel(l10nEn.import_takeOff('cantiga')),
      );

      uploader.refuses.clear();
      await tester.tap(find.text(l10nEn.common_retry));
      await waitFor(tester, l10nEn.import_sentCount(1));
      expect(uploader.sent.map((m) => m.title), ['relato-aldeia', 'conversa']);
    });

    testWidgets('refused files are counted, none reads queued or sending '
        'while it waits, and the one refused again is named', (tester) async {
      final hold = <String, Future<void>>{};
      final uploader = await dropOnWeb(tester, 4, hold: hold);
      uploader.refuses.addAll({'cantiga', 'conversa'});
      for (var i = 0; i < 4; i++) {
        await describe(tester, i);
      }
      final last = Completer<void>();
      hold['historia'] = last.future;
      await send(tester, 4);
      final sending = find.text(l10nEn.sendState_sendingPercent(0));
      final notSent = find.text(l10nEn.sendState_notSent);
      await pumpUntil(tester, () => notSent.evaluate().length == 2);
      expect(
        tester.getTopLeft(sending).dy,
        greaterThan(tester.getTopLeft(notSent.last).dy),
      );
      last.complete();
      await waitFor(tester, l10nEn.import_notSentCount(2));
      expect(uploader.sent.map((m) => m.title), ['relato-aldeia', 'historia']);

      uploader.refuses.remove('cantiga');
      final release = Completer<void>();
      hold['cantiga'] = release.future;
      await tester.tap(find.text(l10nEn.common_retry));
      await tester.pump();
      expect(sending, findsOneWidget);
      expect(notSent, findsOneWidget);
      expect(find.text(l10nEn.sendState_queued), findsNothing);

      release.complete();
      await waitFor(tester, l10nEn.import_notSentName('conversa'));
      expect(uploader.sent.last.title, 'cantiga');
      await press(
        tester,
        find.bySemanticsLabel(l10nEn.import_takeOff('conversa')),
      );
    });

    testWidgets('with no connection the send stops at that file', (
      tester,
    ) async {
      final uploader = await dropOnWeb(tester, 3);
      uploader.offlineAt = 'cantiga';
      for (var i = 0; i < 3; i++) {
        await describe(tester, i);
      }
      await send(tester, 3);
      await waitFor(tester, l10nEn.import_notSentName('cantiga'));
      expect(uploader.created.keys, ['relato-aldeia', 'cantiga']);
      expect(find.text(l10nEn.sendState_notSent), findsOneWidget);
      expect(find.text(l10nEn.sendState_queued), findsNothing);

      uploader.offlineAt = null;
      await tester.tap(find.text(l10nEn.common_retry));
      await waitFor(tester, l10nEn.import_sentCount(2));
    });

    testWidgets('the failure notice gives way once the files go up', (
      tester,
    ) async {
      await dropOnWeb(tester, 2, failsOnce: 'cantiga');
      await describe(tester, 0);
      await describe(tester, 1);
      await send(tester, 2);
      await waitFor(tester, l10nEn.import_notSentName('cantiga'));

      await send(tester, 1);
      await tester.pumpAndSettle();
      expect(find.text(l10nEn.import_sentCount(1)), findsOneWidget);
      expect(find.text(l10nEn.import_notSentName('cantiga')), findsNothing);
    });

    for (final noticeFirst in [false, true]) {
      testWidgets('a file not sent after leaving the screen '
          '${noticeFirst ? 'once told' : 'mid-send'} offers no dead retry', (
        tester,
      ) async {
        final release = Completer<void>();
        final uploader = await dropOnWeb(
          tester,
          1,
          failsOnce: 'relato-aldeia',
          hold: {'relato-aldeia': release.future},
        );
        await describe(tester, 0);
        await send(tester, 1);
        await tester.pump();
        if (noticeFirst) {
          release.complete();
          await waitFor(tester, l10nEn.common_retry);
        }
        await tester.tap(find.bySemanticsLabel('Back'));
        await tester.pumpAndSettle();
        if (!noticeFirst) release.complete();

        await waitFor(tester, l10nEn.import_notSentName('relato-aldeia'));
        expect(find.text('list'), findsOneWidget);
        expect(find.text(l10nEn.common_retry), findsNothing);
        expect(uploader.sent, isEmpty);
      });
    }

    testWidgets('taking out the file that failed, with nothing left to send, '
        'leaves no retry', (tester) async {
      final uploader = await dropOnWeb(tester, 2, failsOnce: 'cantiga');
      await describe(tester, 0);
      await describe(tester, 1);
      await send(tester, 2);
      await waitFor(tester, l10nEn.common_retry);
      await press(
        tester,
        find.bySemanticsLabel(l10nEn.import_takeOff('cantiga')),
      );
      expect(find.text(l10nEn.common_retry), findsNothing);

      await tester.tap(find.bySemanticsLabel('Back'));
      await tester.pumpAndSettle();
      expect(find.text('list'), findsOneWidget);
      expect(find.text(l10nEn.common_retry), findsNothing);
      expect(uploader.sent.map((m) => m.title), ['relato-aldeia']);
    });

    testWidgets('details the server did not take are still told after all '
        'is sent', (tester) async {
      await dropOnWeb(tester, 1, detailsFail: 'relato-aldeia');
      await describe(tester, 0);
      await send(tester, 1);
      await waitFor(tester, l10nEn.recording_updateFailed);
      await tester.pump(MotionScale.noticeStayMax);
      await waitFor(tester, l10nEn.import_sentCount(1));
    });

    testWidgets('storytellers that did not load can be asked for again', (
      tester,
    ) async {
      await dropOnWeb(
        tester,
        1,
        tellers: () => _UnreadTellers(const ServerException(statusCode: 503)),
        online: true,
      );
      await open(tester, l10nEn.import_toldByField, 0);
      expect(find.text(l10nEn.error_serverFailure), findsOneWidget);
      await press(tester, find.text(l10nEn.common_retry));

      expect(find.text('Dona Iraci'), findsOneWidget);
    });

    testWidgets('offline with none held, the window says so until it is back', (
      tester,
    ) async {
      await dropOnWeb(tester, 1, tellers: () => _UnreadTellers(null));
      await open(tester, l10nEn.import_toldByField, 0);

      expect(find.text(l10nEn.storyteller_offlineNoCache), findsOneWidget);
      expect(find.text(l10nEn.common_retry), findsNothing);

      final sync = ProviderScope.containerOf(
        tester.element(find.text(l10nEn.storyteller_offlineNoCache)),
      ).read(syncNotifierProvider.notifier);
      (sync as _FakeSyncNotifier).connect();
      await tester.pumpAndSettle();

      expect(find.text('Dona Iraci'), findsOneWidget);
    });

    Finder later() => find.widgetWithText(AppButton, l10nEn.import_chooseLater);

    testWidgets('«Escolher depois» leaves a file with no storyteller', (
      tester,
    ) async {
      final uploader = await dropOnWeb(tester, 1);
      await describe(tester, 0);
      await open(tester, l10nEn.import_toldByField, 0);
      await press(tester, find.text('Dona Iraci'));
      await open(tester, l10nEn.import_toldByField, 0);
      await press(tester, later());

      expect(find.bySemanticsLabel(l10nEn.common_close), findsNothing);
      expect(
        fieldReads(tester, l10nEn.import_toldByField, 0),
        l10nEn.import_chooseLater,
      );
      await sendAll(tester, 1);
      expect(uploader.sent.single.storytellerId, null);
    });

    testWidgets('«Escolher depois» in the link leaves every file untold', (
      tester,
    ) async {
      final uploader = await dropOnWeb(tester, 2);
      await describe(tester, 0);
      await describe(tester, 1);
      await open(tester, l10nEn.import_toldByField, 0);
      await press(tester, find.text('Dona Iraci'));
      await press(tester, find.text(l10nEn.import_sameForAll));
      await chooseNarrative(tester);
      await press(tester, later());

      await sendAll(tester, 2);
      expect(uploader.sent.map((m) => [m.genreId, m.storytellerId]), [
        ['narrative', null],
        ['narrative', null],
      ]);
    });

    testWidgets('each window is 480 wide on a wide screen', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await dropOnWeb(tester, 1);

      for (final field in [
        l10nEn.import_genreField,
        l10nEn.import_speechField,
        l10nEn.import_toldByField,
      ]) {
        await open(tester, field, 0);
        final card = find.descendant(
          of: find.byType(AppWindow),
          matching: find.byType(DecoratedBox),
        );
        expect(tester.getSize(card.first).width, 480);
        await press(tester, find.bySemanticsLabel(l10nEn.common_close));
      }
    });

    testWidgets('«Gênero» offers no square for «Não classificado»', (
      tester,
    ) async {
      await dropOnWeb(tester, 1);
      await open(tester, l10nEn.import_genreField, 0);

      expect(genreSquare(l10nEn.genre_narrative), findsOneWidget);
      expect(genreSquare(l10nEn.recording_unclassified), findsNothing);
    });

    for (final (width, beside) in [
      (1440.0, true),
      (1280.0, true),
      (1100.0, false),
      (1023.0, false),
    ]) {
      testWidgets('at $width wide the fields have room and the drop zone is '
          '${beside ? 'beside' : 'under'} the list', (tester) async {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await dropOnWeb(tester, 1, menu: true);
        await open(tester, l10nEn.import_genreField, 0);
        await chooseNarrative(tester);

        final genre = fieldOf(l10nEn.import_genreField, 0);
        final speech = fieldOf(l10nEn.import_speechField, 0);
        final told = fieldOf(l10nEn.import_toldByField, 0);
        expect(tester.getSize(speech).height, 50);
        expect(tester.getSize(told).height, 50);
        expect(tester.getSize(speech).width, tester.getSize(told).width);
        expect(
          tester.getSize(genre).width,
          tester.getSize(speech).width + tester.getSize(told).width + 12,
        );
        expect(tester.getTopLeft(speech).dy, tester.getTopLeft(told).dy);
        expect(
          tester.getTopLeft(speech).dy,
          greaterThan(tester.getTopLeft(genre).dy),
        );
        final list = tester.getRect(find.byType(WebImportEntry));
        final drop = tester.getRect(find.byType(WebImportDrop));
        expect(
          beside ? drop.left >= list.right : drop.top >= list.bottom,
          true,
        );
      });
    }

    for (final (width, start, end) in [
      (1280.0, 268.0, 1260.0),
      (1920.0, 542.0, 1642.0),
    ]) {
      testWidgets('at $width px the page runs from $start to $end', (
        tester,
      ) async {
        wideWindow(tester, width);
        await dropOnWeb(tester, 1, menu: true);

        final header = tester.getRect(find.byType(ScreenHeader));
        expect((header.left, header.right), (start - 20, end + 20));
        expect(tester.getTopLeft(find.byType(SectionHeader)).dx, start);
        final drop = tester.getRect(find.byType(WebImportDrop));
        expect((drop.width, drop.right), (360, end));
      });

      testWidgets('at $width px the empty page runs from $start to $end', (
        tester,
      ) async {
        wideWindow(tester, width);
        await openImport(
          tester,
          [],
          choose: false,
          uploader: _Uploader(),
          menu: true,
        );

        final drop = tester.getRect(find.byType(WebImportDrop));
        expect((drop.left, drop.right), (start, end));
      });
    }

    testWidgets('at 1920 px the files being read show from 542 to 1642', (
      tester,
    ) async {
      final reading = Completer<void>();
      wideWindow(tester, 1920);
      await dropOnWeb(tester, 1, menu: true, probing: reading.future);

      final tile = tester.getRect(
        find.ancestor(
          of: find.byType(StillRows),
          matching: find.byType(AppTile),
        ),
      );
      expect((tile.left, tile.right), (542, 1642));
      reading.complete();
      await tester.pumpAndSettle();
    });

    testWidgets('while sending, each file says how it stands, one at a time', (
      tester,
    ) async {
      final first = Completer<void>();
      final second = Completer<void>();
      final uploader = await dropOnWeb(
        tester,
        2,
        hold: {'relato-aldeia': first.future, 'cantiga': second.future},
      );
      await describe(tester, 0);
      await describe(tester, 1);
      await send(tester, 2);
      await tester.pump();

      final sending = find.text(l10nEn.sendState_sendingPercent(0));
      final queued = find.text(l10nEn.sendState_queued);
      expect([sending, queued], everyElement(findsOneWidget));
      expect(
        tester.getTopLeft(queued).dy,
        greaterThan(tester.getTopLeft(sending).dy),
      );
      expect(find.text(l10nEn.import_keepTabOpen), findsOneWidget);
      expect(find.textContaining(' / '), findsNothing);
      for (final control in [
        find.byType(TextField),
        find.bySemanticsLabel(l10nEn.import_takeOff('cantiga')),
        find.text(l10nEn.import_sameForAll),
      ]) {
        expect(control, findsNothing);
      }
      final choose = find.text(l10nEn.import_chooseFiles);
      await tester.ensureVisible(choose);
      await tester.tap(choose, warnIfMissed: false);
      await tester.pump();
      expect(find.text(l10nEn.import_pickFailed), findsNothing);
      expect(find.text('cantiga'), findsOneWidget);

      first.complete();
      await pumpUntil(tester, () => uploader.sent.length == 1);
      await tester.pump();
      expect(find.bySemanticsLabel(l10nEn.sendState_sent), findsOneWidget);
      expect(sending, findsOneWidget);
      expect(queued, findsNothing);

      second.complete();
      await waitFor(tester, l10nEn.import_sentCount(2));
      expect(find.bySemanticsLabel(l10nEn.sendState_sent), findsNWidgets(2));
      expect(find.text(l10nEn.import_keepTabOpen), findsNothing);
      expect(uploader.sent.map((m) => m.title), ['relato-aldeia', 'cantiga']);
      expect(find.text(l10nEn.import_audioCount(2)), findsNothing);
      expect(find.textContaining(RegExp('^Send .*audio')), findsNothing);

      await tester.tap(find.text(l10nEn.import_view));
      await tester.pumpAndSettle();
      expect(find.text('list'), findsOneWidget);
    });
  });
}
