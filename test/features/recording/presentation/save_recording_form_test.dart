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
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/auth/auth_state.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/database/database_provider.dart';
import 'package:oral_collector/core/observability/error_reporter.dart';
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
import 'package:oral_collector/features/recording/data/services/recovery_coordinator.dart';
import 'package:oral_collector/features/recording/domain/entities/classification.dart';
import 'package:oral_collector/features/recording/domain/entities/local_recording_entity.dart';
import 'package:oral_collector/features/recording/domain/entities/pending_metadata_field.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/interrupted_sessions_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_detail_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_player_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_state.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recordings_list_notifier.dart';
import 'package:oral_collector/features/recording/presentation/save_recording/save_recording_form.dart';
import 'package:oral_collector/features/recording/presentation/save_recording/save_recording_notifier.dart';
import 'package:oral_collector/features/storyteller/data/repositories/local_storyteller_repository.dart';
import 'package:oral_collector/features/storyteller/domain/entities/storyteller.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/recent_storytellers.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/app_sheet.dart';
import 'package:oral_collector/shared/widgets/quick_notice.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/pump_until.dart';
import '../../../support/reported_sessions.dart';
import '../../../support/system_back.dart';

const _projectId = 'proj-1';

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
  SyncState build() => const SyncState();

  @override
  Future<void> processQueue() async {}
}

class _Genres extends GenreNotifier {
  @override
  GenreState build() => const GenreState(
    genres: [
      Genre(id: 'unclassified', name: 'Unclassified'),
      Genre(
        id: 'g-narrative',
        name: 'Narrative',
        icon: 'book-open',
        subcategories: [
          Subcategory(
            id: 's-origin',
            genreId: 'g-narrative',
            name: 'Origin / Creation Story',
          ),
        ],
      ),
      Genre(
        id: 'g-poetic',
        name: 'Poetic / Song',
        subcategories: [
          Subcategory(id: 's-lament', genreId: 'g-poetic', name: 'Lament'),
        ],
      ),
      Genre(id: 'g-discourse', name: 'Oral Discourse', icon: 'message-circle'),
    ],
  );
}

Completer<void>? _slowClassify;

class _SlowDetail extends RecordingDetailNotifier {
  @override
  Future<RecordingMutationResult> classify(
    LocalRecordingEntity recording,
    ClassifyResult result,
  ) async {
    await _slowClassify?.future;
    return super.classify(recording, result);
  }
}

final _iraci = Storyteller(
  id: 'st-iraci',
  projectId: _projectId,
  name: 'Dona Iraci',
  sex: StorytellerSex.female,
  externalAcceptanceConfirmed: true,
  createdAt: DateTime(2026),
);

