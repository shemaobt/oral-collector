import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/database/database_provider.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_notifier.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_state.dart';
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/data/repositories/recording_session_repository.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_state.dart';
import 'package:oral_collector/features/recording/presentation/save_recording/save_recording_notifier.dart';
import 'package:oral_collector/features/storyteller/domain/entities/storyteller.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';

const _projectId = 'proj-1';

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

  setUpAll(initializeDateFormatting);

  setUp(() async {
    docs = Directory.systemTemp.createTempSync('eng3127_');

    db = AppDatabase.forTesting(NativeDatabase.memory());
    sessions = RecordingSessionRepository(db);
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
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

  Future<RecordingResult> stopped() async {
    final audio = '${docs.path}/recording_sess-1.m4a';
    File(audio).writeAsStringSync('audio');
    await sessions.insertSession(
      RecordingSessionsCompanion.insert(
        id: 'sess-1',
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
      sessionId: 'sess-1',
    );
  }

  SaveRecordingNotifier form(RecordingResult result) {
    final provider = saveRecordingProvider(result);
    container.listen(provider, (_, _) {});
    return container.read(provider.notifier);
  }

  SaveRecordingNotifier filled(RecordingResult result) => form(result)
    ..choose(_iraci)
    ..describe(' $_thirtyTwoLetters\n');

  bool canSave(RecordingResult result) =>
      container.read(saveRecordingProvider(result)).canSave;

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
      ..choose(_iraci)
      ..describe('a' * 19);
    expect(canSave(result), isFalse);
    await notifier.save(locale: 'pt');
    expect(await savedRows(), isEmpty);

    notifier.describe('a' * 20);
    expect(canSave(result), isTrue);
  });
}
