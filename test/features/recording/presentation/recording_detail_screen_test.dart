import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/database/database_provider.dart';
import 'package:oral_collector/core/errors/app_exception.dart';
import 'package:oral_collector/core/providers/http_client_provider.dart';
import 'package:oral_collector/features/genre/domain/entities/genre.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_notifier.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_state.dart';
import 'package:oral_collector/features/recording/data/local_recording_entity_to_companion.dart';
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/data/repositories/local_recording_repository.dart';
import 'package:oral_collector/features/recording/data/services/audio_downloader.dart';
import 'package:oral_collector/features/recording/domain/entities/classification.dart';
import 'package:oral_collector/features/recording/domain/entities/local_recording_entity.dart';
import 'package:oral_collector/features/recording/domain/entities/review_flag.dart';
import 'package:oral_collector/features/recording/domain/entities/server_recording.dart';
import 'package:oral_collector/features/recording/domain/entities/update_recording_request.dart';
import 'package:oral_collector/features/recording/domain/repositories/recording_api_repository.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/imported_together_provider.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_player_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/storyteller_names_provider.dart';
import 'package:oral_collector/features/recording/presentation/recording_detail_screen.dart';
import 'package:oral_collector/features/recording/presentation/widgets/recording_about.dart';
import 'package:oral_collector/features/recording/presentation/widgets/recording_edit_buttons.dart';
import 'package:oral_collector/features/recording/presentation/widgets/recording_file_details.dart';
import 'package:oral_collector/features/recording/presentation/widgets/recording_needs_block.dart';
import 'package:oral_collector/features/recording/presentation/widgets/recording_page_header.dart';
import 'package:oral_collector/features/recording/presentation/widgets/recording_player_bar.dart';
import 'package:oral_collector/features/recording/presentation/widgets/recording_player_controls.dart';
import 'package:oral_collector/features/screen_tips/presentation/seen_tips_notifier.dart';
import 'package:oral_collector/features/storyteller/domain/entities/storyteller.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/project_storytellers_notifier.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/project_storytellers_state.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/recent_storytellers.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/app_button.dart';
import 'package:oral_collector/shared/widgets/brush_sign.dart';
import 'package:oral_collector/shared/widgets/screen_tip/screen_tip_layer.dart';
import 'package:oral_collector/shared/widgets/still_rows.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/pump_until.dart';
import '../../../support/settle_tips.dart';
import '../../../support/signed_in.dart';
import '../../../support/text_scale.dart';
import '../../../support/wide_page.dart';

class _FakeApiRepo implements RecordingApiRepository {
  @override
  Future<ServerRecording> getRecording(String id) =>
      throw StateError('getRecording not expected offline');
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not expected');
}

class _AnsweringApi extends _FakeApiRepo {
  _AnsweringApi(this.error);

  Exception? error;

  @override
  Future<ServerRecording> getRecording(String id) async {
    if (error case final no?) throw no;
    return ServerRecording(
      id: 'srv-1',
      projectId: 'p1',
      genreId: 'g1',
      title: 'Told on the server',
      durationSeconds: 30,
      fileSizeBytes: 1000,
      format: 'm4a',
      uploadStatus: 'uploaded',
      cleaningStatus: 'none',
      userId: 'owner',
      recordedAt: DateTime.utc(2026, 5, 1),
    );
  }
}

class _DownloadApi extends _FakeApiRepo {
  _DownloadApi({this.refusal});

  final Exception? refusal;

  @override
  Future<SignedDownload> downloadUrl(String serverId) async {
    if (refusal case final no?) throw no;
    return (url: 'https://storage/$serverId', filename: 'Chegada.m4a');
  }
}

class _SavingApi extends _FakeApiRepo {
  _SavingApi({this.unreachableAfter, this.flags});

  final List<ReviewFlag>? flags;
  final Future<void>? unreachableAfter;
  final sent = <UpdateRecordingRequest>[];

  @override
  Future<UpdateRecordingOutcome> updateRecording(
    String serverId,
    UpdateRecordingRequest request,
  ) async {
    sent.add(request);
    if (unreachableAfter case final gate?) {
      await gate;
      throw const SocketException('down');
    }
    return (success: true, reviewFlags: flags);
  }
}

class _Genres extends GenreNotifier {
  @override
  GenreState build() => const GenreState(
    genres: [
      Genre(
        id: 'narrative',
        name: 'Narrative',
        subcategories: [
          Subcategory(
            id: 'origin',
            genreId: 'narrative',
            name: 'Origin / Creation Story',
          ),
        ],
      ),
      Genre(
        id: 'discourse',
        name: 'Oral Discourse',
        subcategories: [
          Subcategory(id: 'assembly', genreId: 'discourse', name: 'Assembly'),
        ],
      ),
      Genre(
        id: 'poetic',
        name: 'Poetic / Song',
        subcategories: [
          Subcategory(id: 'lament', genreId: 'poetic', name: 'Lament'),
        ],
      ),
    ],
  );
}

class _OfflineSyncNotifier extends SyncNotifier {
  @override
  SyncState build() => const SyncState();
  @override
  Future<void> processQueue() async {}
  @override
  Future<void> syncOne(
    String recordingId, {
    void Function()? onNameAnswered,
  }) async {}
}

class _OnlineSyncNotifier extends _OfflineSyncNotifier {
  @override
  SyncState build() => const SyncState(isOnline: true);
}

class _ReconnectingSyncNotifier extends _OfflineSyncNotifier {
  void reconnect() => state = state.copyWith(isOnline: true);
}

class _ResendingSyncNotifier extends _OfflineSyncNotifier {
  _ResendingSyncNotifier(this._repo);

  final LocalRecordingRepository _repo;

  @override
  Future<void> resetAndRetry(String recordingId) => _repo.updateRecording(
    recordingId,
    const LocalRecordingsCompanion(uploadStatus: Value('local')),
  );
}

class _RefusingSyncNotifier extends _OfflineSyncNotifier {
  @override
  Future<void> resetAndRetry(String recordingId) async {}
}

class _MockAudioPlayer extends Mock implements AudioPlayer {}

class _BrokenPicker extends FilePicker {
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
  }) async => throw PlatformException(code: 'unknown_path');
}

class _CountingPicker extends FilePicker {
  _CountingPicker({this.meanwhile});

  final Future<String> Function()? meanwhile;
  var opened = 0;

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
    opened++;
    final path = await meanwhile?.call();
    return path == null
        ? null
        : FilePickerResult([
            PlatformFile(name: path.split('/').last, path: path, size: 1),
          ]);
  }
}

_MockAudioPlayer _player() {
  final player = _MockAudioPlayer();
  when(() => player.dispose()).thenAnswer((_) async {});
  when(() => player.setUrl(any())).thenAnswer((_) async => null);
  when(() => player.pause()).thenAnswer((_) async {});
  when(
    () => player.durationStream,
  ).thenAnswer((_) => Stream.value(const Duration(minutes: 8, seconds: 2)));
  when(
    () => player.positionStream,
  ).thenAnswer((_) => Stream.value(Duration.zero));
  when(
    () => player.playerStateStream,
  ).thenAnswer((_) => Stream.value(PlayerState(false, ProcessingState.ready)));
  return player;
}

final _iraci = Storyteller(
  id: 'st-iraci',
  projectId: 'p1',
  name: 'Dona Iraci',
  sex: StorytellerSex.female,
  externalAcceptanceConfirmed: true,
  createdAt: DateTime(2026),
);

class _Storytellers extends ProjectStorytellersNotifier {
  @override
  ProjectStorytellersState build() =>
      ProjectStorytellersState(projectId: 'p1', storytellers: [_iraci]);

  @override
  Future<void> fetch(String projectId) async {}
}