const _thirtyTwoLetters = 'A festa do milho na beira do rio';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory docs;
  late AppDatabase db;
  late RecordingSessionRepository sessions;
  late ProviderContainer container;
  late ReportedSessions reported;
  var web = false;

  setUpAll(initializeDateFormatting);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    docs = Directory.systemTemp.createTempSync('eng3127_');
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (_) async => docs.path);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    db = AppDatabase.forTesting(NativeDatabase.memory());
    sessions = RecordingSessionRepository(db);
    reported = ReportedSessions();
    web = false;
    container = ProviderContainer(
      overrides: [
        errorReporterProvider.overrideWithValue(reported),
        isWebPlatformProvider.overrideWith((_) => web),
        appDatabaseProvider.overrideWithValue(db),
        authNotifierProvider.overrideWith(_SignedIn.new),
        projectNotifierProvider.overrideWith(_ActiveProject.new),
        syncNotifierProvider.overrideWith(_IdleSync.new),
        recentStorytellersProvider.overrideWith((_) async => [_iraci]),
        audioPathResolverProvider.overrideWithValue((_) async => null),
        genreNotifierProvider.overrideWith(_Genres.new),
        recordingDetailProvider.overrideWith(_SlowDetail.new),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
    if (docs.existsSync()) docs.deleteSync(recursive: true);
  });

  Future<RecordingResult> stopped({DateTime? startedAt}) async {
    final audio = '${docs.path}/recording_sess-1.m4a';
    File(audio).writeAsStringSync('audio');
    await sessions.insertSession(
      RecordingSessionsCompanion.insert(
        id: 'sess-1',
        userId: const Value('u1'),
        projectId: _projectId,
        genreId: 'unclassified',
        startedAt: startedAt ?? DateTime(2026, 11, 23, 14, 32),
        status: const Value('completed'),
        finalizedAudioPath: Value(audio),
      ),
    );
    return RecordingResult(
      filePath: audio,
      durationSeconds: 192,
      sessionId: 'sess-1',
    );
  }

  final open = <ProviderSubscription<SaveRecordingState>>[];

  SaveRecordingNotifier form(RecordingResult result) {
    final provider = saveRecordingProvider(result);
    open.add(container.listen(provider, (_, _) {}));
    return container.read(provider.notifier);
  }

  SaveRecordingNotifier filled(RecordingResult result) => form(result)
    ..choose('st-iraci')
    ..describe(' $_thirtyTwoLetters\n');

  SaveRecordingState stateOf(RecordingResult result) =>
      container.read(saveRecordingProvider(result));

  bool canSave(RecordingResult result) => stateOf(result).canSave;

  Future<SaveRecordingState> reopened(RecordingResult result) async {
    for (final s in open) {
      s.close();
    }
    await container.pump();
    form(result);
    await pumpEventQueue();
    return stateOf(result);
  }

  List<String> unsaved() => [
    for (final s in container.read(interruptedSessionsProvider)) s.sessionId,
  ];

  Future<List<LocalRecording>> savedRows() => container
      .read(localRecordingRepositoryProvider)
      .getAllRecordings(_projectId);

  Future<void> expectSavedAs(RecordingResult result, String title) async {
    final row = (await savedRows()).single;
    expect(
      [row.storytellerId, row.description, row.title, row.genreId],
      ['st-iraci', _thirtyTwoLetters, title, 'unclassified'],
    );
    expect(
      [row.subcategoryId, row.registerId, row.uploadStatus],
      ['unclassified', null, 'local'],
    );
    expect(row.localFilePath, result.filePath);
    expect(File(row.localFilePath).existsSync(), isTrue);
  }

  test('1 — Dona Iraci and 32 letters save one local recording named by its '
      'date, once however often Salvar is tapped', () async {
    final result = await stopped();
    final notifier = filled(result);

    await Future.wait([
      notifier.save(locale: 'pt'),
      notifier.save(locale: 'pt'),
    ]);
    await notifier.save(locale: 'pt');

    await expectSavedAs(result, '23 nov, 14:32');
    expect((await savedRows()).single.automaticTitle, '23 nov, 14:32');
    expect((await sessions.getById('sess-1'))!.status, 'completed');
  });

  test('1c — a failed save writes nothing, then saves', () async {
    final result = await stopped();
    File(result.filePath).renameSync('${result.filePath}.away');
    final notifier = filled(result);

    await expectLater(
      notifier.save(locale: 'pt'),
      throwsA(isA<FileSystemException>()),
    );
    expect(await savedRows(), isEmpty);

    File('${result.filePath}.away').renameSync(result.filePath);
    await notifier.save(locale: 'pt');
    await expectSavedAs(result, '23 nov, 14:32');
  });

  test('2 — Salvar waits for a storyteller and 20 letters', () async {
    final result = await stopped();
    final notifier = form(result)..describe('a' * 20);
    expect(canSave(result), isFalse);

    notifier
      ..choose('st-iraci')
      ..describe('a' * 19);
    expect(canSave(result), isFalse);
    await notifier.save(locale: 'pt');
    expect(await savedRows(), isEmpty);

    notifier.describe('a' * 20);
    expect(canSave(result), isTrue);
  });

  test('3 — reopening a recording shows the storyteller and the text typed, '
      'and none after it is saved', () async {
    final result = await stopped();
    filled(result);

    final back = await reopened(result);
    expect(
      [back.storytellerId, back.description],
      ['st-iraci', ' $_thirtyTwoLetters\n'],
    );

    await form(result).save(locale: 'pt');
    final afterSave = await reopened(result);
    expect([afterSave.storytellerId, afterSave.description], [null, '']);
  });

  test('3b — a draft read late never undoes what is being typed', () async {
    final result = await stopped();
    await const ConfirmationDraftStore().write(
      'u1',
      result.filePath,
      const ConfirmationDraft(
        title: '',
        description: 'old text',
        storytellerId: 'st-old',
      ),
    );

    form(result).describe('new');
    await pumpEventQueue();

    expect(
      [stateOf(result).storytellerId, stateOf(result).description],
      [null, 'new'],
    );
  });

  test('on the phone a title left in the draft by another screen does not '
      'name the recording', () async {
    final result = await stopped();
    await const ConfirmationDraftStore().write(
      'u1',
      result.filePath,
      const ConfirmationDraft(
        title: 'De outra tela',
        description: _thirtyTwoLetters,
        storytellerId: 'st-iraci',
      ),
    );
    final notifier = form(result);
    await pumpEventQueue();

    await notifier.save(locale: 'pt');

    expect((await savedRows()).single.title, '23 nov, 14:32');
  });

  test('5 — a kept recording saved through both steps leaves para salvar, '
      'named by its own date', () async {
    final result = await stopped(startedAt: DateTime(2026, 11, 22, 9, 5));
    await sessions.markCrashed('sess-1');
    await container.read(recoveryCoordinatorProvider).refresh();
    expect(unsaved(), contains('sess-1'));
    final kept = await container
        .read(interruptedSessionsNotifierProvider.notifier)
        .save('sess-1');

    await filled(kept!).save(locale: 'pt');

    await expectSavedAs(result, '22 nov, 09:05');
    expect(unsaved(), isNot(contains('sess-1')));
  });

  test('two classifications at once: the second is refused and only the '
      'first is written', () async {
    final notifier = filled(await stopped());
    await notifier.save(locale: 'pt');

    final first = notifier.classify(genreId: 'g-discourse');
    final second = notifier.classify(
      genreId: 'g-narrative',
      subcategoryId: 's-origin',
    );

    expect(await second, RecordingMutationResult.failed);
    expect(await first, RecordingMutationResult.success);
    final row = (await savedRows()).single;
    expect([row.genreId, row.subcategoryId], ['g-discourse', null]);
  });

  group('leaving the form', () {
    var left = 0;
    var saved = 0;
    var discarded = 0;
    var givenBack = 0;
    late GoRouter router;

    Future<void> settle(WidgetTester tester) async {
      await tester.pump();
      await tester.runAsync(() => Future<void>.delayed(Durations.short4));
      await tester.pump(Durations.long2);
    }

    Future<RecordingResult> openForm(
      WidgetTester tester, [
      RecordingResult? again,
    ]) async {
      left = saved = discarded = givenBack = 0;
      final result = again ?? (await tester.runAsync(stopped))!;
      Widget form(RecordingResult target) => Scaffold(
        body: SaveRecordingForm(
          target: target,
          onSaved: () {
            saved++;
            router.go('/recordings');
          },
          onLater: () {
            left++;
            router.go('/home');
          },
          onDiscarded: () => discarded++,
          onGivenBack: () {
            givenBack++;
            router.go('/recovery-confirm');
          },
        ),
      );
      router = GoRouter(
        routes: [
          StatefulShellRoute.indexedStack(
            builder: (_, _, shell) => shell,
            branches: [
              StatefulShellBranch(
                routes: [
                  GoRoute(path: '/', builder: (_, _) => form(result)),
                  GoRoute(
                    path: '/recovery-confirm',
                    builder: (_, _) =>
                        form(container.read(pendingRecoveryProvider)!.result),
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: '/home',
                    builder: (_, _) => const Text('Início'),
                  ),
                  GoRoute(
                    path: '/recordings',
                    builder: (_, _) => const Text('Gravações'),
                  ),
                ],
              ),
            ],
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
          ),
        ),
      );
      await settle(tester);
      return result;
    }

    Future<void> tap(
      WidgetTester tester,
      String text, {
      bool Function()? until,
    }) async {
      await tester.runAsync(() async {
        await tester.tap(find.text(text));
        await Future<void>.delayed(Durations.short4);
      });
      if (until != null) await pumpUntil(tester, until);
      await settle(tester);
    }

    Future<void> back(WidgetTester tester, {bool Function()? until}) async {
      await tester.runAsync(() => tester.binding.handlePopRoute());
      if (until != null) await pumpUntil(tester, until);
      await settle(tester);
    }

    Future<void> expectKept(WidgetTester tester, RecordingResult result) async {
      expect(await tester.runAsync(savedRows), isEmpty);
      expect(unsaved(), contains('sess-1'));
      expect(File(result.filePath).existsSync(), isTrue);
      expect(left, 1);
    }

    testWidgets('3 — Depois on step 1 keeps the recording in para salvar', (
      tester,
    ) async {
      final result = await openForm(tester);

      await tap(tester, 'Depois', until: () => left == 1);

      await expectKept(tester, result);
    });

    testWidgets('3 — Depois on step 2 keeps it, and reopening shows the '
        'choice and the text', (tester) async {
      final result = await openForm(tester);
      await tap(tester, 'Dona Iraci');
      await tester.enterText(find.byType(EditableText), _thirtyTwoLetters);
      await tap(tester, 'Depois', until: () => left == 1);
      await expectKept(tester, result);

      await tester.pumpWidget(const SizedBox());
      await openForm(tester, result);

      final reopened = stateOf(result);
      expect(
        [reopened.storytellerId, reopened.description],
        ['st-iraci', _thirtyTwoLetters],
      );
    });

    testWidgets('6 — going back on step 1 does what Depois does', (
      tester,
    ) async {
      final result = await openForm(tester);

      await back(tester, until: () => left == 1);

      await expectKept(tester, result);
    });

    testWidgets('Depois on step 2 takes step 2 away: coming back to Record '
        'shows step 1, and going back there keeps it for later again', (
      tester,
    ) async {
      final platform = recordPlatformCalls(tester);
      await openForm(tester);
      await tap(tester, 'Dona Iraci');
      await tap(tester, 'Depois', until: () => left == 1);
      expect(find.text('Início'), findsOneWidget);

      router.go('/');
      await settle(tester);
      expect(find.text('Do que fala?', skipOffstage: false), findsNothing);
      expect(find.text('Quem contou?'), findsOneWidget);

      await back(tester, until: () => left == 2);
      expect([left, platform], [2, isNot(contains('SystemNavigator.pop'))]);
    });

    testWidgets('going back with a sheet over step 1 closes the sheet only', (
      tester,
    ) async {
      await openForm(tester);
      unawaited(
        showAppSheet<void>(
          context: tester.element(find.text('Quem contou?')),
          builder: (_) => const SizedBox(height: 200, child: Text('na folha')),
        ),
      );
      await settle(tester);

      await back(tester);

      expect(find.text('na folha'), findsNothing);
      expect(find.text('Quem contou?'), findsOneWidget);
      expect(left, 0);
    });

    testWidgets('6 — going back on step 2 returns to step 1 with the choice '
        'kept', (tester) async {
      final result = await openForm(tester);
      await tap(tester, 'Dona Iraci');

      await back(tester);

      expect(find.text('Quem contou?'), findsOneWidget);
      expect(stateOf(result).storytellerId, 'st-iraci');
      expect([left, unsaved()], [0, isEmpty]);
    });

    testWidgets('4 — Descartar gravação puts the audio in the trash, and '
        'Desfazer gives the same recording back to step 1', (tester) async {
      final result = await openForm(tester);

      await tap(tester, 'Descartar gravação', until: () => discarded == 1);

      expect(File(result.filePath).existsSync(), isFalse);
      final trash = Directory('${docs.path}/.trash').listSync();
      expect(trash.where((f) => f.path.endsWith('recording_sess-1.m4a')), [
        isA<File>(),
      ]);
      expect([discarded, unsaved()], [1, isEmpty]);

      await tap(tester, 'Desfazer', until: () => givenBack == 1);

      expect(File(result.filePath).existsSync(), isTrue);
      expect(
        container.read(pendingRecoveryProvider)?.result.filePath,
        result.filePath,
      );
      expect(givenBack, 1);
      expect(find.text('Quem contou?'), findsOneWidget);
      expect(
        container.read(pendingRecordingDecisionProvider)?.filePath,
        result.filePath,
        reason: 'step 1 is up again, so the phone bar stays hidden',
      );
    });

    testWidgets('a Desfazer that gives nothing back says so, reports the '
        'session and Tentar de novo gives it back', (tester) async {
      final result = await openForm(tester);
      await tap(tester, 'Descartar gravação', until: () => discarded == 1);
      final trashed = Directory('${docs.path}/.trash')
          .listSync()
          .singleWhere((f) => f.path.endsWith('recording_sess-1.m4a'))
          .path;
      File(trashed).renameSync('$trashed.away');

      await tap(
        tester,
        'Desfazer',
        until: () => find.text('Não deu para desfazer.').evaluate().isNotEmpty,
      );

      expect(
        [givenBack, reported.ids],
        [
          0,
          ['sess-1'],
        ],
      );

      File('$trashed.away').renameSync(trashed);
      await tap(tester, 'Tentar de novo', until: () => givenBack == 1);

      expect(File(result.filePath).existsSync(), isTrue);
      expect(find.text('Quem contou?'), findsOneWidget);
    });

    testWidgets('a Desfazer that throws says so, reports the session and '
        'Tentar de novo gives it back', (tester) async {
      final result = await openForm(tester);
      await tap(tester, 'Descartar gravação', until: () => discarded == 1);
      final trash = '${docs.path}/.trash';
      Directory(trash).renameSync('$trash.away');
      File(trash).writeAsStringSync('');

      await tap(
        tester,
        'Desfazer',
        until: () => find.text('Não deu para desfazer.').evaluate().isNotEmpty,
      );

      expect(
        [givenBack, reported.ids],
        [
          0,
          ['sess-1'],
        ],
      );

      File(trash).deleteSync();
      Directory('$trash.away').renameSync(trash);
      await tap(tester, 'Tentar de novo', until: () => givenBack == 1);

      expect(File(result.filePath).existsSync(), isTrue);
      expect(find.text('Quem contou?'), findsOneWidget);
    });

    testWidgets('a Desfazer that throws on a session listed in para salvar '
        'says it is there, with no Tentar de novo', (tester) async {
      await openForm(tester);
      await tap(tester, 'Descartar gravação', until: () => discarded == 1);
      await tester.runAsync(() => sessions.markCrashed('sess-1'));
      final trash = '${docs.path}/.trash';
      Directory(trash).renameSync('$trash.away');
      File(trash).writeAsStringSync('');
      const back = 'A gravação voltou. Está em «para salvar».';

      await tap(
        tester,
        'Desfazer',
        until: () => find.text(back).evaluate().isNotEmpty,
      );

      expect(find.text('Tentar de novo'), findsNothing);
      expect(reported.errors, [isA<FileSystemException>()]);
    });

    testWidgets('4a — a notice from elsewhere after Descartar gravação '
        'waits, and Desfazer still gives the recording back', (tester) async {
      final result = await openForm(tester);
      await tap(tester, 'Descartar gravação', until: () => discarded == 1);

      showQuickNotice(tester.element(find.byType(Scaffold).first), 'Enviado');
      await tester.pump(const Duration(seconds: 5));
      expect(find.text('Enviado'), findsNothing);
      await tap(tester, 'Desfazer', until: () => givenBack == 1);

      expect(File(result.filePath).existsSync(), isTrue);
      expect(givenBack, 1);
      expect(find.text('Quem contou?'), findsOneWidget);
    });

    testWidgets('4b — a kept recording discarded leaves para salvar', (
      tester,
    ) async {
      final result = (await tester.runAsync(() async {
        final stoppedOne = await stopped();
        await sessions.markCrashed('sess-1');
        await container.read(recoveryCoordinatorProvider).refresh();
        return stoppedOne;
      }))!;
      expect(unsaved(), contains('sess-1'));
      await openForm(tester, result);

      await tap(tester, 'Descartar gravação', until: () => discarded == 1);

      expect(unsaved(), isEmpty);
    });

    testWidgets('4c — Descartar tapped twice is announced once, and '
        'Desfazer gives the recording back', (tester) async {
      final result = await openForm(tester);

      await tester.runAsync(() async {
        await tester.tap(find.text('Descartar gravação'));
        await tester.tap(find.text('Descartar gravação'));
      });
      await pumpUntil(tester, () => discarded > 0);
      await settle(tester);
      await tap(tester, 'Desfazer', until: () => givenBack == 1);

      expect(File(result.filePath).existsSync(), isTrue);
      expect([discarded, givenBack], [1, 1]);
    });

    Future<void> saveThroughStepTwo(WidgetTester tester) async {
      await tap(tester, 'Dona Iraci');
      await tester.enterText(find.byType(EditableText), _thirtyTwoLetters);
      await settle(tester);
      await tap(tester, 'Salvar');
    }

    Future<LocalRecording> savedRow(WidgetTester tester) async =>
        (await tester.runAsync(savedRows))!.single;

    testWidgets('Salvar opens step 3 on the saved recording: Que gênero é?, '
        'the project genres but not the unclassified one', (tester) async {
      await tester.runAsync(
        () => LocalStorytellerRepository(db).upsertAll([_iraci], _projectId),
      );
      await openForm(tester);

      await saveThroughStepTwo(tester);

      expect(find.text('Que gênero é?'), findsOneWidget);
      expect(find.text('Salva'), findsOneWidget);
      expect(find.text('3:12 · Dona Iraci'), findsOneWidget);
      expect(find.text('Narrativa'), findsOneWidget);
      expect(find.text('Discurso'), findsOneWidget);
      expect(find.text('Não classificado'), findsNothing);
      expect((await savedRow(tester)).genreId, 'unclassified');
    });

    testWidgets('1 — Narrativa, then História de origem: the saved recording '
        'reads both and keeps Dona Iraci and its text, for the create to '
        'carry', (tester) async {
      await tester.runAsync(
        () => LocalStorytellerRepository(db).upsertAll([_iraci], _projectId),
      );
      await openForm(tester);
      await saveThroughStepTwo(tester);

      await tap(tester, 'Narrativa');

      expect(find.text('Subcategoria de Narrativa'), findsOneWidget);
      expect(find.text('3:12 · Dona Iraci · Narrativa'), findsOneWidget);
      expect(
        find.text('Histórias sobre como as coisas surgiram'),
        findsOneWidget,
      );

      await tap(tester, 'História de Origem / Criação');

      expect(find.text('Como foi a fala?'), findsOneWidget);
      expect(
        find.text('3:12 · Dona Iraci · História de Origem / Criação'),
        findsOneWidget,
      );
      expect(saved, 0);

      await tap(tester, 'Informal');

      final row = await savedRow(tester);
      expect(
        [row.genreId, row.subcategoryId, row.storytellerId, row.description],
        ['g-narrative', 's-origin', 'st-iraci', _thirtyTwoLetters],
      );
      expect(
        [row.serverId, row.uploadStatus, row.metadataSyncStatus],
        [null, 'local', MetadataSyncStatus.synced],
        reason: 'the create still to come carries the classification',
      );
      expect(row.registerId, 'casual');
      expect(
        recordingIsClassified(genreId: row.genreId, registerId: row.registerId),
        isTrue,
      );
      expect([saved, left], [1, 0]);
      expect(find.text('Gravações'), findsOneWidget);
    });

    testWidgets('step 4 asks for the subcategory of the genre', (tester) async {
      await tester.runAsync(
        () => LocalStorytellerRepository(db).upsertAll([_iraci], _projectId),
      );
      await openForm(tester);
      await saveThroughStepTwo(tester);

      await tap(tester, 'Poético');

      expect(find.text('Subcategoria de Poético'), findsOneWidget);
      expect(find.text('3:12 · Dona Iraci · Poético'), findsOneWidget);
    });

    testWidgets('going back on step 4 returns to step 3 with the genre kept, '
        'and the recording still unclassified', (tester) async {
      final result = await openForm(tester);
      await saveThroughStepTwo(tester);
      await tap(tester, 'Narrativa');

      await back(tester);

      expect(find.text('Que gênero é?'), findsOneWidget);
      expect(stateOf(result).genreId, 'g-narrative');
      expect((await savedRow(tester)).genreId, 'unclassified');
      expect(saved, 0);
    });

    testWidgets('2 — Depois on step 3 leaves the recording saved and '
        'unclassified, and the form on Gravações', (tester) async {
      await openForm(tester);
      await saveThroughStepTwo(tester);

      await tap(tester, 'Depois');

      final row = await savedRow(tester);
      expect(
        [row.genreId, row.subcategoryId, row.storytellerId, row.description],
        ['unclassified', 'unclassified', 'st-iraci', _thirtyTwoLetters],
      );
      expect([saved, left, unsaved()], [1, 0, isEmpty]);
      expect(find.text('Gravações'), findsOneWidget);
    });

    testWidgets('4 — going back on step 3 does what Depois does: one '
        'recording, and step 2 does not reopen', (tester) async {
      await openForm(tester);
      await saveThroughStepTwo(tester);

      await back(tester);

      expect((await savedRow(tester)).genreId, 'unclassified');
      expect([saved, left, unsaved()], [1, 0, isEmpty]);
      expect(find.text('Do que fala?'), findsNothing);
      expect(find.text('Gravações'), findsOneWidget);
    });

    testWidgets('Depois on step 5 keeps genre and subcategory and leaves '
        'the register empty', (tester) async {
      await openForm(tester);
      await saveThroughStepTwo(tester);
      await tap(tester, 'Narrativa');
      await tap(tester, 'História de Origem / Criação');

      await tap(tester, 'Depois');

      final row = await savedRow(tester);
      expect(
        [row.genreId, row.subcategoryId, row.registerId],
        ['g-narrative', 's-origin', null],
      );
      expect([saved, find.text('Gravações').evaluate().length], [1, 1]);
    });

    testWidgets('offline, a list already open shows the recording that '
        'Depois on step 3 leaves', (tester) async {
      await openForm(tester);
      await tester.runAsync(
        container.read(recordingsListNotifierProvider.notifier).fetchRecordings,
      );
      List<String?> listed() => [
        for (final r
            in container.read(recordingsListNotifierProvider).recordings)
          r.description,
      ];
      expect(listed(), isEmpty);
      await saveThroughStepTwo(tester);

      await tap(tester, 'Depois');
      await pumpUntil(tester, () => listed().isNotEmpty);

      expect(listed(), [_thirtyTwoLetters]);
    });

    testWidgets('a list already open shows the register as soon as it is '
        'tapped', (tester) async {
      await openForm(tester);
      await saveThroughStepTwo(tester);
      await tap(tester, 'Narrativa');
      await tap(tester, 'História de Origem / Criação');
      await tester.runAsync(
        container.read(recordingsListNotifierProvider.notifier).fetchRecordings,
      );
      String? listed() => container
          .read(recordingsListNotifierProvider)
          .recordings
          .single
          .registerId;
      expect(listed(), isNull);

      await tap(tester, 'Informal');
      await pumpUntil(tester, () => listed() != null);

      expect(listed(), 'casual');
    });

    testWidgets('going back on step 5 returns to step 4', (tester) async {
      await openForm(tester);
      await saveThroughStepTwo(tester);
      await tap(tester, 'Narrativa');
      await tap(tester, 'História de Origem / Criação');

      await back(tester);

      expect(find.text('Subcategoria de Narrativa'), findsOneWidget);
      expect(saved, 0);
    });

    testWidgets('while a genre is being written, another choice, Depois and '
        'back wait for it, so the phone and the server agree', (tester) async {
      _slowClassify = Completer<void>();
      addTearDown(() => _slowClassify = null);
      await openForm(tester);
      await saveThroughStepTwo(tester);
      await tap(tester, 'Discurso');

      await tap(tester, 'Narrativa');
      expect(find.text('Subcategoria de Narrativa'), findsNothing);
      await tap(tester, 'Depois');
      await back(tester);

      expect(find.text('Que gênero é?'), findsOneWidget);
      expect(saved, 0);

      _slowClassify!.complete();
      await pumpUntil(
        tester,
        () => find.text('Como foi a fala?').evaluate().isNotEmpty,
      );
      await settle(tester);

      expect((await savedRow(tester)).genreId, 'g-discourse');
      expect([saved, find.text('Como foi a fala?').evaluate().length], [0, 1]);
    });

    testWidgets('3 — a genre with no subcategory is saved in one tap and '
        'passes to step 5, where the register keeps it', (tester) async {
      await tester.runAsync(
        () => LocalStorytellerRepository(db).upsertAll([_iraci], _projectId),
      );
      await openForm(tester);
      await saveThroughStepTwo(tester);

      await tap(tester, 'Discurso');

      expect(find.text('3:12 · Dona Iraci · Discurso'), findsOneWidget);
      await tap(tester, 'Informal');

      final row = await savedRow(tester);
      expect(row.registerId, 'casual');
      expect(
        [row.genreId, row.subcategoryId, row.storytellerId, row.description],
        ['g-discourse', null, 'st-iraci', _thirtyTwoLetters],
      );
      expect([saved, left], [1, 0]);
      expect(find.text('Gravações'), findsOneWidget);
    });

    testWidgets('1 — step 1 offers the storyteller last given on this phone '
        'as soon as it opens', (tester) async {
      container.dispose();
      container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          projectNotifierProvider.overrideWith(_ActiveProject.new),
          syncNotifierProvider.overrideWith(_IdleSync.new),
          audioPathResolverProvider.overrideWithValue((_) async => null),
        ],
      );
      await tester.runAsync(() async {
        await LocalStorytellerRepository(db).upsertAll([_iraci], _projectId);
        await LocalRecordingRepository(db).insertRecording(
          LocalRecordingsCompanion(
            id: const Value('earlier'),
            projectId: const Value(_projectId),
            genreId: const Value('unclassified'),
            localFilePath: const Value('/earlier.m4a'),
            storytellerId: const Value('st-iraci'),
            recordedAt: Value(DateTime(2026, 11, 1)),
          ),
        );
      });

      await openForm(tester);

      expect(find.text('Dona Iraci'), findsOneWidget);
    });
  });
}
