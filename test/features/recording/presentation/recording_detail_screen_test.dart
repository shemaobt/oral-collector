import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/database/database_provider.dart';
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
import 'package:oral_collector/features/recording/presentation/notifiers/recording_player_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/storyteller_names_provider.dart';
import 'package:oral_collector/features/recording/presentation/recording_detail_screen.dart';
import 'package:oral_collector/features/recording/presentation/widgets/recording_edit_buttons.dart';
import 'package:oral_collector/features/recording/presentation/widgets/recording_file_details.dart';
import 'package:oral_collector/features/recording/presentation/widgets/recording_needs_block.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/pump_until.dart';
import '../../../support/signed_in.dart';
import '../../../support/text_scale.dart';

class _FakeApiRepo implements RecordingApiRepository {
  @override
  Future<ServerRecording> getRecording(String id) =>
      throw StateError('getRecording not expected offline');
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not expected');
}

class _SavingApi extends _FakeApiRepo {
  _SavingApi({this.unreachableAfter});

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
    return (success: true, reviewFlags: null);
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
    ],
  );
}

class _OfflineSyncNotifier extends SyncNotifier {
  @override
  SyncState build() => const SyncState();
  @override
  Future<void> processQueue() async {}
  @override
  Future<void> syncOne(String recordingId) async {}
}

class _ReconnectingSyncNotifier extends _OfflineSyncNotifier {
  void reconnect() => state = state.copyWith(isOnline: true);
}

class _RefusingSyncNotifier extends _OfflineSyncNotifier {
  @override
  Future<void> resetAndRetry(String recordingId) async {}
}

class _MockAudioPlayer extends Mock implements AudioPlayer {}

