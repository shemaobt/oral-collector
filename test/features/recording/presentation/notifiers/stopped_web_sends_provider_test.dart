import 'dart:async';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/platform/file_source.dart';
import 'package:oral_collector/core/providers/http_client_provider.dart';
import 'package:oral_collector/core/providers/secure_storage_provider.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_notifier.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_state.dart';
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/data/repositories/local_recording_repository.dart';
import 'package:oral_collector/features/recording/data/services/direct_recording_uploader.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/stopped_web_sends_provider.dart';

import '../../../../support/signed_in.dart';

class _Storage extends Mock implements FlutterSecureStorage {}

class _InProject extends ProjectNotifier {
  @override
  ProjectState build() => const ProjectState(
    activeProject: Project(id: 'proj-1', name: 'P', languageId: 'pt'),
  );
}

void main() {
  late AppDatabase db;
  late LocalRecordingRepository repo;
  late Completer<int> putAnswer;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    repo = LocalRecordingRepository(db);
    putAnswer = Completer<int>();
  });

  ProviderContainer container() {
    final storage = _Storage();
    when(
      () => storage.read(key: any(named: 'key')),
    ).thenAnswer((_) async => 'token');
    final client = MockClient((request) async {
      final path = request.url.path;
      if (path == '/api/oc/recordings') {
        return http.Response('{"id":"srv-1"}', 201);
      }
      if (path.endsWith('upload-url')) {
        return http.Response(
          '{"upload_url":"https://bucket.test/put","content_type":"audio/webm"}',
          200,
        );
      }
      if (request.method == 'PUT') {
        return http.Response('', await putAnswer.future);
      }
      return http.Response('{}', 200);
    });
    final c = ProviderContainer(
      overrides: [
        isWebPlatformProvider.overrideWithValue(true),
        localRecordingRepositoryProvider.overrideWithValue(repo),
        httpClientProvider.overrideWithValue(client),
        secureStorageProvider.overrideWithValue(storage),
        projectNotifierProvider.overrideWith(_InProject.new),
        signedInAs('A'),
      ],
    );
    addTearDown(c.dispose);
    c.listen(stoppedWebSendsProvider, (_, _) {});
    return c;
  }

  Future<void> row(
    String id, {
    String project = 'proj-1',
    String owner = 'A',
  }) => db
      .into(db.localRecordings)
      .insert(
        LocalRecordingsCompanion.insert(
          id: id,
          projectId: project,
          genreId: 'genre-1',
          localFilePath: '',
          uploadStatus: const Value('web_uploading'),
          serverId: Value('srv-$id'),
          userId: Value(owner),
          recordedAt: DateTime.utc(2026, 12, 1),
        ),
      );

  Future<String> send(ProviderContainer c) => c
      .read(directRecordingUploaderProvider)
      .upload(
        source: FileSource.fromBytes(
          Uint8List(64),
          name: 'a.webm',
          mimeType: 'audio/webm',
          storageKey: 'web_record_1.webm',
        ),
        meta: DirectUploadMetadata(
          projectId: 'proj-1',
          genreId: 'genre-1',
          subcategoryId: 'sub-1',
          userId: 'A',
          title: 'Canto de roda',
          durationSeconds: 305,
          fileSizeBytes: 64,
          format: 'webm',
          recordedAt: DateTime.utc(2026, 12, 1),
        ),
      );

  List<String> listed(ProviderContainer c) => [
    for (final r in c.read(stoppedWebSendsProvider)) r.id,
  ];

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 50));

  test('lists only the signed-in person\'s stopped sends of the active '
      'project', () async {
    await row('mine');
    await row('theirs', owner: 'B');
    await row('elsewhere', project: 'proj-2');
    final c = container();
    await settle();

    expect(listed(c), ['mine']);
    expect(c.read(stoppedSendServerIdsProvider), {'srv-mine'});
  });

  test('a sending running in this tab is not listed, and shows without a '
      'reload once it stops', () async {
    final c = container();
    final sending = send(c);
    await settle();

    expect(await repo.getPendingWebUploads(), hasLength(1));
    expect(listed(c), isEmpty);

    putAnswer.complete(500);
    await expectLater(
      sending,
      throwsA(isA<Exception>().having((e) => '$e', 'failure', contains('500'))),
    );
    await settle();

    expect(listed(c), ['web_srv-1']);
  });
}