void main() {
  const recordingId = 'rec-1';

  late AppDatabase db;
  late LocalRecordingRepository repo;
  late AppLocalizations l10n;

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('en'));
  });

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = LocalRecordingRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> seedRecording({
    String uploadStatus = 'uploaded',
    String? secondaryGenreId,
    String? serverId = 'srv-1',
    String? description,
  }) => repo.insertRecording(
    localRecordingEntityToCompanion(
      LocalRecordingEntity(
        id: recordingId,
        projectId: 'p1',
        genreId: 'g1',
        userId: 'owner',
        serverId: serverId,
        title: 'The hunter and the river',
        durationSeconds: 482,
        fileSizeBytes: 2048,
        format: 'm4a',
        localFilePath: '',
        uploadStatus: uploadStatus,
        cleaningStatus: 'none',
        recordedAt: DateTime(2026, 1, 1),
        createdAt: DateTime(2026, 1, 1),
        retryCount: 0,
        uploadedBytes: 0,
      ),
    ).copyWith(
      gcsUrl: const Value('https://example.com/rec.m4a'),
      secondaryGenreId: Value(secondaryGenreId),
      description: Value(description),
    ),
  );

  Future<void> pumpScreen(
    WidgetTester tester, {
    String as = 'owner',
    SyncNotifier Function() sync = _OfflineSyncNotifier.new,
    Size size = kPhoneSize,
    ValueListenable<bool>? shown,
    AudioCacheDownloader? downloader,
    RecordingApiRepository? api,
    Map<String, String>? storytellerNames,
    String openedAs = recordingId,
    List<Override> overrides = const [],
    GoRouter? router,
    bool openFicha = false,
    bool menu = false,
  }) async {
    Widget screen = RecordingDetailScreen(
      recordingId: openedAs,
      openFicha: openFicha,
    );
    if (menu) screen = BesideMenu(child: screen);
    await pumpAtTextScale(
      tester,
      size: size,
      routerConfig: router,
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        localRecordingRepositoryProvider.overrideWithValue(repo),
        // The real Drift watch stream leaves a pending Timer that flutter_test
        // flags on teardown; the screen reads the row directly during load, so
        // an empty stream is enough here.
        localRecordingStreamProvider(
          openedAs,
        ).overrideWith((ref) => const Stream<LocalRecordingEntity?>.empty()),
        recordingApiRepositoryProvider.overrideWithValue(api ?? _FakeApiRepo()),
        if (storytellerNames != null)
          storytellerNamesProvider.overrideWith(
            (ref) async => storytellerNames,
          ),
        syncNotifierProvider.overrideWith(sync),
        genreNotifierProvider.overrideWith(_Genres.new),
        signedInAs(as),
        audioPlayerFactoryProvider.overrideWithValue(_player),
        if (downloader != null)
          audioCacheDownloaderProvider.overrideWithValue(downloader),
        ...overrides,
      ],
      child: shown == null
          ? screen
          : ValueListenableBuilder(
              valueListenable: shown,
              builder: (_, show, _) => show ? screen : const SizedBox(),
            ),
    );
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(Duration.zero);
  }

  Future<void> pumpLoaded(
    WidgetTester tester, {
    String as = 'owner',
    String uploadStatus = 'uploaded',
    String? secondaryGenreId,
    String? serverId = 'srv-1',
    String? description,
    Size size = kPhoneSize,
  }) async {
    await seedRecording(
      description: description,
      uploadStatus: uploadStatus,
      secondaryGenreId: secondaryGenreId,
      serverId: serverId,
    );
    await pumpScreen(tester, as: as, size: size);
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
  }

  testWidgets('its tip points at the player', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await pumpLoaded(tester);
    await ProviderScope.containerOf(
      tester.element(find.byType(RecordingPlayerBar)),
    ).read(seenTipsProvider.notifier).restore();
    await settleTips(tester);

    expect(find.text('Listen from anywhere'), findsOneWidget);
    expect(
      tester.widget<ScreenTipLayer>(find.byType(ScreenTipLayer)).target,
      tester.getRect(find.byType(RecordingPlayerControls)),
    );
    await unmount(tester);
  });

  testWidgets(
    'the page names both classifications by the genre\'s short name',
    (tester) async {
      await seedRecording(secondaryGenreId: 'poetic');
      await repo.updateRecording(
        recordingId,
        const LocalRecordingsCompanion(
          genreId: Value('poetic'),
          subcategoryId: Value('lament'),
        ),
      );
      await pumpScreen(tester);
      await settle(tester);

      expect(find.textContaining('Poetry · Lament'), findsOneWidget);
      expect(find.textContaining('Poetry'), findsNWidgets(2));
      expect(find.textContaining('Poetic / Song'), findsNothing);
      await unmount(tester);
    },
  );

  testWidgets('a page that could not load says so, and «Tentar de novo» brings '
      'the recording', (tester) async {
    final api = _AnsweringApi(const ServerException(statusCode: 500));
    await pumpScreen(tester, api: api, sync: _OnlineSyncNotifier.new);
    await settle(tester);

    expect(find.text(l10n.recording_loadFailed), findsOneWidget);
    expect(find.text(l10n.recording_gone), findsNothing);

    api.error = null;
    await tester.tap(find.text(l10n.common_retry));
    await settle(tester);

    expect(find.text('Told on the server'), findsOneWidget);
    expect(find.text(l10n.recording_loadFailed), findsNothing);
    await unmount(tester);
  });

  testWidgets('a recording the server deleted is gone, with nothing to retry', (
    tester,
  ) async {
    final api = _AnsweringApi(
      const ValidationException(code: 'client_404', statusCode: 404),
    );
    await pumpScreen(tester, api: api, sync: _OnlineSyncNotifier.new);
    await settle(tester);

    expect(find.text(l10n.recording_gone), findsOneWidget);
    expect(find.text(l10n.common_retry), findsNothing);
  });

  testWidgets('the recording plays from one bar, with edit audio and edit '
      'details side by side', (tester) async {
    await pumpLoaded(tester);

    expect(find.bySemanticsLabel(l10n.a11y_playAudio), findsOneWidget);
    expect(find.text('0:00 / 8:02'), findsOneWidget);
    final audio = tester.getCenter(find.text(l10n.recording_editAudio));
    final details = tester.getCenter(find.text(l10n.recording_editDetails));
    expect(audio.dy, details.dy);
    expect(audio.dx, lessThan(details.dx));
    await unmount(tester);
  });

  testWidgets('whoever may edit opens the details from the button', (
    tester,
  ) async {
    await pumpLoaded(tester);

    await tester.tap(find.text(l10n.recording_editDetails));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text(l10n.common_save), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('opened by the server id, saving the details shows the new '
      'name on the page', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await seedRecording();
    await pumpScreen(
      tester,
      sync: _ReconnectingSyncNotifier.new,
      api: _SavingApi(),
      openedAs: 'srv-1',
    );
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    (ProviderScope.containerOf(
              tester.element(find.byType(RecordingDetailScreen)),
            ).read(syncNotifierProvider.notifier)
            as _ReconnectingSyncNotifier)
        .reconnect();

    await tester.tap(find.text(l10n.recording_editDetails));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.enterText(find.byType(TextField).first, 'The new name');
    await tester.enterText(
      find.byType(TextField).last,
      'A folk tale about the river spirits.',
    );
    await tester.tap(find.text(l10n.common_save));
    await pumpUntil(
      tester,
      () => find.text(l10n.common_save).evaluate().isEmpty,
    );

    expect(find.text('The new name'), findsWidgets);
    expect((await repo.getRecordingById(recordingId))!.title, 'The new name');
    await unmount(tester);
  });

  testWidgets('opened by the server id, «Tentar de novo» on a refused edited '
      'audio sends it again and the page leaves «Falta»', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await seedRecording(uploadStatus: 'failed_refused');
    await pumpScreen(
      tester,
      sync: () => _ResendingSyncNotifier(repo),
      openedAs: 'srv-1',
    );
    await pumpUntil(
      tester,
      () => find.text(l10n.common_retry).evaluate().isNotEmpty,
    );

    await tester.tap(find.text(l10n.common_retry));
    await pumpUntil(
      tester,
      () => find.text(l10n.common_retry).evaluate().isEmpty,
    );

    expect((await repo.getRecordingById(recordingId))!.uploadStatus, 'local');
    await unmount(tester);
  });

  testWidgets('typing the refused name back is sent again, not called saved', (
    tester,
  ) async {
    await seedRecording(uploadStatus: 'failed_conflict', serverId: null);
    await pumpScreen(tester, sync: _RefusingSyncNotifier.new);
    Future<void> settle() async {
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> save(String name) async {
      await tester.enterText(find.byType(TextField).first, name);
      await tester.tap(find.text(l10n.common_save));
      await settle();
    }

    await settle();
    await tester.tap(find.text(l10n.recording_editDetails));
    await settle();
    await tester.enterText(
      find.byType(TextField).last,
      'A folk tale about the river spirits.',
    );
    await save('Another taken name');

    await save('The hunter and the river');

    expect(find.text(l10n.common_save), findsOneWidget);
    expect(find.text(l10n.recording_nameTaken), findsOneWidget);
    expect(
      (await repo.getRecordingById(recordingId))!.title,
      'The hunter and the river',
    );
    await unmount(tester);
  });

  testWidgets('whoever may not edit has both buttons off, heard as off', (
    tester,
  ) async {
    await pumpLoaded(tester, as: 'someone-else');

    for (final label in [
      l10n.recording_editAudio,
      l10n.recording_editDetails,
    ]) {
      expect(
        tester.getSemantics(find.text(label)),
        isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
      );
    }
    await unmount(tester);
  });

  group('by the window width', () {
    Future<void> pumpWindow(
      WidgetTester tester,
      double width, {
      bool web = true,
      String as = 'owner',
    }) async {
      await seedRecording(
        secondaryGenreId: 'discourse',
        description: 'About the hunt',
      );
      await pumpScreen(
        tester,
        as: as,
        size: Size(width, 800),
        overrides: [isWebPlatformProvider.overrideWithValue(web)],
      );
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 20));
      }
    }

    Finder alsoClassified() => find.textContaining(
      l10n.recording_alsoClassifiedAsLine('Discourse'),
      findRichText: true,
    );

    for (final (name, web, who, offered) in [
      ('on the web «Mudar» opens the second classification', true, 'owner', 1),
      ('who may not edit has no «Mudar»', true, 'other', 0),
      ('off the web there is no «Mudar»', false, 'owner', 0),
    ]) {
      testWidgets(name, (tester) async {
        await pumpWindow(tester, 1280, web: web, as: who);
        final change = find.text(l10n.recording_secondChange);

        expect(change, findsNWidgets(offered));
        if (offered == 1) {
          await tester.tap(change);
          await tester.pump();
          await tester.pump(const Duration(seconds: 1));
          expect(
            find.text(l10n.recording_secondClassification),
            findsOneWidget,
          );
        }
        await unmount(tester);
      });
    }

    testWidgets('from 1024 the file details sit in a second column', (
      tester,
    ) async {
      await pumpWindow(tester, 1024);

      final player = tester.getRect(find.byType(RecordingPlayerBar));
      final details = tester.getRect(find.byType(RecordingFileDetails));
      final header = tester.getRect(find.byType(RecordingPageHeader));
      expect(details.width, 340);
      expect(details.right, 1024 - 12);
      expect(details.top, header.top);
      expect((header.left, details.left - header.right), (28, 28));
      expect(tester.getRect(find.byType(RecordingAbout)).right, header.right);
      expect(alsoClassified(), findsOneWidget);
      final hint = tester.getRect(find.text(l10n.recording_spaceKeyHint));
      final controls = tester.getRect(find.byType(RecordingPlayerControls));
      expect(hint.top - controls.bottom, 6);
      expect(player.width, header.width);
      await unmount(tester);
    });

    for (final (width, start, end) in wideFrame) {
      testWidgets('at $width px the page runs from $start to $end', (
        tester,
      ) async {
        await seedRecording(description: 'About the hunt');
        wideWindow(tester, width);
        await pumpScreen(
          tester,
          size: Size(width, 900),
          menu: true,
          overrides: [isWebPlatformProvider.overrideWithValue(true)],
        );
        await settle(tester);

        expect(tester.getTopLeft(find.byType(RecordingPageHeader)).dx, start);
        final details = tester.getRect(find.byType(RecordingFileDetails));
        expect((details.width, details.right), (340, end));
        await unmount(tester);
      });
    }

    for (final (width, start, end) in [
      (1280.0, 264.0, 1264.0),
      (1920.0, 542.0, 1642.0),
    ]) {
      testWidgets('at $width px the loading page runs from $start to $end', (
        tester,
      ) async {
        wideWindow(tester, width);
        await pumpScreen(tester, size: Size(width, 900), menu: true);

        final rows = tester.getRect(find.byType(StillRows));
        expect((rows.left, rows.right), (start, end));
        await unmount(tester);
      });
    }

    testWidgets('at 1023 the page is the phone\'s one column', (tester) async {
      await pumpWindow(tester, 1023);

      final buttons = tester.getRect(find.byType(RecordingEditButtons));
      final about = tester.getRect(find.byType(RecordingAbout));
      final details = tester.getRect(find.byType(RecordingFileDetails));
      expect(about.top - buttons.bottom, 18);
      expect(details.top - about.bottom, 18);
      expect(details.width, 1023 - 32);
      expect(alsoClassified(), findsOneWidget);
      expect(find.text(l10n.recording_spaceKeyHint), findsNothing);
      await unmount(tester);
    });

    testWidgets('a wide window off the web promises no space key', (
      tester,
    ) async {
      await pumpWindow(tester, 1280, web: false);

      expect(tester.getSize(find.byType(RecordingFileDetails)).width, 340);
      expect(find.text(l10n.recording_spaceKeyHint), findsNothing);
      await unmount(tester);
    });
  });

  testWidgets('with nothing missing, the sections start 18 under the buttons', (
    tester,
  ) async {
    await pumpLoaded(tester);

    expect(find.text(l10n.recording_needsTitle), findsNothing);

    final buttons = tester.getRect(find.byType(RecordingEditButtons));
    final sections = tester.getRect(find.byType(RecordingFileDetails));
    expect(sections.top - buttons.bottom, 18);
    await unmount(tester);
  });

  testWidgets('a name taken on sending shows «Falta» 18 under the buttons, '
      'and «Trocar o nome» opens the details', (tester) async {
    await pumpLoaded(tester, uploadStatus: 'failed_conflict');

    final buttons = tester.getRect(find.byType(RecordingEditButtons));
    final block = tester.getRect(find.byType(RecordingNeedsBlock));
    expect(block.top - buttons.bottom, 18);
    expect(find.text(l10n.recording_needNameTaken), findsOneWidget);

    await tester.tap(find.text(l10n.recording_needRename));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text(l10n.common_save), findsOneWidget);
    await unmount(tester);
  });

  Future<void> tapAndSettle(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  testWidgets('«Escrever descrição» opens the details saying the description '
      'is short', (tester) async {
    await pumpLoaded(
      tester,
      uploadStatus: 'failed_description',
      description: 'Short',
    );

    await tester.tap(find.text(l10n.recording_needWriteDescription));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text(l10n.recording_descriptionTooShortToSend), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('a take parked for a description nobody wrote shows no alert', (
    tester,
  ) async {
    await pumpLoaded(
      tester,
      uploadStatus: 'failed_description',
      serverId: null,
    );

    expect(find.text(l10n.sendState_needsYou), findsNothing);
    expect(find.text(l10n.recording_needWriteDescription), findsNothing);
    await unmount(tester);
  });

  testWidgets('«Tentar de novo» puts a stopped send back in the queue', (
    tester,
  ) async {
    await pumpLoaded(tester, uploadStatus: 'failed_exhausted');

    await tapAndSettle(tester, l10n.common_retry);

    expect((await repo.getRecordingById(recordingId))!.uploadStatus, 'local');
    expect(find.text(l10n.recording_deleteEverywhereTitle), findsNothing);
    await unmount(tester);
  });

  testWidgets('«Excluir» on audio gone from the device asks to delete', (
    tester,
  ) async {
    await pumpLoaded(tester, uploadStatus: 'failed_missing_file');

    await tapAndSettle(tester, l10n.common_delete);

    expect(find.text(l10n.recording_deleteEverywhereTitle), findsOneWidget);
    expect(
      (await repo.getRecordingById(recordingId))!.uploadStatus,
      'failed_missing_file',
    );
    await unmount(tester);
  });

  testWidgets('«Tirar a outra» clears the secondary equal to the primary', (
    tester,
  ) async {
    await pumpLoaded(tester, secondaryGenreId: 'g1');

    await tapAndSettle(tester, l10n.recording_needRemoveSecondary);

    expect((await repo.getRecordingById(recordingId))!.secondaryGenreId, null);
    expect(find.text(l10n.common_save), findsNothing);
    await unmount(tester);
  });

  testWidgets('opened by the server id, «Tirar a outra» clears the secondary '
      'and the page leaves «Falta»', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await seedRecording(secondaryGenreId: 'g1');
    await pumpScreen(tester, openedAs: 'srv-1');
    await pumpUntil(
      tester,
      () => find.text(l10n.recording_needRemoveSecondary).evaluate().isNotEmpty,
    );

    await tester.tap(find.text(l10n.recording_needRemoveSecondary));
    await pumpUntil(
      tester,
      () => find.text(l10n.recording_needRemoveSecondary).evaluate().isEmpty,
    );

    expect((await repo.getRecordingById(recordingId))!.secondaryGenreId, null);
    await unmount(tester);
  });

  group('«Completar ficha»', () {
    late _SavingApi api;

    Future<LocalRecording> stored() async =>
        (await repo.getRecordingById(recordingId))!;

    setUp(() => SharedPreferences.setMockInitialValues({}));

    Future<void> answer(WidgetTester tester, String label, String next) async {
      await tester.tap(find.text(label));
      await pumpUntil(tester, () => find.text(next).evaluate().isNotEmpty);
      await tester.pump(const Duration(seconds: 1));
    }

    Future<void> openFicha(
      WidgetTester tester, {
      String openedAs = recordingId,
      bool online = true,
      Future<void>? unreachableAfter,
      List<String> owed = const ['missing_classification'],
      String? first,
      List<ReviewFlag>? left,
      String? held,
      bool fromNotice = false,
    }) async {
      api = _SavingApi(unreachableAfter: unreachableAfter, flags: left);
      await seedRecording();
      await repo.updateRecording(
        recordingId,
        LocalRecordingsCompanion(
          storytellerId: const Value('st-1'),
          description: Value(held),
          genreId: const Value(kUnclassifiedGenreId),
          reviewFlagsJson: Value(
            encodeReviewFlags([
              for (final code in owed) ReviewFlag(code: code, origin: 'server'),
            ]),
          ),
        ),
      );
      await pumpScreen(
        tester,
        sync: _ReconnectingSyncNotifier.new,
        api: api,
        overrides: [
          projectStorytellersNotifierProvider.overrideWith(_Storytellers.new),
          recentStorytellersProvider.overrideWith((_) async => [_iraci]),
        ],
        storytellerNames: {'st-1': 'Dona Iraci'},
        openedAs: openedAs,
        openFicha: fromNotice,
      );
      if (fromNotice) {
        return pumpUntil(
          tester,
          () =>
              find.text(first ?? l10n.saveForm_whatGenre).evaluate().isNotEmpty,
        );
      }
      await pumpUntil(
        tester,
        () => find.text(l10n.recording_completeFicha).evaluate().isNotEmpty,
      );
      if (online) {
        (ProviderScope.containerOf(
                  tester.element(find.byType(RecordingDetailScreen)),
                ).read(syncNotifierProvider.notifier)
                as _ReconnectingSyncNotifier)
            .reconnect();
      }
      await answer(
        tester,
        l10n.recording_completeFicha,
        first ?? l10n.saveForm_whatGenre,
      );
    }

    testWidgets('opened by the server id, an answer is saved on the '
        'recording', (tester) async {
      await openFicha(tester, openedAs: 'srv-1');

      await answer(
        tester,
        'Narrative',
        l10n.saveForm_subcategoryOf('Narrative'),
      );

      expect((await stored()).genreId, 'narrative');
      await unmount(tester);
    });

    testWidgets('opened from the import notice, the ficha itself shows', (
      tester,
    ) async {
      await openFicha(tester, fromNotice: true);

      expect(find.text(l10n.saveForm_whatGenre), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('who told it is on the device and the server once tapped', (
      tester,
    ) async {
      await openFicha(
        tester,
        owed: ['missing_storyteller'],
        first: l10n.saveForm_whoTold,
      );
      await tester.pump(const Duration(seconds: 1));

      await tester.tap(find.text('Dona Iraci'));
      await pumpUntil(
        tester,
        () => find.text(l10n.saveForm_whoTold).evaluate().isEmpty,
      );

      expect((await stored()).storytellerId, 'st-iraci');
      expect(api.sent.single.storytellerId, 'st-iraci');
      await unmount(tester);
    });

    testWidgets('«Salvar» puts the description on the device and the '
        'server, and the page says the ficha is complete', (tester) async {
      await openFicha(
        tester,
        owed: ['insufficient_description'],
        first: l10n.saveForm_whatAboutRecording,
        left: const [],
      );
      await tester.pump(const Duration(seconds: 1));

      const about = 'The river rose and took the bridge.';
      await tester.enterText(find.byType(TextField), about);
      await tester.tap(find.text(l10n.common_save));
      await pumpUntil(
        tester,
        () => find.text(l10n.saveForm_whatAboutRecording).evaluate().isEmpty,
      );

      expect((await stored()).description, about);
      expect(api.sent.single.description, about);
      await pumpUntil(
        tester,
        () => find.text(l10n.recording_fichaComplete).evaluate().isNotEmpty,
      );
      expect(find.text(l10n.recording_completeFicha), findsNothing);
      await unmount(tester);
    });

    testWidgets('«Depois» keeps the earlier answer and the recording still '
        'owes the description', (tester) async {
      await openFicha(
        tester,
        owed: ['missing_storyteller', 'insufficient_description'],
        first: l10n.saveForm_whoTold,
        left: const [
          ReviewFlag(code: 'insufficient_description', origin: 'server'),
        ],
      );
      await tester.pump(const Duration(seconds: 1));
      await answer(tester, 'Dona Iraci', l10n.saveForm_whatAboutRecording);

      await tester.tap(find.text(l10n.saveForm_later));
      await pumpUntil(
        tester,
        () => find.text(l10n.saveForm_whatAboutRecording).evaluate().isEmpty,
      );
      await tester.pump(const Duration(seconds: 1));

      expect((await stored()).storytellerId, 'st-iraci');
      expect(find.text(l10n.recording_completeFicha), findsOneWidget);
      expect(find.text(l10n.recording_fichaComplete), findsNothing);
      await unmount(tester);
    });

    testWidgets('«Salvar» sends a description the device already holds but '
        'the server does not', (tester) async {
      const about = 'The river rose and took the bridge.';
      await openFicha(
        tester,
        owed: ['insufficient_description'],
        first: l10n.saveForm_whatAboutRecording,
        held: about,
      );
      await tester.pump(const Duration(seconds: 1));

      await tester.tap(find.text(l10n.common_save));
      await pumpUntil(
        tester,
        () => find.text(l10n.saveForm_whatAboutRecording).evaluate().isEmpty,
      );

      expect(api.sent.single.description, about);
      await unmount(tester);
    });

    testWidgets('the question names who told the story', (tester) async {
      await openFicha(tester);

      expect(find.textContaining('Dona Iraci · 8:02'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('each answer is on the device and the server before the next '
        'question shows', (tester) async {
      await openFicha(tester);

      await answer(
        tester,
        'Narrative',
        l10n.saveForm_subcategoryOf('Narrative'),
      );
      expect((await stored()).genreId, 'narrative');
      expect(api.sent.single.genreId, 'narrative');

      await answer(tester, l10n.sub_originStory, l10n.saveForm_howWasSpeech);
      expect((await stored()).subcategoryId, 'origin');
      expect(api.sent.last.subcategoryId, 'origin');

      await tester.tap(find.text(l10n.register_casual));
      await pumpUntil(
        tester,
        () => find.text(l10n.saveForm_howWasSpeech).evaluate().isEmpty,
      );
      final saved = await stored();
      expect(
        (saved.genreId, saved.subcategoryId, saved.registerId),
        ('narrative', 'origin', 'casual'),
      );
      expect(api.sent.last.registerId, 'casual');
      expect(api.sent, hasLength(3));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(l10n.recording_savedOnDeviceOnly), findsNothing);
      await unmount(tester);
    });

    testWidgets('answers kept only on the device are told once, when the '
        'sheet closes', (tester) async {
      await openFicha(tester, online: false);

      await answer(
        tester,
        'Narrative',
        l10n.saveForm_subcategoryOf('Narrative'),
      );
      await answer(tester, l10n.sub_originStory, l10n.saveForm_howWasSpeech);
      expect(find.text(l10n.recording_savedOnDeviceOnly), findsNothing);

      await tester.tap(find.text(l10n.register_casual));
      await pumpUntil(
        tester,
        () => find.text(l10n.saveForm_howWasSpeech).evaluate().isEmpty,
      );

      expect(find.text(l10n.recording_savedOnDeviceOnly), findsOneWidget);
      expect((await stored()).registerId, 'casual');
      await unmount(tester);
    });

    testWidgets('an answer still saving when the sheet closes is told too, '
        'once it stays on the device', (tester) async {
      final network = Completer<void>();
      await openFicha(tester, unreachableAfter: network.future);

      await tester.tap(find.text('Narrative'));
      await tester.pump();
      await tester.tap(find.bySemanticsLabel(l10n.common_close).last);
      await pumpUntil(
        tester,
        () => find.text(l10n.saveForm_whatGenre).evaluate().isEmpty,
      );
      network.complete();
      await pumpUntil(
        tester,
        () => find.text(l10n.recording_savedOnDeviceOnly).evaluate().isNotEmpty,
      );

      expect((await stored()).genreId, 'narrative');
      await unmount(tester);
    });

    group('imported with two others', () {
      const others = {
        'rec-2': ('relato-aldeia', 'A aldeia mudou depois da cheia.'),
        'rec-3': ('canto-roca', 'O canto de quem planta a roça.'),
      };
      const ficha = ('narrative', 'origin', 'casual', 'st-iraci');

      Future<void> openTogether(
        WidgetTester tester, {
        String? deleted,
        ValueListenable<bool>? shown,
        LocalRecordingsCompanion? second,
        LocalRecordingsCompanion? third,
      }) async {
        await seedRecording(serverId: null, uploadStatus: 'local');
        await repo.updateRecording(
          recordingId,
          const LocalRecordingsCompanion(genreId: Value(kUnclassifiedGenreId)),
        );
        for (final MapEntry(key: id, value: (title, about)) in {
          ...others,
          'rec-4': ('cantiga', null),
          'rec-5': ('outra-vez', null),
        }.entries) {
          await repo.insertRecording(
            LocalRecordingsCompanion.insert(
              id: id,
              projectId: 'p1',
              genreId: kUnclassifiedGenreId,
              userId: const Value('owner'),
              title: Value(title),
              description: Value(about),
              durationSeconds: const Value(60),
              fileSizeBytes: const Value(10),
              format: const Value('m4a'),
              localFilePath: '/audio/$id.m4a',
              recordedAt: DateTime(2026, 1, 1),
            ),
          );
        }
        await repo.updateRecording(
          'rec-4',
          const LocalRecordingsCompanion(
            genreId: Value('discourse'),
            registerId: Value('formal'),
            storytellerId: Value('st-1'),
          ),
        );
        if (second != null) await repo.updateRecording('rec-2', second);
        if (third != null) await repo.updateRecording('rec-3', third);
        if (deleted != null) await repo.deleteRecording(deleted);
        await pumpScreen(
          tester,
          shown: shown,
          overrides: [
            projectStorytellersNotifierProvider.overrideWith(_Storytellers.new),
            recentStorytellersProvider.overrideWith((_) async => [_iraci]),
            importedTogetherProvider.overrideWith(
              (_) => [
                [recordingId, ...others.keys, 'rec-4'],
                ['rec-5'],
              ],
            ),
          ],
        );
        await pumpUntil(
          tester,
          () => find.text(l10n.recording_completeFicha).evaluate().isNotEmpty,
        );
        await answer(
          tester,
          l10n.recording_completeFicha,
          l10n.saveForm_whatGenre,
        );
      }

      Future<void> answerAllButTheDescription(WidgetTester tester) async {
        await answer(
          tester,
          'Narrative',
          l10n.saveForm_subcategoryOf('Narrative'),
        );
        await answer(tester, l10n.sub_originStory, l10n.saveForm_howWasSpeech);
        await answer(tester, l10n.register_casual, l10n.saveForm_whoTold);
        await answer(tester, 'Dona Iraci', l10n.saveForm_whatAboutRecording);
      }

      Future<void> leave(WidgetTester tester, [Finder? by]) async {
        if (by != null) await tester.tap(by);
        for (var i = 0; i < 20; i++) {
          await tester.runAsync(() => Future<void>.delayed(Durations.short1));
          await tester.pump(Durations.short1);
        }
      }

      Future<Map<String, Object?>> stored() async => {
        for (final id in others.keys)
          id: switch (await repo.getRecordingById(id)) {
            null => null,
            final r => (
              (r.genreId, r.subcategoryId, r.registerId, r.storytellerId),
              (r.title, r.description, r.localFilePath),
            ),
          },
      };

      Object? own(String id, [Object? got]) => (
        got ?? (kUnclassifiedGenreId, null, null, null),
        (others[id]!.$1, others[id]!.$2, '/audio/$id.m4a'),
      );

      testWidgets('with the switch on, «Salvar» gives the others the genre, '
          'kind, way of speaking and storyteller, and nothing of their own '
          'changes', (tester) async {
        await openTogether(tester);
        await answerAllButTheDescription(tester);
        expect(find.text(l10n.recording_useFichaForOthers(2)), findsOneWidget);
        expect(find.text('relato-aldeia and canto-roca'), findsOneWidget);

        await tester.enterText(
          find.byType(TextField),
          'The river rose and took the bridge.',
        );
        await leave(tester, find.text(l10n.common_save));

        expect(await stored(), {
          'rec-2': own('rec-2', ficha),
          'rec-3': own('rec-3', ficha),
        });
        expect(
          (await repo.getRecordingById('rec-5'))!.genreId,
          kUnclassifiedGenreId,
        );
        await unmount(tester);
      });

      testWidgets('a file with its own genre keeps it and its missing kind, '
          'and gets only the way of speaking and the storyteller', (
        tester,
      ) async {
        await openTogether(
          tester,
          second: const LocalRecordingsCompanion(genreId: Value('discourse')),
        );
        await answerAllButTheDescription(tester);

        await leave(tester, find.text(l10n.saveForm_later));

        expect(await stored(), {
          'rec-2': own('rec-2', ('discourse', null, 'casual', 'st-iraci')),
          'rec-3': own('rec-3', ficha),
        });
        await unmount(tester);
      });

      testWidgets('what a file already has is kept: its own kind, way of '
          'speaking and storyteller', (tester) async {
        await openTogether(
          tester,
          second: const LocalRecordingsCompanion(
            genreId: Value('narrative'),
            subcategoryId: Value('personal'),
            registerId: Value('formal'),
          ),
          third: const LocalRecordingsCompanion(storytellerId: Value('st-1')),
        );
        await answerAllButTheDescription(tester);

        await leave(tester, find.text(l10n.saveForm_later));

        expect(await stored(), {
          'rec-2': own('rec-2', (
            'narrative',
            'personal',
            'formal',
            'st-iraci',
          )),
          'rec-3': own('rec-3', ('narrative', 'origin', 'casual', 'st-1')),
        });
        await unmount(tester);
      });

      testWidgets('a genre that would equal a file\'s second classification '
          'is not given to it', (tester) async {
        await openTogether(
          tester,
          second: const LocalRecordingsCompanion(
            secondaryGenreId: Value('narrative'),
            secondarySubcategoryId: Value('origin'),
            secondaryRegisterId: Value('casual'),
          ),
        );
        await answerAllButTheDescription(tester);

        await leave(tester, find.text(l10n.saveForm_later));

        expect(
          (await stored())['rec-2'],
          own('rec-2', (kUnclassifiedGenreId, null, 'casual', 'st-iraci')),
        );
        await unmount(tester);
      });

      for (final (way, close)
          in <(String, Future<void> Function(WidgetTester))>[
            (
              'the close disc',
              (tester) =>
                  tester.tap(find.bySemanticsLabel(l10n.common_close).last),
            ),
            ('the system back', (tester) => tester.binding.handlePopRoute()),
          ]) {
        testWidgets('the last step closed by $way gives the others nothing', (
          tester,
        ) async {
          await openTogether(tester);
          await answerAllButTheDescription(tester);

          await close(tester);
          await leave(tester);

          expect(find.text(l10n.saveForm_whatAboutRecording), findsNothing);
          expect(await stored(), {
            'rec-2': own('rec-2'),
            'rec-3': own('rec-3'),
          });
          await unmount(tester);
        });
      }

      testWidgets('the page closed under the ficha still gives it to both', (
        tester,
      ) async {
        final shown = ValueNotifier(true);
        await openTogether(tester, shown: shown);
        await answerAllButTheDescription(tester);

        shown.value = false;
        await tester.pump();
        await leave(tester, find.text(l10n.saveForm_later));

        expect(await stored(), {
          'rec-2': own('rec-2', ficha),
          'rec-3': own('rec-3', ficha),
        });
        await unmount(tester);
      });

      testWidgets('with the switch off, only this recording changes', (
        tester,
      ) async {
        await openTogether(tester);
        await answerAllButTheDescription(tester);

        await tester.tap(find.text(l10n.recording_useFichaForOthers(2)));
        await tester.pump();
        await leave(tester, find.text(l10n.saveForm_later));

        expect(await stored(), {'rec-2': own('rec-2'), 'rec-3': own('rec-3')});
        await unmount(tester);
      });

      testWidgets('one deleted before: the other gets the ficha and the '
          'deleted one stays gone', (tester) async {
        await openTogether(tester, deleted: 'rec-3');
        await answerAllButTheDescription(tester);
        expect(find.text(l10n.recording_useFichaForOthers(1)), findsOneWidget);

        await leave(tester, find.text(l10n.saveForm_later));

        expect(await stored(), {'rec-2': own('rec-2', ficha), 'rec-3': null});
        await unmount(tester);
      });

      testWidgets('closed before the last step, the others get nothing', (
        tester,
      ) async {
        await openTogether(tester);
        await answer(
          tester,
          'Narrative',
          l10n.saveForm_subcategoryOf('Narrative'),
        );

        await leave(tester, find.bySemanticsLabel(l10n.common_close).last);

        expect(await stored(), {'rec-2': own('rec-2'), 'rec-3': own('rec-3')});
        await unmount(tester);
      });

      testWidgets('«Depois» on the description with the switch on gives the '
          'others the four and no description', (tester) async {
        await openTogether(tester);
        await answerAllButTheDescription(tester);

        await leave(tester, find.text(l10n.saveForm_later));

        expect(await stored(), {
          'rec-2': own('rec-2', ficha),
          'rec-3': own('rec-3', ficha),
        });
        await unmount(tester);
      });
    });

    testWidgets('closing after the first answer keeps it and leaves the rest '
        'missing', (tester) async {
      await openFicha(tester);

      await answer(
        tester,
        'Narrative',
        l10n.saveForm_subcategoryOf('Narrative'),
      );
      await tester.tap(find.bySemanticsLabel(l10n.common_close).last);
      await pumpUntil(
        tester,
        () => find
            .text(l10n.saveForm_subcategoryOf('Narrative'))
            .evaluate()
            .isEmpty,
      );

      final saved = await stored();
      expect(
        (saved.genreId, saved.subcategoryId, saved.registerId),
        ('narrative', null, null),
      );
      expect(api.sent, hasLength(1));
      expect(find.text(l10n.saveForm_subcategoryOf('Narrative')), findsNothing);
      await unmount(tester);
    });
  });

  Future<void> openMenu(WidgetTester tester) async {
    await tester.tap(find.bySemanticsLabel(l10n.common_moreActions));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('whoever may edit finds the five actions under ⋮', (
    tester,
  ) async {
    await pumpLoaded(tester);

    await openMenu(tester);

    for (final word in [
      l10n.classify_action,
      l10n.recording_menuDownloadAudio,
      l10n.recording_menuReplaceAudio,
      l10n.recording_menuMarkCleaning,
      l10n.common_delete,
    ]) {
      expect(find.text(word), findsOneWidget);
    }
    await unmount(tester);
  });

  testWidgets('a recording only on the server never offers «Trocar o áudio»', (
    tester,
  ) async {
    final api = _AnsweringApi(null);
    await pumpScreen(tester, api: api, sync: _OnlineSyncNotifier.new);
    await settle(tester);

    await openMenu(tester);

    expect(find.text(l10n.recording_menuMarkCleaning), findsOneWidget);
    expect(find.text(l10n.recording_menuReplaceAudio), findsNothing);
    await unmount(tester);
  });

  testWidgets('a picker that fails says the audio was not replaced', (
    tester,
  ) async {
    FilePicker.platform = _BrokenPicker();
    await pumpLoaded(tester, uploadStatus: 'local', serverId: null);

    await openMenu(tester);
    await tester.tap(find.text(l10n.recording_menuReplaceAudio));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text(l10n.recording_replaceFailed), findsOneWidget);
    await unmount(tester);
  });

  group('«Trocar o áudio» on a sent recording whose audio left the phone', () {
    Future<_CountingPicker> tapReplace(
      WidgetTester tester, {
      String uploadStatus = 'uploaded',
      String? serverId = 'srv-1',
    }) async {
      final picker = _CountingPicker();
      FilePicker.platform = picker;
      await pumpLoaded(tester, uploadStatus: uploadStatus, serverId: serverId);
      await openMenu(tester);
      await tester.tap(find.text(l10n.recording_menuReplaceAudio));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      return picker;
    }

    testWidgets('asks first, and «Cancelar» changes nothing', (tester) async {
      final picker = await tapReplace(tester);

      expect(find.text(l10n.recording_replaceForGoodTitle), findsOneWidget);
      expect(find.text(l10n.recording_replaceForGoodMessage), findsOneWidget);
      await tester.tap(find.text(l10n.common_cancel));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(picker.opened, 0);
      expect(find.text(l10n.recording_replaceForGoodTitle), findsNothing);
      await unmount(tester);
    });

    testWidgets('«Trocar» goes on to the picker', (tester) async {
      final picker = await tapReplace(tester);

      await tester.tap(find.text(l10n.recording_replaceForGoodConfirm));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(picker.opened, 1);
      await unmount(tester);
    });

    testWidgets('«Trocar» and a picked file ask nothing a second time', (
      tester,
    ) async {
      await tapReplace(tester);
      final picker = _CountingPicker(meanwhile: () async => '/picked/new.wav');
      FilePicker.platform = picker;

      await tester.tap(find.text(l10n.recording_replaceForGoodConfirm));
      for (var i = 0; i < 8; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }

      expect(picker.opened, 1);
      expect(find.text(l10n.recording_replaceForGoodTitle), findsNothing);
      expect(find.text(l10n.recording_replaceFormatMismatch('M4A')), findsOne);
      await unmount(tester);
    });

    testWidgets('a recording only on the phone asks nothing', (tester) async {
      final picker = await tapReplace(
        tester,
        uploadStatus: 'local',
        serverId: null,
      );

      expect(find.text(l10n.recording_replaceForGoodTitle), findsNothing);
      expect(picker.opened, 1);
      await unmount(tester);
    });
  });

  group('«Trocar o áudio» with the old audio on the phone', () {
    late File old;

    Future<void> seedWithOldFile(WidgetTester tester, String status) async {
      final folder = Directory.systemTemp.createTempSync();
      addTearDown(() => folder.deleteSync(recursive: true));
      SharedPreferences.setMockInitialValues({});
      const channel = MethodChannel('plugins.flutter.io/path_provider');
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (_) async => folder.path);
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      old = File('${folder.path}/rec.m4a')..writeAsBytesSync([1, 2, 3]);
      await seedRecording(uploadStatus: status);
      await repo.updateRecording(
        recordingId,
        LocalRecordingsCompanion(localFilePath: Value(old.path)),
      );
    }

    Future<void> tapReplace(WidgetTester tester) async {
      await pumpScreen(tester);
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 20));
      }
      await openMenu(tester);
      await tester.tap(find.text(l10n.recording_menuReplaceAudio));
      for (var i = 0; i < 8; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    testWidgets('a sent recording asks nothing and opens the picker', (
      tester,
    ) async {
      final picker = _CountingPicker();
      FilePicker.platform = picker;
      await seedWithOldFile(tester, 'uploaded');

      await tapReplace(tester);

      expect(find.text(l10n.recording_replaceForGoodTitle), findsNothing);
      expect(picker.opened, 1);
      await unmount(tester);
    });

    testWidgets('an upload that ends and clears it while the picker is open '
        'asks before the project audio is replaced for good', (tester) async {
      FilePicker.platform = _CountingPicker(
        meanwhile: () async {
          await repo.updateRecording(
            recordingId,
            const LocalRecordingsCompanion(uploadStatus: Value('uploaded')),
          );
          old.deleteSync();
          return '${old.parent.path}/new.m4a';
        },
      );
      await seedWithOldFile(tester, 'uploading');

      await tapReplace(tester);

      expect(find.text(l10n.recording_replaceForGoodTitle), findsOneWidget);
      await unmount(tester);
    });
  });

  testWidgets('the ⋮ disc is announced only as «More actions»', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpLoaded(tester);

    final node = tester.getSemantics(
      find.byType(PopupMenuButton<VoidCallback>),
    );

    expect(node.label, isNot(contains('Show menu')));
    expect(node.tooltip, isEmpty);
    expect(find.bySemanticsLabel(l10n.common_moreActions), findsOneWidget);
    handle.dispose();
    await unmount(tester);
  });

  group('classificar', () {
    late _SavingApi api;

    setUp(() => SharedPreferences.setMockInitialValues({}));

    Future<void> answer(WidgetTester tester, String label, String next) async {
      await tester.tap(find.text(label).last);
      await pumpUntil(tester, () => find.text(next).evaluate().isNotEmpty);
      await tester.pump(const Duration(seconds: 1));
    }

    Future<void> answerLast(WidgetTester tester, String label) async {
      await tester.tap(find.text(label).last);
      await pumpUntil(
        tester,
        () => find.text(l10n.saveForm_howWasSpeech).evaluate().isEmpty,
      );
    }

    Future<void> openClassificar(
      WidgetTester tester, {
      required LocalRecordingsCompanion classification,
      String? serverId = 'srv-1',
    }) async {
      api = _SavingApi();
      await seedRecording(serverId: serverId);
      await repo.updateRecording(recordingId, classification);
      await pumpScreen(tester, sync: _ReconnectingSyncNotifier.new, api: api);
      await pumpUntil(
        tester,
        () => find
            .bySemanticsLabel(l10n.common_moreActions)
            .evaluate()
            .isNotEmpty,
      );
      (ProviderScope.containerOf(
                tester.element(find.byType(RecordingDetailScreen)),
              ).read(syncNotifierProvider.notifier)
              as _ReconnectingSyncNotifier)
          .reconnect();
      await openMenu(tester);
      await answer(tester, l10n.classify_action, l10n.saveForm_whatGenre);
    }

    const classified = LocalRecordingsCompanion(
      genreId: Value('narrative'),
      subcategoryId: Value('origin'),
      registerId: Value('casual'),
      secondaryGenreId: Value('discourse'),
      secondarySubcategoryId: Value('public-speech'),
      secondaryRegisterId: Value('ceremonial'),
    );

    testWidgets(
      'a classified recording walks genre, kind and way, and keeps its second classification',
      (tester) async {
        await openClassificar(tester, classification: classified);

        await answer(
          tester,
          'Discourse',
          l10n.saveForm_subcategoryOf('Discourse'),
        );
        await answer(tester, 'Assembly', l10n.saveForm_howWasSpeech);
        await answerLast(tester, l10n.register_formal);

        final saved = (await repo.getRecordingById(recordingId))!;
        expect(
          (saved.genreId, saved.subcategoryId, saved.registerId),
          ('discourse', 'assembly', 'formal'),
        );
        expect(
          (
            saved.secondaryGenreId,
            saved.secondarySubcategoryId,
            saved.secondaryRegisterId,
          ),
          ('discourse', 'public-speech', 'ceremonial'),
        );
        expect(
          api.sent.last.toJson().keys,
          isNot(contains('secondary_genre_id')),
        );
        expect(api.sent.last.registerId, 'formal');
        await tester.pump(const Duration(seconds: 1));
        expect(find.text(l10n.recording_fichaComplete), findsNothing);
        await unmount(tester);
      },
    );

    testWidgets('a new genre clears the old kind, on the device and the '
        'server', (tester) async {
      await openClassificar(tester, classification: classified);

      await answer(
        tester,
        'Discourse',
        l10n.saveForm_subcategoryOf('Discourse'),
      );
      await tester.tap(find.bySemanticsLabel(l10n.common_close).last);
      await pumpUntil(
        tester,
        () => find
            .text(l10n.saveForm_subcategoryOf('Discourse'))
            .evaluate()
            .isEmpty,
      );

      final saved = (await repo.getRecordingById(recordingId))!;
      expect(
        (saved.genreId, saved.subcategoryId, saved.registerId),
        ('discourse', null, 'casual'),
      );
      expect(saved.secondarySubcategoryId, 'public-speech');
      expect(api.sent.single.subcategoryId, kUnclassifiedSubcategoryId);
      expect(api.sent.single.registerId, isNull);
      await unmount(tester);
    });

    testWidgets('a classified recording the server has not got yet saves '
        'each answer on the device only', (tester) async {
      await openClassificar(tester, classification: classified, serverId: null);

      await answer(
        tester,
        'Discourse',
        l10n.saveForm_subcategoryOf('Discourse'),
      );

      final saved = (await repo.getRecordingById(recordingId))!;
      expect(
        (saved.genreId, saved.secondaryRegisterId),
        ('discourse', 'ceremonial'),
      );
      expect(api.sent, isEmpty);
      await unmount(tester);
    });

    testWidgets('a recording with no classification walks the same steps '
        'with nothing chosen, each answer saved', (tester) async {
      await openClassificar(
        tester,
        classification: LocalRecordingsCompanion(
          genreId: const Value(kUnclassifiedGenreId),
          reviewFlagsJson: Value(
            encodeReviewFlags(const [
              ReviewFlag(code: 'missing_classification', origin: 'server'),
            ]),
          ),
        ),
      );
      void nothingChosen(String label) => expect(
        tester.getSemantics(find.bySemanticsLabel(RegExp('^$label')).last),
        isSemantics(isSelected: false),
      );

      nothingChosen('Narrative');
      await answer(
        tester,
        'Narrative',
        l10n.saveForm_subcategoryOf('Narrative'),
      );
      nothingChosen(l10n.sub_originStory);
      await answer(tester, l10n.sub_originStory, l10n.saveForm_howWasSpeech);
      nothingChosen(l10n.register_casual);
      await answerLast(tester, l10n.register_casual);

      final saved = (await repo.getRecordingById(recordingId))!;
      expect(
        (saved.genreId, saved.subcategoryId, saved.registerId),
        ('narrative', 'origin', 'casual'),
      );
      expect(api.sent, hasLength(3));
      await unmount(tester);
    });
  });

  testWidgets('whoever may not edit finds only «Baixar o áudio» under ⋮', (
    tester,
  ) async {
    await pumpLoaded(tester, as: 'someone-else');

    await openMenu(tester);

    expect(find.text(l10n.recording_menuDownloadAudio), findsOneWidget);
    for (final word in [
      l10n.classify_action,
      l10n.recording_menuReplaceAudio,
      l10n.recording_menuMarkCleaning,
      l10n.common_delete,
    ]) {
      expect(find.text(word), findsNothing);
    }
    await unmount(tester);
  });

  for (final still in [false, true]) {
    testWidgets('a mark for cleaning is undone from its notice'
        '${still ? ', with animations off' : ''}', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(disableAnimations: still);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await pumpLoaded(tester);
      Future<String> cleaning() async =>
          (await repo.getRecordingById(recordingId))!.cleaningStatus;

      await openMenu(tester);
      await tapAndSettle(tester, l10n.recording_menuMarkCleaning);
      expect(find.text(l10n.recording_markedForCleaning), findsOneWidget);
      expect(await cleaning(), 'needs_cleaning');
      await tapAndSettle(tester, l10n.common_undo);
      await tester.pump(const Duration(seconds: 1));

      expect(await cleaning(), 'none');
      await openMenu(tester);
      expect(find.text(l10n.recording_menuMarkCleaning), findsOneWidget);
      await unmount(tester);
    });
  }

  testWidgets('«Baixar o áudio» offline, with no audio on the device, says it '
      'needs internet and asks nothing', (tester) async {
    await pumpLoaded(tester);

    await openMenu(tester);
    await tapAndSettle(tester, l10n.recording_menuDownloadAudio);

    expect(find.text(l10n.recording_downloadNeedsInternet), findsOneWidget);
    expect(find.text(l10n.recording_notOnThisDevice), findsNothing);
    await unmount(tester);
  });

  for (final download in [false, true]) {
    testWidgets('cutting a recording only on the internet asks «Download '
        'before cutting»; «${download ? 'Download' : 'Not now'}» '
        '${download ? 'downloads and opens the cut' : 'stays'}', (
      tester,
    ) async {
      final folder = Directory.systemTemp.createTempSync();
      addTearDown(() => folder.deleteSync(recursive: true));
      final audio = File('${folder.path}/rec.m4a')..writeAsBytesSync([0]);
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) =>
                const RecordingDetailScreen(recordingId: recordingId),
          ),
          GoRoute(
            path: '/recording/:id/trim',
            builder: (_, _) => const Text('the cut'),
          ),
        ],
      );
      addTearDown(router.dispose);
      Future<void> settleWithDisk() async {
        for (var i = 0; i < 12; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      SharedPreferences.setMockInitialValues({});
      await seedRecording();
      await pumpScreen(
        tester,
        router: router,
        downloader: ({required url, required format}) async => audio.path,
      );
      await settleWithDisk();

      await tester.tap(find.text(l10n.recording_editAudio));
      await settleWithDisk();

      expect(find.text('Download before cutting'), findsOneWidget);
      expect(
        find.text('This recording is not on this device.'),
        findsOneWidget,
      );
      expect(
        tester
            .widget<AppButton>(find.widgetWithText(AppButton, 'Download'))
            .sign,
        Sign.import,
      );

      await tester.tap(find.text(download ? 'Download' : 'Not now'));
      await settleWithDisk();

      expect(find.text('Download before cutting'), findsNothing);
      expect(find.text(l10n.recording_audioNotAvailable), findsNothing);
      expect(find.text('the cut'), download ? findsOneWidget : findsNothing);
      expect(
        (await repo.getRecordingById(recordingId))!.localFilePath,
        download ? audio.path : '',
      );
      await unmount(tester);
    });
  }

  for (final leave in [false, true]) {
    testWidgets(
      leave
          ? 'a download goes on after the page is left: the recording keeps '
                'the audio and nothing is shared'
          : 'a download with the page open keeps the audio and shares it once',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final arrives = Completer<String>();
        final shown = ValueNotifier(true);
        final folder = Directory.systemTemp.createTempSync();
        addTearDown(() => folder.deleteSync(recursive: true));
        final audio = File('${folder.path}/rec.m4a')..writeAsBytesSync([0]);
        const share = MethodChannel('dev.fluttercommunity.plus/share');
        var shares = 0;
        final messenger = tester.binding.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(share, (_) async => shares++);
        addTearDown(() => messenger.setMockMethodCallHandler(share, null));
        await seedRecording();
        await pumpScreen(
          tester,
          sync: _ReconnectingSyncNotifier.new,
          shown: shown,
          downloader: ({required url, required format}) => arrives.future,
        );
        for (var i = 0; i < 12; i++) {
          await tester.pump(const Duration(milliseconds: 20));
        }
        (ProviderScope.containerOf(
                  tester.element(find.byType(RecordingDetailScreen)),
                ).read(syncNotifierProvider.notifier)
                as _ReconnectingSyncNotifier)
            .reconnect();

        await openMenu(tester);
        await tapAndSettle(tester, l10n.recording_menuDownloadAudio);
        expect(find.text(l10n.recording_downloadingAudio), findsOneWidget);
        if (leave) {
          shown.value = false;
          await tester.pump();
          await tester.pump(const Duration(seconds: 1));
        }
        arrives.complete(audio.path);
        for (var i = 0; i < 5; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await tester.pump();
        }

        expect(
          (await repo.getRecordingById(recordingId))!.localFilePath,
          audio.path,
        );
        expect(shares, leave ? 0 : 1);
        await unmount(tester);
      },
    );
  }

  for (final (name, refusal, storage) in [
    ('«Baixar o áudio» saves the audio under the server\'s name', null, 200),
    (
      'a download the server refuses saves nothing',
      const ForbiddenException(),
      200,
    ),
    ('a download storage refuses saves nothing', null, 403),
  ]) {
    testWidgets('on the web $name', (tester) async {
      final saved = <String>[];
      final works = refusal == null && storage == 200;
      await seedRecording();
      await pumpScreen(
        tester,
        api: _DownloadApi(refusal: refusal),
        overrides: [
          isWebPlatformProvider.overrideWithValue(true),
          browserSaveProvider.overrideWithValue(
            (bytes, name) => saved.add('$name ${String.fromCharCodes(bytes)}'),
          ),
          httpClientProvider.overrideWithValue(
            MockClient((asked) async => http.Response('${asked.url}', storage)),
          ),
        ],
      );
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 20));
      }

      await openMenu(tester);
      await tapAndSettle(tester, l10n.recording_menuDownloadAudio);

      expect(saved, works ? ['Chegada.m4a https://storage/srv-1'] : isEmpty);
      expect(
        find.text(l10n.recording_downloadingAudio),
        works ? findsOneWidget : findsNothing,
      );
      expect(
        find.text(l10n.recording_downloadAudioFailed),
        works ? findsNothing : findsOneWidget,
      );
      await unmount(tester);
    });
  }

  group('«Outra classificação»', () {
    Future<_SavingApi> openPage(
      WidgetTester tester, {
      bool web = true,
      String as = 'owner',
      String genreId = 'narrative',
    }) async {
      await seedRecording(secondaryGenreId: 'discourse');
      await repo.updateRecording(
        recordingId,
        LocalRecordingsCompanion(
          genreId: Value(genreId),
          registerId: const Value('casual'),
          secondaryRegisterId: const Value('formal'),
          reviewFlagsJson: Value(
            encodeReviewFlags([
              if (genreId == kUnclassifiedGenreId)
                const ReviewFlag(
                  code: 'missing_classification',
                  origin: 'server',
                ),
            ]),
          ),
        ),
      );
      final api = _SavingApi();
      await pumpScreen(
        tester,
        as: as,
        api: api,
        sync: _OnlineSyncNotifier.new,
        size: const Size(800, 900),
        overrides: [isWebPlatformProvider.overrideWithValue(web)],
      );
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 20));
      }
      await openMenu(tester);
      return api;
    }

    Future<void> choose(WidgetTester tester, String word) async {
      await tapAndSettle(tester, l10n.recording_secondClassification);
      await tapAndSettle(tester, word);
    }

    for (final (name, web, who, genreId, offered) in [
      (
        'is on the web menu of a classified recording',
        true,
        'owner',
        'narrative',
        1,
      ),
      ('is not on the phone', false, 'owner', 'narrative', 0),
      ('is not offered to who may not edit', true, 'other', 'narrative', 0),
      (
        'is not offered with no first genre',
        true,
        'owner',
        kUnclassifiedGenreId,
        0,
      ),
    ]) {
      testWidgets(name, (tester) async {
        await openPage(tester, web: web, as: who, genreId: genreId);

        expect(
          find.text(l10n.recording_secondClassification),
          findsNWidgets(offered),
        );
        await unmount(tester);
      });
    }

    testWidgets('«Salvar» sends the three to the server', (tester) async {
      final api = await openPage(tester);

      await choose(tester, l10n.common_save);

      expect(api.sent.single.toJson(), {
        'secondary_genre_id': 'discourse',
        'secondary_subcategory_id': null,
        'secondary_register_id': 'formal',
      });
      await unmount(tester);
    });

    testWidgets('«Tirar a outra» clears it and the line leaves', (
      tester,
    ) async {
      final api = await openPage(tester);

      await choose(tester, l10n.recording_needRemoveSecondary);

      expect(api.sent.single.clearSecondary, isTrue);
      expect(find.textContaining('Discourse'), findsNothing);
      await unmount(tester);
    });
  });
}