_MockAudioPlayer _player() {
  final player = _MockAudioPlayer();
  when(() => player.dispose()).thenAnswer((_) async {});
  when(() => player.setUrl(any())).thenAnswer((_) async => null);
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
  }) async {
    const screen = RecordingDetailScreen(recordingId: recordingId);
    await pumpAtTextScale(
      tester,
      size: size,
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        localRecordingRepositoryProvider.overrideWithValue(repo),
        // The real Drift watch stream leaves a pending Timer that flutter_test
        // flags on teardown; the screen reads the row directly during load, so
        // an empty stream is enough here.
        localRecordingStreamProvider(
          recordingId,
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
    Size size = kPhoneSize,
  }) async {
    await seedRecording(
      uploadStatus: uploadStatus,
      secondaryGenreId: secondaryGenreId,
    );
    await pumpScreen(tester, as: as, size: size);
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
  }

  testWidgets('an absent recording renders the not-found state', (
    tester,
  ) async {
    // Empty db + offline -> load resolves to null without hitting the API, and
    // the null branch renders before any player widget is built.
    await pumpScreen(tester);
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }

    expect(find.text(l10n.recording_notFound), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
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
    await pumpLoaded(tester, uploadStatus: 'failed_description');

    await tester.tap(find.text(l10n.recording_needWriteDescription));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text(l10n.recording_descriptionTooShortToSend), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('«Tentar de novo» puts a stopped send back in the queue', (
    tester,
  ) async {
    await pumpLoaded(tester, uploadStatus: 'failed_exhausted');

    await tapAndSettle(tester, l10n.common_retry);

    expect((await repo.getRecordingById(recordingId))!.uploadStatus, 'local');
    expect(find.text(l10n.recording_deleteTitle), findsNothing);
    await unmount(tester);
  });

  testWidgets('«Excluir» on audio gone from the device asks to delete', (
    tester,
  ) async {
    await pumpLoaded(tester, uploadStatus: 'failed_missing_file');

    await tapAndSettle(tester, l10n.common_delete);

    expect(find.text(l10n.recording_deleteTitle), findsOneWidget);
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
      bool online = true,
      Future<void>? unreachableAfter,
    }) async {
      api = _SavingApi(unreachableAfter: unreachableAfter);
      await seedRecording();
      await repo.updateRecording(
        recordingId,
        LocalRecordingsCompanion(
          storytellerId: const Value('st-1'),
          genreId: const Value(kUnclassifiedGenreId),
          reviewFlagsJson: Value(
            encodeReviewFlags(const [
              ReviewFlag(code: 'missing_classification', origin: 'server'),
            ]),
          ),
        ),
      );
      await pumpScreen(
        tester,
        sync: _ReconnectingSyncNotifier.new,
        api: api,
        storytellerNames: {'st-1': 'Dona Iraci'},
      );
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
        l10n.saveForm_whatGenre,
      );
    }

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
        l10n.genre_narrative,
        l10n.saveForm_whatKind('narrative'),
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
        l10n.genre_narrative,
        l10n.saveForm_whatKind('narrative'),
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

      await tester.tap(find.text(l10n.genre_narrative));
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

    testWidgets('closing after the first answer keeps it and leaves the rest '
        'missing', (tester) async {
      await openFicha(tester);

      await answer(
        tester,
        l10n.genre_narrative,
        l10n.saveForm_whatKind('narrative'),
      );
      await tester.tap(find.bySemanticsLabel(l10n.common_close).last);
      await pumpUntil(
        tester,
        () => find.text(l10n.saveForm_whatKind('narrative')).evaluate().isEmpty,
      );

      final saved = await stored();
      expect(
        (saved.genreId, saved.subcategoryId, saved.registerId),
        ('narrative', null, null),
      );
      expect(api.sent, hasLength(1));
      expect(find.text(l10n.saveForm_whatKind('narrative')), findsNothing);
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

    void expectChosen(WidgetTester tester, String label) => expect(
      tester.getSemantics(find.bySemanticsLabel(RegExp('^$label')).last),
      isSemantics(isSelected: true),
    );

    Finder dots(int step, int total) =>
        find.bySemanticsLabel(l10n.saveForm_stepOf(step, total));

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

    testWidgets('a classified recording walks genre, kind and way with its '
        'answers chosen, and keeps its second classification', (tester) async {
      await openClassificar(tester, classification: classified);
      expect(dots(1, 3), findsOneWidget);
      expectChosen(tester, l10n.genre_narrative);

      await answer(
        tester,
        l10n.genre_narrative,
        l10n.saveForm_whatKind('narrative'),
      );
      expectChosen(tester, l10n.sub_originStory);
      await tester.tap(find.bySemanticsLabel('Back').last);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(l10n.saveForm_whatGenre), findsOneWidget);

      await answer(tester, 'Discourse', l10n.saveForm_whatKind('discourse'));
      await answer(tester, 'Assembly', l10n.saveForm_howWasSpeech);
      expect(dots(3, 3), findsOneWidget);
      expectChosen(tester, l10n.register_casual);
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
      expect(api.sent.last.secondaryGenreId, 'discourse');
      expect(api.sent.last.secondarySubcategoryId, 'public-speech');
      await unmount(tester);
    });

    testWidgets('a new genre clears the old kind, on the device and the '
        'server', (tester) async {
      await openClassificar(tester, classification: classified);

      await answer(tester, 'Discourse', l10n.saveForm_whatKind('discourse'));
      await tester.tap(find.bySemanticsLabel(l10n.common_close).last);
      await pumpUntil(
        tester,
        () => find.text(l10n.saveForm_whatKind('discourse')).evaluate().isEmpty,
      );

      final saved = (await repo.getRecordingById(recordingId))!;
      expect(
        (saved.genreId, saved.subcategoryId, saved.registerId),
        ('discourse', null, 'casual'),
      );
      expect(saved.secondarySubcategoryId, 'public-speech');
      expect(api.sent.single.subcategoryId, kUnclassifiedSubcategoryId);
      await unmount(tester);
    });

    testWidgets('a classified recording the server has not got yet saves '
        'each answer on the device only', (tester) async {
      await openClassificar(tester, classification: classified, serverId: null);

      await answer(tester, 'Discourse', l10n.saveForm_whatKind('discourse'));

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
        classification: const LocalRecordingsCompanion(
          genreId: Value(kUnclassifiedGenreId),
        ),
      );
      expect(dots(1, 3), findsOneWidget);
      expect(
        tester.getSemantics(
          find.bySemanticsLabel(RegExp('^${l10n.genre_narrative}')).last,
        ),
        isSemantics(isSelected: false),
      );

      await answer(
        tester,
        l10n.genre_narrative,
        l10n.saveForm_whatKind('narrative'),
      );
      await answer(tester, l10n.sub_originStory, l10n.saveForm_howWasSpeech);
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
    expect(find.text(l10n.recording_downloadAudioMessage), findsNothing);
    await unmount(tester);
  });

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
}
