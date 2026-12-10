/// What the recording still owes must survive its own upload (ENG-379).
///
/// The server recomputes the review flags on create and returns them; if the
/// client drops them, the row that just got a `serverId` reads as "owes
/// nothing" — and the incomplete-record warning disappears at the exact moment
/// the upload finishes. Written against real Drift rather than a mocked
/// repository on purpose: the failure is a write that never happens, which a
/// fake that echoes its argument back cannot show.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/network/authenticated_client.dart';
import 'package:oral_collector/features/recording/data/repositories/local_recording_repository.dart';
import 'package:oral_collector/features/recording/domain/entities/review_pendency.dart';
import 'package:oral_collector/features/storyteller/data/repositories/local_storyteller_repository.dart';
import 'package:oral_collector/features/sync/data/repositories/sync_engine.dart';
import 'package:oral_collector/features/sync/data/services/upload_downloader.dart';
import 'package:oral_collector/features/sync/domain/repositories/connectivity_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../support/sync_engine_api.dart';

class _AlwaysOkDownloader implements UploadDownloader {
  const _AlwaysOkDownloader();

  @override
  Future<UploadResult> putChunk({
    required String taskId,
    required String url,
    required String filePath,
    required int offset,
    required int end,
    required Map<String, String> headers,
  }) async => const UploadResult(statusCode: 200);

  @override
  Future<void> cancel(String taskId) async {}

  @override
  Future<void> cancelAll() async {}

  @override
  Future<void> resumeAfterCancel() async {}
}

class _OnlineConnectivity implements ConnectivityService {
  @override
  Future<bool> get isOnline async => true;

  @override
  Future<bool> get isOnWifi async => true;

  @override
  Stream<bool> get onConnectivityChanged => const Stream.empty();
}

