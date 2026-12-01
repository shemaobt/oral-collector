import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/auth/auth_state.dart';
import 'package:oral_collector/features/auth/domain/entities/user.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/database/database_provider.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_notifier.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_state.dart';
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/data/repositories/recording_session_repository.dart';
import 'package:oral_collector/features/recording/data/services/confirmation_draft_store.dart';
import 'package:oral_collector/features/recording/data/services/recovery_coordinator.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/interrupted_sessions_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_state.dart';
import 'package:oral_collector/features/recording/presentation/save_recording/save_recording_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

const _thirtyTwoLetters = 'A festa do milho na beira do rio';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory docs;
  late AppDatabase db;
  late RecordingSessionRepository sessions;
  late ProviderContainer container;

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
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        authNotifierProvider.overrideWith(_SignedIn.new),
        projectNotifierProvider.overrideWith(_ActiveProject.new),
        syncNotifierProvider.overrideWith(_IdleSync.new),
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

  SaveRecordingNotifier form(RecordingResult result, {bool kept = false}) {
    final provider = saveRecordingProvider((result: result, kept: kept));
    open.add(container.listen(provider, (_, _) {}));
    return container.read(provider.notifier);
  }

  SaveRecordingNotifier filled(RecordingResult result, {bool kept = false}) =>
      form(result, kept: kept)
        ..choose('st-iraci')
        ..describe(' $_thirtyTwoLetters\n');

  SaveRecordingState stateOf(RecordingResult result) =>
      container.read(saveRecordingProvider((result: result, kept: false)));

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

  test('5 — a kept recording saved through both steps leaves para salvar, '
      'named by its own date', () async {
    final result = await stopped(startedAt: DateTime(2026, 11, 22, 9, 5));
    await sessions.markCrashed('sess-1');
    await container.read(recoveryCoordinatorProvider).refresh();
    expect(unsaved(), contains('sess-1'));
    final kept = await container
        .read(interruptedSessionsNotifierProvider.notifier)
        .save('sess-1');

    await filled(kept!, kept: true).save(locale: 'pt');

    await expectSavedAs(result, '22 nov, 09:05');
    expect(unsaved(), isNot(contains('sess-1')));
  });
}
