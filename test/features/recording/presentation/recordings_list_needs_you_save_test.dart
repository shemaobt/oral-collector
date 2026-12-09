import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/database/database_provider.dart';
import 'package:oral_collector/features/auth/data/providers/role_provider.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_notifier.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_state.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_notifier.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_state.dart';
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/data/repositories/local_recording_repository.dart';
import 'package:oral_collector/features/recording/domain/entities/recording_filter.dart';
import 'package:oral_collector/features/recording/domain/entities/server_recording.dart';
import 'package:oral_collector/features/recording/domain/repositories/recording_api_repository.dart';
import 'package:oral_collector/features/recording/presentation/recordings_list_screen.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/l10n/app_localizations_en.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/pump_until.dart';
import '../../../support/signed_in.dart';
import '../../../support/text_scale.dart';

final _l10n = AppLocalizationsEn();

const _project = Project(id: 'p1', name: 'Kwanga stories', languageId: 'l1');

class _ServerRows implements RecordingApiRepository {
  _ServerRows([this._answer = const []]);

  final List<ServerRecording> _answer;

  @override
  Future<int> countRecordings(
    String projectId, {
    bool anyReviewFlag = false,
    RecordingFilter filter = noRecordingFilter,
    String search = '',
  }) async => _answer.length;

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
  }) async => _answer;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not expected');
}

class _Project extends ProjectNotifier {
  @override
  ProjectState build() => const ProjectState(activeProject: _project);
}

class _Genres extends GenreNotifier {
  @override
  GenreState build() => const GenreState();

  @override
  Future<void> fetchGenres() async {}
}

class _Manager extends RoleNotifier {
  @override
  RoleState build() => const RoleState();

  @override
  bool canManageProject(String projectId) => true;
}

class _RecordingRetries extends SyncNotifier {
  _RecordingRetries(
    this._repo,
    this._retried, {
    bool online = false,
    Future<void>? sending,
  }) : _online = online,
       _sending = sending;

  final Future<void>? _sending;

  final bool _online;

  final LocalRecordingRepository _repo;
  final List<String> _retried;

  @override
  SyncState build() => SyncState(isOnline: _online);

  @override
  Future<void> processQueue() async {}

  @override
  Future<void> resetAndRetry(String recordingId) async {
    _retried.add(recordingId);
    await _repo.updateRecording(
      recordingId,
      const LocalRecordingsCompanion(uploadStatus: Value('local')),
    );
    if (_sending case final sending?) {
      await _repo.markAsUploading(recordingId);
      await sending;
    }
  }
}

