import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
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
import 'package:oral_collector/features/recording/domain/repositories/recording_api_repository.dart';
import 'package:oral_collector/features/recording/presentation/recordings_list_screen.dart';
import 'package:oral_collector/features/sync/data/providers.dart';
import 'package:oral_collector/features/sync/domain/repositories/sync_engine.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/l10n/app_localizations_en.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/pump_until.dart';
import '../../../support/signed_in.dart';
import '../../../support/text_scale.dart';

final _l10n = AppLocalizationsEn();

const _project = Project(id: 'p1', name: 'Kwanga stories', languageId: 'l1');

class _NoServer extends Mock implements RecordingApiRepository {}

class _StillEngine extends Mock implements SyncEngine {}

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

class _Offline extends SyncNotifier {
  @override
  SyncState build() => const SyncState(isOnline: false);

  @override
  Future<void> processQueue() async {}
}

void main() {
  late AppDatabase db;
  late LocalRecordingRepository repo;
  late _NoServer api;

  Future<void> showList(WidgetTester tester, {String? serverId}) async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    repo = LocalRecordingRepository(db);
    api = _NoServer();
    when(() => api.deleteRecording(any())).thenAnswer((_) async {});
    await repo.insertRecording(
      LocalRecordingsCompanion.insert(
        id: 'r1',
        projectId: 'p1',
        genreId: 'g1',
        title: const Value('Ruth at the well'),
        localFilePath: '',
        recordedAt: DateTime(2026, 1, 1),
        userId: const Value('owner'),
        serverId: Value(serverId),
        uploadStatus: Value(serverId == null ? 'local' : 'uploaded'),
      ),
    );
    await pumpAtTextScale(
      tester,
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        localRecordingRepositoryProvider.overrideWithValue(repo),
        recordingApiRepositoryProvider.overrideWithValue(api),
        syncEngineProvider.overrideWithValue(_StillEngine()),
        projectNotifierProvider.overrideWith(_Project.new),
        genreNotifierProvider.overrideWith(_Genres.new),
        roleNotifierProvider.overrideWith(_Manager.new),
        syncNotifierProvider.overrideWith(_Offline.new),
        signedInAs('owner'),
      ],
      child: const RecordingsListScreen(),
    );
    await pumpUntil(
      tester,
      () => find.text('Ruth at the well').evaluate().isNotEmpty,
    );
  }

  Future<void> swipe(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 2));
    await tester.drag(find.byType(Dismissible), const Offset(-600, 0));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> leave(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  }

  testWidgets('a swipe on a recording only on the phone deletes it with no '
      'question, and «Desfazer» brings it back', (tester) async {
    await showList(tester);

    await swipe(tester);
    await pumpUntil(
      tester,
      () => find.text(_l10n.recording_deleted).evaluate().isNotEmpty,
    );

    expect(find.text(_l10n.recording_deleteEverywhereTitle), findsNothing);
    expect(find.text('Ruth at the well'), findsNothing);
    expect(await tester.runAsync(() => repo.getRecordingById('r1')), isNull);

    await tester.tap(find.text(_l10n.common_undo));
    await pumpUntil(
      tester,
      () => find.text('Ruth at the well').evaluate().isNotEmpty,
    );

    final back = await tester.runAsync(() => repo.getRecordingById('r1'));
    expect((back!.title, back.uploadStatus), ('Ruth at the well', 'local'));
    await leave(tester);
  });

  testWidgets('a swipe on a recording in the project asks «Excluir de todos '
      'os lugares?», and «Cancelar» keeps it', (tester) async {
    await showList(tester, serverId: 'srv-1');

    await swipe(tester);

    expect(find.text(_l10n.recording_deleteEverywhereTitle), findsOneWidget);
    expect(find.text(_l10n.recording_deleteEverywhereMessage), findsOneWidget);
    await tester.tap(find.text(_l10n.common_cancel));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Ruth at the well'), findsOneWidget);
    expect(
      (await tester.runAsync(() => repo.getRecordingById('r1')))?.serverId,
      'srv-1',
    );
    await leave(tester);
  });

  testWidgets('«Excluir» on a recording in the project deletes it and offers '
      'no «Desfazer»', (tester) async {
    await showList(tester, serverId: 'srv-1');

    await swipe(tester);
    await tester.tap(find.text(_l10n.common_delete).last);
    await pumpUntil(
      tester,
      () => find.text('Ruth at the well').evaluate().isEmpty,
    );

    expect(find.text(_l10n.recording_deleted), findsNothing);
    expect(find.text(_l10n.common_undo), findsNothing);
    expect(await tester.runAsync(() => repo.getRecordingById('r1')), isNull);
    await leave(tester);
  });

  testWidgets('«Cancelar» on the question leaves the typed search in place '
      'and the keyboard shut', (tester) async {
    await showList(tester, serverId: 'srv-1');
    await tester.enterText(find.byType(TextField), 'Ruth');
    await tester.pump();

    await swipe(tester);
    await tester.tap(find.text(_l10n.common_cancel));
    await tester.pump(const Duration(seconds: 1));

    final field = tester.widget<EditableText>(find.byType(EditableText));
    expect(field.controller.text, 'Ruth');
    expect(field.focusNode.hasFocus, isFalse);
    await leave(tester);
  });
}
