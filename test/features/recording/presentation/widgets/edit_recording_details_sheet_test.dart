import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/database/database_provider.dart';
import 'package:oral_collector/core/errors/app_exception.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/auth/data/providers/role_provider.dart';
import 'package:oral_collector/features/project/presentation/notifiers/member_notifier.dart';
import 'package:oral_collector/features/project/presentation/notifiers/member_state.dart';
import 'package:oral_collector/features/recording/data/local_recording_entity_to_companion.dart';
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/data/repositories/local_recording_repository.dart';
import 'package:oral_collector/features/recording/domain/entities/local_recording_entity.dart';
import 'package:oral_collector/features/recording/domain/entities/pending_metadata_field.dart';
import 'package:oral_collector/features/recording/domain/entities/update_recording_request.dart';
import 'package:oral_collector/features/recording/domain/repositories/recording_api_repository.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_detail_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recordings_list_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recordings_list_state.dart';
import 'package:oral_collector/features/recording/presentation/widgets/edit_recording_details_sheet.dart';
import 'package:oral_collector/features/storyteller/data/providers.dart'
    show storytellerApiRepositoryProvider;
import 'package:oral_collector/features/storyteller/domain/entities/storyteller.dart';
import 'package:oral_collector/features/storyteller/domain/repositories/storyteller_repository.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/project_storytellers_notifier.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/project_storytellers_state.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/recent_storytellers.dart';
import 'package:oral_collector/features/storyteller/presentation/storyteller_form_screen.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/l10n/app_localizations_en.dart';
import 'package:oral_collector/shared/utils/recording_description.dart';
import 'package:oral_collector/shared/widgets/app_button.dart';
import 'package:oral_collector/shared/widgets/app_pick_field.dart';
import 'package:oral_collector/shared/widgets/brush_sign.dart';

import '../../../../support/signed_in.dart';
import '../../../../support/text_scale.dart';

/// Comfortably past [minDescriptionGraphemes]; ENG-354 made the field required.
const _validDescription = 'A folk tale about the river spirits.';
const _id = 'rec-1';
const _window = Size(1280, 900);

class _MockApi extends Mock implements RecordingApiRepository {}

class _Sync extends SyncNotifier {
  _Sync(this._online);
  final bool _online;
  @override
  SyncState build() => SyncState(isOnline: _online);
  @override
  Future<void> processQueue() async {}
}

class _Roles extends RoleNotifier {
  @override
  RoleState build() => const RoleState();
  @override
  Future<void> fetchRoleForProject(String projectId) async {}
}

class _Members extends MemberNotifier {
  @override
  MemberState build() => const MemberState();
  @override
  Future<void> fetchMembers(String projectId) async {}
}

class _List extends RecordingsListNotifier {
  @override
  RecordingsListState build() => const RecordingsListState();
  @override
  void patchRecordingTitle(String recordingId, String title) {}
}

Widget _hostApp({
  required String initialTitle,
  required String initialDescription,
  required void Function(EditRecordingDetailsResult?) onResult,
  required VoidCallback onDone,
  RecordingMutationResult outcome = RecordingMutationResult.success,
  bool forDescription = false,
  Future<RecordingMutationResult>? answer,
}) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('en'),
    home: Scaffold(
      body: Builder(
        builder: (context) => Center(
          child: ElevatedButton(
            onPressed: () async {
              await showEditRecordingDetailsSheet(
                context,
                initialTitle: initialTitle,
                initialDescription: initialDescription,
                projectId: 'p1',
                forDescription: forDescription,
                onSave: (details) async {
                  onResult(details);
                  return answer ?? outcome;
                },
              );
              onDone();
            },
            child: const Text('Go'),
          ),
        ),
      ),
    ),
  );
}

class _NoServer extends Mock implements StorytellerRepository {}

class _Storytellers extends ProjectStorytellersNotifier {
  @override
  ProjectStorytellersState build() => ProjectStorytellersState(
    projectId: 'p1',
    storytellers: [
      Storyteller(
        id: 'st-9',
        projectId: 'p1',
        name: 'Seu Antônio',
        sex: StorytellerSex.male,
        externalAcceptanceConfirmed: false,
        createdAt: DateTime.utc(2026, 1, 1),
      ),
      Storyteller(
        id: 'st-1',
        projectId: 'p1',
        name: 'Dona Iraci',
        sex: StorytellerSex.female,
        externalAcceptanceConfirmed: false,
        createdAt: DateTime.utc(2026, 1, 1),
      ),
    ],
  );
}