void main() {
  testWidgets('three takes parked for a description nobody wrote are «Falta '
      'ficha» rows, and the block «Precisa de você» stays away', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = LocalRecordingRepository(db);
    for (final id in ['r1', 'r2', 'r3']) {
      await repo.insertRecording(
        LocalRecordingsCompanion.insert(
          id: id,
          projectId: 'p1',
          genreId: 'g1',
          registerId: const Value('formal'),
          title: Value('Imported $id'),
          localFilePath: '/nowhere/$id.m4a',
          recordedAt: DateTime(2026, 1, 1),
          userId: const Value('owner'),
          uploadStatus: const Value('failed_description'),
        ),
      );
    }

    await pumpAtTextScale(
      tester,
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        localRecordingRepositoryProvider.overrideWithValue(repo),
        recordingApiRepositoryProvider.overrideWithValue(_ServerRows()),
        projectNotifierProvider.overrideWith(_Project.new),
        genreNotifierProvider.overrideWith(_Genres.new),
        roleNotifierProvider.overrideWith(_Manager.new),
        syncNotifierProvider.overrideWith(
          () => _RecordingRetries(repo, <String>[]),
        ),
        signedInAs('owner'),
      ],
      child: const RecordingsListScreen(),
    );
    await pumpUntil(
      tester,
      () => find.text('Imported r1').evaluate().isNotEmpty,
    );

    expect(find.text(_l10n.sendState_needsYou), findsNothing);
    expect(find.text(_l10n.sendState_missingDetails), findsNWidgets(3));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('«Trocar o nome» › «Salvar»: the name is saved, the send is '
      'queued again and the block loses the recording', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = LocalRecordingRepository(db);
    final retried = <String>[];
    await repo.insertRecording(
      LocalRecordingsCompanion.insert(
        id: 'r1',
        projectId: 'p1',
        genreId: 'g1',
        registerId: const Value('formal'),
        title: const Value('Taken name'),
        description: const Value('A folk tale about the river spirits.'),
        storytellerId: const Value('st-1'),
        localFilePath: '/nowhere/r1.m4a',
        recordedAt: DateTime(2026, 1, 1),
        userId: const Value('owner'),
        uploadStatus: const Value('failed_conflict'),
      ),
    );

    await pumpAtTextScale(
      tester,
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        localRecordingRepositoryProvider.overrideWithValue(repo),
        recordingApiRepositoryProvider.overrideWithValue(_ServerRows()),
        projectNotifierProvider.overrideWith(_Project.new),
        genreNotifierProvider.overrideWith(_Genres.new),
        roleNotifierProvider.overrideWith(_Manager.new),
        syncNotifierProvider.overrideWith(
          () => _RecordingRetries(repo, retried),
        ),
        signedInAs('owner'),
      ],
      child: const RecordingsListScreen(),
    );
    await pumpUntil(
      tester,
      () => find.text(_l10n.recording_needRename).evaluate().isNotEmpty,
    );

    await tester.tap(find.text(_l10n.recording_needRename));
    await pumpUntil(
      tester,
      () => find.text(_l10n.recording_editDetails).evaluate().isNotEmpty,
    );
    await pumpUntil(
      tester,
      () => tester.getTopLeft(find.text(_l10n.common_save)).dy < 844,
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Taken name'),
      'A free name',
    );
    await tester.tap(find.text(_l10n.common_save));
    await pumpUntil(
      tester,
      () => find.text(_l10n.common_save).evaluate().isEmpty,
    );
    await tester.pump(const Duration(seconds: 1));

    final saved = (await repo.getRecordingById('r1'))!;
    expect((saved.title, saved.uploadStatus), ('A free name', 'local'));
    expect(retried, ['r1']);
    expect(find.text(_l10n.sendState_needsYou), findsNothing);
    expect(find.text('A free name'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('«Tentar de novo» on the server\'s copy of an edited audio whose '
      'resend was refused resends the device row', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = LocalRecordingRepository(db);
    final retried = <String>[];
    await repo.insertRecording(
      LocalRecordingsCompanion.insert(
        id: 'r1',
        projectId: 'p1',
        genreId: 'g1',
        registerId: const Value('formal'),
        title: const Value('Edited story'),
        description: const Value('A folk tale about the river spirits.'),
        storytellerId: const Value('st-1'),
        localFilePath: '/nowhere/r1.m4a',
        recordedAt: DateTime(2026, 1, 1),
        userId: const Value('owner'),
        serverId: const Value('srv-1'),
        gcsUrl: const Value('https://example.com/r1.m4a'),
        uploadStatus: const Value('failed_refused'),
      ),
    );
    final served = ServerRecording(
      id: 'srv-1',
      projectId: 'p1',
      genreId: 'g1',
      registerId: 'formal',
      storytellerId: 'st-1',
      userId: 'owner',
      title: 'Edited story',
      description: 'A folk tale about the river spirits.',
      durationSeconds: 30,
      fileSizeBytes: 1024,
      format: 'm4a',
      gcsUrl: 'https://example.com/r1.m4a',
      uploadStatus: 'uploaded',
      cleaningStatus: 'none',
      recordedAt: DateTime(2026, 1, 1),
    );

    await pumpAtTextScale(
      tester,
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        localRecordingRepositoryProvider.overrideWithValue(repo),
        recordingApiRepositoryProvider.overrideWithValue(_ServerRows([served])),
        projectNotifierProvider.overrideWith(_Project.new),
        genreNotifierProvider.overrideWith(_Genres.new),
        roleNotifierProvider.overrideWith(_Manager.new),
        syncNotifierProvider.overrideWith(
          () => _RecordingRetries(repo, retried, online: true),
        ),
        signedInAs('owner'),
      ],
      child: const RecordingsListScreen(),
    );
    await pumpUntil(
      tester,
      () => find.text(_l10n.common_retry).evaluate().isNotEmpty,
    );

    await tester.tap(find.text(_l10n.common_retry));
    await pumpUntil(tester, () => retried.isNotEmpty);

    expect(retried, ['r1']);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('«Tentar de novo» on a first send the project refused takes it '
      'out of the block while it is sending', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = LocalRecordingRepository(db);
    final upload = Completer<void>();
    await repo.insertRecording(
      LocalRecordingsCompanion.insert(
        id: 'r1',
        projectId: 'p1',
        genreId: 'g1',
        registerId: const Value('formal'),
        title: const Value('First send'),
        description: const Value('A folk tale about the river spirits.'),
        storytellerId: const Value('st-1'),
        localFilePath: '/nowhere/r1.m4a',
        recordedAt: DateTime(2026, 1, 1),
        userId: const Value('owner'),
        serverId: const Value('srv-1'),
        uploadStatus: const Value('failed_refused'),
      ),
    );

    await pumpAtTextScale(
      tester,
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        localRecordingRepositoryProvider.overrideWithValue(repo),
        recordingApiRepositoryProvider.overrideWithValue(_ServerRows()),
        projectNotifierProvider.overrideWith(_Project.new),
        genreNotifierProvider.overrideWith(_Genres.new),
        roleNotifierProvider.overrideWith(_Manager.new),
        syncNotifierProvider.overrideWith(
          () =>
              _RecordingRetries(repo, [], online: true, sending: upload.future),
        ),
        signedInAs('owner'),
      ],
      child: const RecordingsListScreen(),
    );
    await pumpUntil(
      tester,
      () => find.text(_l10n.common_retry).evaluate().isNotEmpty,
    );

    await tester.tap(find.text(_l10n.common_retry));
    await pumpUntil(
      tester,
      () => find.text(_l10n.sendState_sending).evaluate().isNotEmpty,
    );

    expect(find.text(_l10n.sendState_needsYou), findsNothing);
    expect(find.text(_l10n.common_retry), findsNothing);
    upload.complete();
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });
}