class _MockSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late AppDatabase db;
  late LocalRecordingRepository repo;
  late File audioFile;
  late _MockSecureStorage storage;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storage = _MockSecureStorage();
    when(
      () => storage.read(key: any(named: 'key')),
    ).thenAnswer((_) async => 'test-token');
    tempDir = Directory.systemTemp.createTempSync('sync_engine_flags_test');
    audioFile = File('${tempDir.path}/rec-1.m4a')..writeAsBytesSync([1, 2, 3]);
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = LocalRecordingRepository(db);
  });

  tearDown(() async {
    await db.close();
    tempDir.deleteSync(recursive: true);
  });

  Future<void> seedUnclassified({String? automaticTitle}) =>
      repo.insertRecording(
        LocalRecordingsCompanion(
          id: const Value('rec-1'),
          projectId: const Value('proj-1'),
          userId: const Value('user-a'),
          genreId: const Value('unclassified'),
          subcategoryId: const Value('unclassified'),
          registerId: const Value(null),
          title: Value(automaticTitle ?? 'Story'),
          automaticTitle: Value(automaticTitle),
          // Long enough to clear the create-time description rule (ENG-354).
          description: const Value(
            'A description with enough substance to be accepted',
          ),
          durationSeconds: const Value(60),
          fileSizeBytes: Value(audioFile.lengthSync()),
          format: const Value('m4a'),
          localFilePath: Value(audioFile.path),
          uploadStatus: const Value('local'),
          cleaningStatus: const Value('none'),
          recordedAt: Value(DateTime.utc(2026, 5, 1)),
        ),
      );

  SyncEngineImpl buildEngine(
    List<Map<String, String>> createFlags, {
    Future<void> Function()? whileCreating,
    List<Map<String, dynamic>>? patches,
    int refusals = 0,
    Map<String, dynamic>? held,
    int patchStatus = 200,
    List<String>? calls,
    String? uploadedAt,
    DateTime Function() now = DateTime.now,
  }) {
    var creates = 0;
    final client = MockClient((request) async {
      final path = request.url.path;
      calls?.add('${request.method} $path');

      if (request.method == 'GET' && path == '/api/oc/recordings') {
        final inState =
            held != null &&
            request.url.queryParameters['upload_status'] ==
                held['upload_status'];
        return http.Response(jsonEncode(inState ? [held] : []), 200);
      }
      if (request.method == 'POST' &&
          path == '/api/oc/recordings' &&
          (held != null || ++creates <= refusals)) {
        return http.Response('{}', 409);
      }

      if (request.method == 'PATCH' && path == '/api/oc/recordings/srv-1') {
        patches?.add(jsonDecode(request.body) as Map<String, dynamic>);
        return http.Response('{}', patchStatus);
      }
      if (request.method == 'POST' && path == '/api/oc/recordings') {
        await whileCreating?.call();
        return http.Response(
          jsonEncode({'id': 'srv-1', 'review_flags': createFlags}),
          201,
        );
      }
      if (request.method == 'POST' && path == '/api/oc/recordings/upload-url') {
        return http.Response(
          jsonEncode({
            'upload_url': 'https://storage.googleapis.com/test',
            'content_type': 'audio/mp4',
          }),
          200,
        );
      }
      if (request.url.host == 'storage.googleapis.com') {
        return http.Response('', 200);
      }
      if (request.method == 'POST' && path.contains('/confirm-upload')) {
        return http.Response(
          jsonEncode({
            'gcs_url': 'https://storage.googleapis.com/bucket/file.m4a',
            'uploaded_at': uploadedAt,
          }),
          200,
        );
      }
      return http.Response('Not Found', 404);
    });

    final authClient = AuthenticatedClient(client: client, storage: storage);
    return SyncEngineImpl(
      recordingRepo: repo,
      storytellerRepo: LocalStorytellerRepository(db),
      connectivity: _OnlineConnectivity(),
      client: authClient,
      recordingApi: apiRepoFor(authClient),
      signedInUserId: () => 'user-a',
      uploadDownloader: const _AlwaysOkDownloader(),
      now: now,
    );
  }

  group('the send time is', () {
    final clock = DateTime(2026, 12, 2, 11, 40);
    for (final (name, answer, stored) in [
      (
        'the confirm\'s',
        '2026-12-02T10:15:00Z',
        DateTime.utc(2026, 12, 2, 10, 15),
      ),
      ('the device clock when the confirm has none', null, clock),
      ('the device clock when the confirm\'s does not parse', 'x', clock),
    ]) {
      test(name, () async {
        await seedUnclassified();

        await buildEngine(
          const [],
          uploadedAt: answer,
          now: () => clock,
        ).processQueue();

        final saved = await repo.getRecordingEntityById('rec-1');
        expect(saved!.uploadStatus, 'uploaded');
        expect(saved.uploadedAt!.toUtc(), stored.toUtc());
      });
    }
  });

  test('an unclassified recording still owes a classification after its own '
      'upload', () async {
    await seedUnclassified();

    await buildEngine([
      {'code': 'missing_classification', 'origin': 'system'},
    ]).processQueue();

    final saved = await repo.getRecordingEntityById('rec-1');
    expect(saved, isNotNull);
    expect(saved!.serverId, 'srv-1');
    expect(saved.uploadStatus, 'uploaded');
    expect(recordingPendencies(saved), [PendencyKind.classification]);
  });

  test(
    'a server that reports nothing owed leaves the row owing nothing',
    () async {
      await seedUnclassified();

      await buildEngine(const []).processQueue();

      final saved = await repo.getRecordingEntityById('rec-1');
      expect(saved, isNotNull);
      expect(saved!.reviewFlags, isEmpty);
      expect(recordingPendencies(saved), isEmpty);
    },
  );

  test('a classification written while the create is in flight reaches the '
      'server in the same pass', () async {
    await seedUnclassified();
    final creating = Completer<void>();
    final answer = Completer<void>();
    final patches = <Map<String, dynamic>>[];
    final engine = buildEngine(
      const [],
      patches: patches,
      whileCreating: () async {
        creating.complete();
        await answer.future;
      },
    );

    final pass = engine.processQueue();
    await creating.future;
    await repo.classify(
      'rec-1',
      genreId: 'g-narrative',
      subcategoryId: 's-origin',
    );
    answer.complete();
    await pass;

    expect(patches.single, {
      'genre_id': 'g-narrative',
      'subcategory_id': 's-origin',
    });
  });

  test('an automatic name renamed after a refusal is not owed back as an '
      'edit', () async {
    await seedUnclassified(automaticTitle: '23 Nov, 14:32');
    final patches = <Map<String, dynamic>>[];
    final engine = buildEngine(const [], patches: patches, refusals: 1);

    await engine.processQueue();
    await engine.processQueue();

    final row = (await repo.getRecordingById('rec-1'))!;
    expect(row.uploadStatus, 'uploaded');
    expect(row.title, '23 Nov, 14:32:00');
    expect(row.pendingMetadataJson, '[]');
    expect(row.metadataEditedByUserId, isNull);
    expect(patches, isEmpty);
  });

  group('continuing the own recording a cut send left with no audio', () {
    Map<String, dynamic> held({
      String genreId = 'unclassified',
      String description = 'A description with enough substance to be accepted',
      String? storytellerId,
    }) => {
      'id': 'srv-1',
      'project_id': 'proj-1',
      'user_id': 'user-a',
      'title': 'Story',
      'genre_id': genreId,
      'subcategory_id': 'unclassified',
      'description': description,
      'storyteller_id': storytellerId,
      'duration_seconds': 60.0,
      'file_size_bytes': 3,
      'format': 'm4a',
      'gcs_url': null,
      'upload_status': 'uploading',
      'cleaning_status': 'none',
      'recorded_at': '2026-04-30T08:00:00.000Z',
      'review_flags': <Object>[],
    };
    final cutAttempt = held(
      genreId: 'g-old',
      description: 'What the cut-short attempt carried, long enough',
      storytellerId: 'st-old',
    );

    for (final patchStatus in [200, 503]) {
      test('ends sent with the details of this attempt owed until the server '
          'takes them, answered $patchStatus', () async {
        await seedUnclassified();
        final patches = <Map<String, dynamic>>[];
        final calls = <String>[];

        await buildEngine(
          const [],
          held: cutAttempt,
          patches: patches,
          patchStatus: patchStatus,
          calls: calls,
        ).processQueue();

        expect(patches.single, {
          'genre_id': 'unclassified',
          'description': 'A description with enough substance to be accepted',
          'storyteller_id': null,
        });
        expect(
          calls.indexOf('PATCH /api/oc/recordings/srv-1'),
          greaterThan(
            calls.indexOf('POST /api/oc/recordings/srv-1/confirm-upload'),
          ),
        );
        expect(calls.where((c) => c.contains('confirm-upload')), hasLength(1));
        final row = (await repo.getRecordingById('rec-1'))!;
        expect(row.uploadStatus, 'uploaded');
        expect(
          row.metadataSyncStatus,
          patchStatus == 200 ? 'synced' : 'pending',
        );
        expect(
          jsonDecode(row.pendingMetadataJson),
          patchStatus == 200
              ? isEmpty
              : unorderedEquals(['genre', 'description', 'storyteller']),
        );
      });
    }

    test('details the recording already holds send no change', () async {
      await seedUnclassified();
      final patches = <Map<String, dynamic>>[];

      await buildEngine(
        const [],
        held: held(),
        patches: patches,
      ).processQueue();

      expect(patches, isEmpty);
      expect((await repo.getRecordingById('rec-1'))!.uploadStatus, 'uploaded');
    });

    test(
      'a recording another row on this device carries is not continued',
      () async {
        await seedUnclassified();
        await repo.insertRecording(
          LocalRecordingsCompanion(
            id: const Value('rec-0'),
            projectId: const Value('proj-1'),
            userId: const Value('user-a'),
            genreId: const Value('unclassified'),
            title: const Value('Story'),
            durationSeconds: const Value(60),
            fileSizeBytes: const Value(3),
            format: const Value('m4a'),
            localFilePath: Value(audioFile.path),
            serverId: const Value('srv-1'),
            uploadStatus: const Value('local'),
            cleaningStatus: const Value('none'),
            recordedAt: Value(DateTime.utc(2026, 4, 30)),
          ),
        );

        await buildEngine(const [], held: held()).processQueue();

        final row = (await repo.getRecordingById('rec-1'))!;
        expect(row.uploadStatus, 'failed_conflict');
        expect(row.serverId, isNull);
      },
    );
  });
}