class _Saving extends _Storytellers {
  @override
  Future<void> fetch(String projectId) async {}

  @override
  Future<Storyteller?> create({
    required String projectId,
    required String name,
    required StorytellerSex sex,
    int? age,
    String? location,
    String? dialect,
    required bool externalAcceptanceConfirmed,
    required String clientKey,
  }) async => Storyteller(
    id: 'st-new',
    projectId: projectId,
    name: name,
    sex: sex,
    externalAcceptanceConfirmed: externalAcceptanceConfirmed,
    createdAt: DateTime.utc(2026, 1, 1),
  );
}

Future<void> _openNewStoryteller(
  WidgetTester tester,
  void Function(EditRecordingDetailsResult) onSave,
) async {
  tester.view.physicalSize = _window;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final l10n = AppLocalizationsEn();
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, _) => TextButton(
          onPressed: () => showEditRecordingDetailsSheet(
            context,
            initialTitle: 'Old',
            initialDescription: _validDescription,
            projectId: 'p1',
            onSave: (details) async {
              onSave(details);
              return RecordingMutationResult.success;
            },
          ),
          child: const Text('Go'),
        ),
      ),
      GoRoute(
        path: '/project/:projectId/storytellers/new',
        builder: (_, _) => const StorytellerFormScreen(projectId: 'p1'),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        projectStorytellersNotifierProvider.overrideWith(_Saving.new),
        syncNotifierProvider.overrideWith(() => _Sync(true)),
        recentStorytellersProvider.overrideWith((_) async => []),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.lightTheme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
      ),
    ),
  );
  await tester.tap(find.text('Go'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField).first, 'Typed name');
  await tester.tap(find.byType(AppPickField));
  await tester.pumpAndSettle();
  await tester.tap(find.text(l10n.storyteller_newOne));
  await tester.pumpAndSettle();
  expect(find.text(l10n.storyteller_createTitle).hitTestable(), findsOneWidget);
}

void _newStorytellerCases() {
  final l10n = AppLocalizationsEn();

  testWidgets('«New storyteller» saved shows over the window and is chosen', (
    tester,
  ) async {
    EditRecordingDetailsResult? saved;
    await _openNewStoryteller(tester, (details) => saved = details);

    await tester.enterText(
      find.widgetWithText(TextField, l10n.storyteller_nameHint),
      'Dona Nova',
    );
    await tester.tap(find.text(l10n.storyteller_sexFemale));
    await tester.tap(find.text(l10n.storyteller_externalAcceptanceDescription));
    await tester.pump();
    await tester.tap(find.text(l10n.common_save).last);
    await tester.pumpAndSettle();

    expect(find.text(l10n.storyteller_createTitle), findsNothing);
    expect(find.text('Typed name'), findsOneWidget);
    await tester.tap(find.text(l10n.common_save));
    await tester.pumpAndSettle();
    expect(saved?.storyteller?.name, 'Dona Nova');
  });

  testWidgets('«New storyteller» closed without saving changes nothing', (
    tester,
  ) async {
    EditRecordingDetailsResult? saved;
    await _openNewStoryteller(tester, (details) => saved = details);

    await tester.tap(find.text(l10n.common_cancel).last);
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel(l10n.common_close).last);
    await tester.pumpAndSettle();

    expect(find.text('Typed name'), findsOneWidget);
    await tester.tap(find.text(l10n.common_save));
    await tester.pumpAndSettle();
    expect(saved?.title, 'Typed name');
    expect(saved?.storyteller, isNull);
  });
}

void main() {
  group('on the phone', () => _cases(wide: false));
  group('in a window', () => _cases(wide: true));
  group('in a window', _newStorytellerCases);
}

void _cases({required bool wide}) {
  final l10nEn = AppLocalizationsEn();
  final size = wide ? _window : kPhoneSize;

  if (wide) {
    setUp(() {
      final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views;
      view.single.physicalSize = _window;
      view.single.devicePixelRatio = 1;
      addTearDown(view.single.reset);
    });
  }

  testWidgets('prefills inputs with initial values', (tester) async {
    EditRecordingDetailsResult? captured;
    var done = false;

    await tester.pumpWidget(
      _hostApp(
        initialTitle: 'Hello',
        initialDescription: 'World',
        onResult: (r) => captured = r,
        onDone: () => done = true,
      ),
    );

    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();

    expect(find.text('Hello'), findsOneWidget);
    expect(find.text('World'), findsOneWidget);

    expect(done, isFalse);
    expect(captured, isNull);
  });

  testWidgets('Save returns the updated title and description', (tester) async {
    EditRecordingDetailsResult? captured;
    var done = false;

    await tester.pumpWidget(
      _hostApp(
        initialTitle: 'Old',
        initialDescription: 'Old desc',
        onResult: (r) => captured = r,
        onDone: () => done = true,
      ),
    );

    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'New title');
    await tester.enterText(find.byType(TextField).last, _validDescription);

    await tester.tap(find.text(l10nEn.common_save));
    await tester.pumpAndSettle();

    expect(done, isTrue);
    expect(captured, isNotNull);
    expect(captured!.title, 'New title');
    expect(captured!.description, _validDescription);
    expect(captured!.storyteller, isNull);
  });

  testWidgets('leaving without «Salvar» saves nothing', (tester) async {
    EditRecordingDetailsResult? captured;
    var done = false;

    await tester.pumpWidget(
      _hostApp(
        initialTitle: 'X',
        initialDescription: _validDescription,
        onResult: (r) => captured = r,
        onDone: () => done = true,
      ),
    );
    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();

    await tester.tap(
      wide
          ? find.text(l10nEn.common_cancel)
          : find.bySemanticsLabel(l10nEn.common_close),
    );
    await tester.pumpAndSettle();

    expect(done, isTrue);
    expect(captured, isNull);
  });

  testWidgets('the sheet is drawn as the board has it', (tester) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _hostApp(
        initialTitle: 'Old',
        initialDescription: '',
        onResult: (_) {},
        onDone: () {},
        outcome: RecordingMutationResult.titleConflict,
      ),
    );
    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();

    Rect box(int i) =>
        tester.getRect(find.byWidgetPredicate((w) => w is TextField).at(i));
    expect(find.text(l10nEn.recording_descriptionPlaceholder), findsOneWidget);
    expect(
      find.bySemanticsLabel(
        l10nEn.recording_narratorChange(l10nEn.recordings_noStoryteller),
      ),
      findsOneWidget,
    );
    final narrator = tester.getRect(find.byType(AppPickField));
    expect(
      narrator.top -
          tester.getRect(find.text(l10nEn.detail_storyteller)).bottom,
      10,
    );
    expect(box(1).height, wide ? 96 : 112);
    expect(box(0).top - tester.getRect(find.text('Name')).bottom, 10);
    final save = tester.getRect(
      find.widgetWithText(AppButton, l10nEn.common_save),
    );
    if (wide) {
      final cancel = tester.getRect(
        find.widgetWithText(AppButton, l10nEn.common_cancel),
      );
      expect(save.top - box(1).bottom, 20);
      expect(save.left - cancel.right, 10);
      expect((save.height, cancel.height), (48, 48));
      expect(box(1).right - save.right, 0);
      expect(box(1).width, 476);
    } else {
      expect(find.text(l10nEn.common_cancel), findsNothing);
      expect(save.top - box(1).bottom, 28);
      expect(save.width, kPhoneSize.width - 40);
      expect(kPhoneSize.height - save.bottom, 16);
    }

    final resting = box(0).height;
    await tester.enterText(find.byType(TextField).last, _validDescription);
    await tester.tap(find.text(l10nEn.common_save));
    await tester.pumpAndSettle();

    expect(
      tester.getRect(find.text(l10nEn.recording_nameTaken)).top -
          (box(0).top + resting),
      10,
    );
  });

  if (wide) {
    testWidgets(
      'on desktop «Descrição» is still 96 high',
      (tester) async {
        await tester.pumpWidget(
          _hostApp(
            initialTitle: 'Old',
            initialDescription: '',
            onResult: (_) {},
            onDone: () {},
          ),
        );
        await tester.tap(find.byType(ElevatedButton));
        await tester.pumpAndSettle();

        expect(tester.getSize(find.byType(TextField).last).height, 96);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.linux),
    );
  }

  final exits = <String, Future<void> Function(WidgetTester)>{
    'the close disc': (tester) => tester.tap(
      find.bySemanticsLabel(l10nEn.common_close),
      warnIfMissed: false,
    ),
    'a click outside': (tester) => tester.tapAt(const Offset(10, 10)),
    'Esc': (tester) => tester.sendKeyEvent(LogicalKeyboardKey.escape),
    if (wide)
      '«Cancelar»': (tester) =>
          tester.tap(find.text(l10nEn.common_cancel), warnIfMissed: false),
  };

  Future<void> saveAndTry(
    WidgetTester tester,
    String exit,
    Future<RecordingMutationResult> answer,
    VoidCallback onDone,
  ) async {
    await tester.pumpWidget(
      _hostApp(
        initialTitle: 'Old',
        initialDescription: _validDescription,
        onResult: (_) {},
        onDone: onDone,
        answer: answer,
      ),
    );
    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10nEn.common_save));
    await tester.pump();
    await exits[exit]!(tester);
    await tester.pumpAndSettle();
  }

  for (final exit in exits.keys) {
    testWidgets('$exit waits for a save already on its way', (tester) async {
      final saving = Completer<RecordingMutationResult>();
      var done = false;

      await saveAndTry(tester, exit, saving.future, () => done = true);

      expect(done, isFalse);
      saving.complete(RecordingMutationResult.titleConflict);
      await tester.pumpAndSettle();
      expect(find.text(l10nEn.recording_nameTaken), findsOneWidget);
      await exits[exit]!(tester);
      await tester.pumpAndSettle();
      expect(done, isTrue);
    });
  }

  testWidgets('a held window still leaves once the save succeeds', (
    tester,
  ) async {
    final saving = Completer<RecordingMutationResult>();
    var done = false;
    await saveAndTry(
      tester,
      'the close disc',
      saving.future,
      () => done = true,
    );

    saving.complete(RecordingMutationResult.success);
    await tester.pumpAndSettle();

    expect(done, isTrue);
    expect(find.text(l10nEn.recording_detailsSaved), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('a save that breaks lets the person leave', (tester) async {
    final broken = <Object>[];
    final zone = Zone.current.fork(
      specification: ZoneSpecification(
        handleUncaughtError: (_, _, _, error, _) => broken.add(error),
      ),
    );
    final saving = zone.run(Completer<RecordingMutationResult>.new);
    var done = false;
    await zone.run(
      () => saveAndTry(
        tester,
        'the close disc',
        saving.future,
        () => done = true,
      ),
    );

    saving.completeError(StateError('disk'));
    await tester.pumpAndSettle();
    await exits['the close disc']!(tester);
    await tester.pumpAndSettle();

    expect(broken, [isStateError]);
    expect(done, isTrue);
  });

  testWidgets('Save with empty title blocks pop and shows error', (
    tester,
  ) async {
    EditRecordingDetailsResult? captured;
    var done = false;

    await tester.pumpWidget(
      _hostApp(
        initialTitle: 'Old',
        initialDescription: _validDescription,
        onResult: (r) => captured = r,
        onDone: () => done = true,
      ),
    );

    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, '   ');
    await tester.tap(find.text(l10nEn.common_save));
    await tester.pumpAndSettle();

    expect(done, isFalse, reason: 'sheet should still be open');
    expect(captured, isNull);
    expect(find.text(l10nEn.recording_titleRequired), findsOneWidget);
  });

  Future<void> saveAnswering(
    WidgetTester tester,
    RecordingMutationResult outcome, {
    required VoidCallback onDone,
  }) async {
    await tester.pumpWidget(
      _hostApp(
        initialTitle: 'Old',
        initialDescription: _validDescription,
        onResult: (_) {},
        onDone: onDone,
        outcome: outcome,
      ),
    );
    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Typed');
    await tester.enterText(
      find.byType(TextField).last,
      '$_validDescription Typed too.',
    );
    await tester.tap(find.text(l10nEn.common_save));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  for (final (outcome, closes, sentence, sign) in [
    (
      RecordingMutationResult.success,
      true,
      l10nEn.recording_detailsSaved,
      Sign.check,
    ),
    (
      RecordingMutationResult.savedLocallyOnly,
      true,
      l10nEn.recording_savedOnDeviceOnly,
      Sign.device,
    ),
    (
      RecordingMutationResult.forbidden,
      false,
      l10nEn.recording_updateNoPermission,
      Sign.info,
    ),
    (
      RecordingMutationResult.failed,
      false,
      l10nEn.recording_updateFailed,
      Sign.info,
    ),
    (
      RecordingMutationResult.titleConflict,
      false,
      l10nEn.recording_nameTaken,
      null,
    ),
  ]) {
    testWidgets('a save answered ${outcome.name} closes: $closes', (
      tester,
    ) async {
      var done = false;
      await saveAnswering(tester, outcome, onDone: () => done = true);

      expect(done, closes);
      for (final typed in ['Typed', '$_validDescription Typed too.']) {
        expect(find.text(typed), closes ? findsNothing : findsOneWidget);
      }
      expect(find.text(sentence), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is BrushSign &&
              (sign == null
                  ? const {Sign.check, Sign.device, Sign.info}.contains(w.sign)
                  : w.sign == sign),
        ),
        sign == null ? findsNothing : findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
    });
  }

  testWidgets('the taken name leaves when the name is written again', (
    tester,
  ) async {
    await saveAnswering(
      tester,
      RecordingMutationResult.titleConflict,
      onDone: () {},
    );

    await tester.enterText(find.byType(TextField).first, 'Another');
    await tester.pump();

    expect(find.text(l10nEn.recording_nameTaken), findsNothing);
  });

  group('over the detail notifier', () {
    late AppDatabase db;
    late LocalRecordingRepository repo;
    late _MockApi api;

    setUpAll(() => registerFallbackValue(const UpdateRecordingRequest()));
    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      repo = LocalRecordingRepository(db);
      api = _MockApi();
      when(() => api.getRecording(any())).thenThrow(const NetworkException());
    });
    tearDown(() => db.close());

    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 12; i++) {
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> openOverNotifier(
      WidgetTester tester, {
      String? storytellerId,
      Set<PendingMetadataField> owed = const {},
    }) async {
      await repo.insertRecording(
        localRecordingEntityToCompanion(
          LocalRecordingEntity(
            id: _id,
            projectId: 'p1',
            genreId: 'g1',
            storytellerId: storytellerId,
            userId: 'owner',
            serverId: 'srv-1',
            title: 'Old',
            description: _validDescription,
            durationSeconds: 30,
            fileSizeBytes: 1000,
            format: 'm4a',
            localFilePath: '',
            uploadStatus: 'uploaded',
            cleaningStatus: 'none',
            recordedAt: DateTime(2026, 1, 1),
            createdAt: DateTime(2026, 1, 1),
            retryCount: 0,
            uploadedBytes: 0,
          ),
        ),
      );
      await repo.updateRecording(
        _id,
        LocalRecordingsCompanion(
          pendingMetadataJson: Value(encodePendingMetadataFields(owed)),
        ),
      );
      final tried = <PendingMetadataField>{};
      await pumpAtTextScale(
        tester,
        size: size,
        overrides: [
          signedInAs('owner'),
          appDatabaseProvider.overrideWithValue(db),
          localRecordingRepositoryProvider.overrideWithValue(repo),
          storytellerApiRepositoryProvider.overrideWithValue(_NoServer()),
          localRecordingStreamProvider(
            _id,
          ).overrideWith((ref) => const Stream<LocalRecordingEntity?>.empty()),
          recordingApiRepositoryProvider.overrideWithValue(api),
          syncNotifierProvider.overrideWith(() => _Sync(true)),
          roleNotifierProvider.overrideWith(_Roles.new),
          memberNotifierProvider.overrideWith(_Members.new),
          recordingsListNotifierProvider.overrideWith(_List.new),
          projectStorytellersNotifierProvider.overrideWith(_Storytellers.new),
          recentStorytellersProvider.overrideWith((_) async => []),
        ],
        child: Consumer(
          builder: (context, ref, _) {
            final notifier = ref.read(recordingDetailProvider(_id).notifier);
            final recording = ref.watch(recordingDetailProvider(_id)).recording;
            return Column(
              children: [
                TextButton(onPressed: notifier.load, child: const Text('Load')),
                TextButton(
                  onPressed: () => showEditRecordingDetailsSheet(
                    context,
                    initialTitle: recording!.title!,
                    initialDescription: recording.description!,
                    projectId: recording.projectId,
                    initialStorytellerId: recording.storytellerId,
                    onSave: (details) => notifier.saveDetails(
                      recording,
                      title: details.title,
                      description: details.description,
                      storyteller: details.storyteller,
                      tried: tried,
                    ),
                  ),
                  child: const Text('Go'),
                ),
              ],
            );
          },
        ),
      );
      await tester.tap(find.text('Load'));
      await settle(tester);
      await tester.tap(find.text('Go'));
      await settle(tester);
    }

    testWidgets('a new storyteller chosen in «Narrador» reaches the device and '
        'the server', (tester) async {
      when(
        () => api.updateRecording(any(), any()),
      ).thenAnswer((_) async => (success: true, reviewFlags: null));
      await openOverNotifier(tester);

      await tester.tap(find.text(l10nEn.recordings_noStoryteller));
      await settle(tester);
      await tester.tap(find.text('Seu Antônio'));
      await settle(tester);

      expect(
        find.bySemanticsLabel(l10nEn.recording_narratorChange('Seu Antônio')),
        findsOneWidget,
      );
      verifyNever(() => api.updateRecording(any(), any()));

      await tester.tap(find.text(l10nEn.common_save));
      await settle(tester);

      final request =
          verify(
                () => api.updateRecording('srv-1', captureAny()),
              ).captured.single
              as UpdateRecordingRequest;
      expect(request.storytellerId, 'st-9');
      expect((await repo.getRecordingById(_id))!.storytellerId, 'st-9');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 10));
    });

    testWidgets('choosing the storyteller it already has changes none', (
      tester,
    ) async {
      when(
        () => api.updateRecording(any(), any()),
      ).thenAnswer((_) async => (success: true, reviewFlags: null));
      await openOverNotifier(tester, storytellerId: 'st-9');

      await tester.tap(find.byType(AppPickField));
      await settle(tester);
      await tester.tap(find.text('Seu Antônio').last);
      await settle(tester);
      await tester.tap(find.text(l10nEn.common_save));
      await settle(tester);

      verifyNever(() => api.updateRecording(any(), any()));
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 10));
    });

    testWidgets('the opening storyteller picked back after a refusal is sent', (
      tester,
    ) async {
      var refusing = true;
      when(() => api.updateRecording(any(), any())).thenAnswer((call) async {
        final request = call.positionalArguments[1] as UpdateRecordingRequest;
        if (refusing && request.description != null) {
          throw const ForbiddenException();
        }
        return (success: true, reviewFlags: null);
      });
      await openOverNotifier(tester, storytellerId: 'st-9');
      Future<void> pickAndSave(String name) async {
        await tester.tap(find.byType(AppPickField));
        await settle(tester);
        await tester.tap(find.text(name).last);
        await settle(tester);
        await tester.tap(find.text(l10nEn.common_save));
        await settle(tester);
        await tester.pump(const Duration(seconds: 10));
      }

      await tester.enterText(
        find.byType(TextField).last,
        '$_validDescription Again.',
      );
      await pickAndSave('Dona Iraci');
      refusing = false;

      await pickAndSave('Seu Antônio');

      expect((await repo.getRecordingById(_id))!.storytellerId, 'st-9');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 10));
    });

    testWidgets('«Salvar» with nothing changed sends what the recording owes', (
      tester,
    ) async {
      when(
        () => api.updateRecording(any(), any()),
      ).thenAnswer((_) async => (success: true, reviewFlags: null));
      await openOverNotifier(tester, owed: {PendingMetadataField.genre});

      await tester.tap(find.text(l10nEn.common_save));
      await settle(tester);

      final request =
          verify(
                () => api.updateRecording('srv-1', captureAny()),
              ).captured.single
              as UpdateRecordingRequest;
      expect(request.genreId, 'g1');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 10));
    });

    testWidgets('a refusal keeps the chosen storyteller, and the keyboard '
        'does not come back after choosing', (tester) async {
      when(
        () => api.updateRecording(any(), any()),
      ).thenThrow(const ForbiddenException());
      await openOverNotifier(tester);
      await tester.tap(find.byType(TextField).first);
      await tester.pump();

      await tester.tap(find.byType(AppPickField));
      await settle(tester);
      await tester.tap(find.text('Seu Antônio'));
      await settle(tester);
      expect(tester.testTextInput.isVisible, isFalse);

      await tester.tap(find.text(l10nEn.common_save));
      await settle(tester);

      expect(find.text(l10nEn.recording_updateNoPermission), findsOneWidget);
      expect(find.text('Seu Antônio'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 10));
    });

    testWidgets('a taken name keeps the sheet, what was typed and the name '
        'on the device', (tester) async {
      when(
        () => api.updateRecording(any(), any()),
      ).thenThrow(const ConflictException());
      await openOverNotifier(tester);

      await tester.enterText(find.byType(TextField).first, 'Taken');
      await tester.enterText(
        find.byType(TextField).last,
        '$_validDescription Again.',
      );
      await tester.tap(find.text(l10nEn.common_save));
      await settle(tester);

      expect(find.text(l10nEn.recording_nameTaken), findsOneWidget);
      expect(find.text('Taken'), findsOneWidget);
      expect(find.text('$_validDescription Again.'), findsOneWidget);
      final row = (await repo.getRecordingById(_id))!;
      expect((row.title, row.description), ('Old', _validDescription));
      await tester.pumpWidget(const SizedBox());
      await tester.pump(Duration.zero);
    });
  });

  testWidgets('opened to write the description, a short one is said at once', (
    tester,
  ) async {
    await tester.pumpWidget(
      _hostApp(
        initialTitle: 'Old',
        initialDescription: 'Short',
        onResult: (_) {},
        onDone: () {},
        forDescription: true,
      ),
    );
    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();
    final sentence = find.text(l10nEn.recording_descriptionTooShortToSend);

    expect(sentence, findsOneWidget);

    await tester.enterText(find.byType(TextField).last, _validDescription);
    await tester.pump();
    expect(sentence, findsNothing);

    await tester.enterText(find.byType(TextField).last, 'Short again');
    await tester.tap(find.text(l10nEn.common_save));
    await tester.pump();
    expect(sentence, findsOneWidget);
  });

  // ENG-354: the description carries the same weight as the title now — an
  // edit may not strip a recording back down to an unusable one-liner.
  group('description is required', () {
    final tooShortMessage = l10nEn.recording_descriptionTooShort(
      minDescriptionGraphemes,
    );

    Future<void> openSheet(
      WidgetTester tester, {
      required void Function(EditRecordingDetailsResult?) onResult,
      required VoidCallback onDone,
      String initialDescription = _validDescription,
    }) async {
      await tester.pumpWidget(
        _hostApp(
          initialTitle: 'Old',
          initialDescription: initialDescription,
          onResult: onResult,
          onDone: onDone,
        ),
      );
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();
    }

    testWidgets('Save with a too-short description blocks pop and explains', (
      tester,
    ) async {
      EditRecordingDetailsResult? captured;
      var done = false;

      await openSheet(
        tester,
        onResult: (r) => captured = r,
        onDone: () => done = true,
      );

      await tester.enterText(find.byType(TextField).last, 'Too short');
      await tester.tap(find.text(l10nEn.common_save));
      await tester.pumpAndSettle();

      expect(done, isFalse, reason: 'sheet should still be open');
      expect(captured, isNull);
      expect(find.text(tooShortMessage), findsOneWidget);
    });

    testWidgets('lengthening the description clears the error and saves', (
      tester,
    ) async {
      EditRecordingDetailsResult? captured;
      var done = false;

      await openSheet(
        tester,
        initialDescription: '',
        onResult: (r) => captured = r,
        onDone: () => done = true,
      );

      await tester.tap(find.text(l10nEn.common_save));
      await tester.pumpAndSettle();
      expect(find.text(tooShortMessage), findsOneWidget);

      await tester.enterText(find.byType(TextField).last, _validDescription);
      await tester.pumpAndSettle();
      expect(find.text(tooShortMessage), findsNothing);

      await tester.tap(find.text(l10nEn.common_save));
      await tester.pumpAndSettle();

      expect(done, isTrue);
      expect(captured!.description, _validDescription);
    });
  });
}
