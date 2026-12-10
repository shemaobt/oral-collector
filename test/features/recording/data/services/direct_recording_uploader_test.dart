import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mocktail/mocktail.dart';

import 'package:oral_collector/core/config/env.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/errors/app_exception.dart';
import 'package:oral_collector/core/network/authenticated_client.dart';
import 'package:oral_collector/core/platform/file_source.dart';
import 'package:oral_collector/features/recording/data/repositories/local_recording_repository.dart';
import 'package:oral_collector/features/recording/data/services/direct_recording_uploader.dart';
import 'package:oral_collector/features/sync/data/services/resumable_upload_service.dart';

import '../../../../support/sync_engine_api.dart';

class MockSecureStorage extends Mock implements FlutterSecureStorage {}

class MockResumableUploadService extends Mock
    implements ResumableUploadService {}

class MockLocalRecordingRepository extends Mock
    implements LocalRecordingRepository {}

class FakeResumableUploadService extends Fake
    implements ResumableUploadService {
  int attempts = 0;

  @override
  Future<ResumableUploadResult> uploadFromSource({
    required String recordingId,
    required String serverId,
    required FileSource source,
    required String format,
    void Function(int bytesSent, int totalBytes)? onProgress,
  }) async {
    attempts++;
    if (attempts == 1) {
      return const ResumableUploadResult(success: false, error: 'offline');
    }
    return const ResumableUploadResult(success: true, clientCrc32c: 'AAAAAA==');
  }
}

class _NoHold implements WebSendsHolder {
  @override
  void hold(String id) {}

  @override
  void release(String id) {}
}

void main() {
  late MockSecureStorage storage;
  late MockResumableUploadService resumable;
  late MockLocalRecordingRepository repo;

  setUp(() {
    storage = MockSecureStorage();
    when(
      () => storage.read(key: any(named: 'key')),
    ).thenAnswer((_) async => 'test-token');
    resumable = MockResumableUploadService();
    repo = MockLocalRecordingRepository();
    registerFallbackValue(const LocalRecordingsCompanion());
    when(() => repo.upsertRecording(any())).thenAnswer((_) async {});
    when(() => repo.deleteRecording(any())).thenAnswer((_) async => true);
    when(
      () => repo.updateRecording(any(), any()),
    ).thenAnswer((_) async => true);
  });

  DirectUploadMetadata sampleMeta() => DirectUploadMetadata(
    projectId: 'proj-1',
    genreId: 'unclassified',
    subcategoryId: 'unclassified',
    registerId: null,
    storytellerId: 'st-1',
    userId: 'user-1',
    title: 'Web recording',
    description: null,
    durationSeconds: 12.3,
    fileSizeBytes: 10,
    format: 'm4a',
    recordedAt: DateTime.utc(2026, 4, 15, 10, 0, 0),
  );

  FileSource sampleSource(Uint8List bytes) =>
      FileSource.fromBytes(bytes, name: 'test.m4a', mimeType: 'audio/mp4');

  test('runs create, upload-url, PUT, and confirm in order', () async {
    final calls = <String>[];
    final bytes = Uint8List.fromList(List.generate(10, (i) => i));

    final httpClient = MockClient((request) async {
      final method = request.method;
      final path = request.url.path;
      calls.add('$method ${request.url}');

      if (method == 'POST' && path == '/api/oc/recordings') {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['project_id'], 'proj-1');
        expect(body['genre_id'], 'unclassified');
        expect(body['subcategory_id'], 'unclassified');
        expect(body.containsKey('register_id'), isFalse);
        expect(body['storyteller_id'], 'st-1');
        return http.Response(jsonEncode({'id': 'srv-abc'}), 201);
      }
      if (method == 'POST' && path == '/api/oc/recordings/upload-url') {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['recording_id'], 'srv-abc');
        expect(body['format'], 'm4a');
        return http.Response(
          jsonEncode({
            'upload_url': 'https://storage.googleapis.com/bucket/object',
            'content_type': 'audio/mp4',
          }),
          200,
        );
      }
      if (method == 'PUT' && request.url.host == 'storage.googleapis.com') {
        expect(request.bodyBytes, bytes);
        return http.Response('', 200);
      }
      if (method == 'POST' &&
          path == '/api/oc/recordings/srv-abc/confirm-upload') {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body.containsKey('md5_hash'), isFalse);
        expect(body['crc32c'], isA<String>());
        // base64 of 4 bytes always serializes to 8 chars (6 chars + "==").
        expect((body['crc32c'] as String).length, 8);
        return http.Response('{}', 200);
      }
      return http.Response('unexpected', 500);
    });

    final auth = AuthenticatedClient(client: httpClient, storage: storage);
    final uploader = DirectRecordingUploader(
      busy: _NoHold(),
      client: auth,
      recordingApi: apiRepoFor(auth),
      resumableUploadService: resumable,
      recordingRepo: repo,
    );

    final serverId = await uploader.upload(
      source: sampleSource(bytes),
      meta: sampleMeta(),
    );
    expect(serverId, 'srv-abc');

    expect(calls, [
      'POST ${Env.backendUrl}/api/oc/recordings',
      'POST ${Env.backendUrl}/api/oc/recordings/upload-url',
      'PUT https://storage.googleapis.com/bucket/object',
      'POST ${Env.backendUrl}/api/oc/recordings/srv-abc/confirm-upload',
    ]);
    verifyZeroInteractions(resumable);
  });

  test('throws when the create step fails', () async {
    final bytes = Uint8List(10);
    final httpClient = MockClient((request) async {
      if (request.url.path == '/api/oc/recordings') {
        return http.Response('project not found', 404);
      }
      return http.Response('unexpected', 500);
    });
    final auth = AuthenticatedClient(client: httpClient, storage: storage);
    final uploader = DirectRecordingUploader(
      busy: _NoHold(),
      client: auth,
      recordingApi: apiRepoFor(auth),
      resumableUploadService: resumable,
      recordingRepo: repo,
    );

    expect(
      () => uploader.upload(source: sampleSource(bytes), meta: sampleMeta()),
      throwsA(isA<Exception>()),
    );
  });

  Map<String, dynamic> holder({
    String userId = 'user-1',
    String uploadStatus = 'local',
    String recordedAt = '2026-04-15T10:00:00.000Z',
    String? gcsUrl,
    String genreId = 'unclassified',
    String storytellerId = 'st-1',
  }) => {
    'id': 'srv-own',
    'project_id': 'proj-1',
    'genre_id': genreId,
    'subcategory_id': 'unclassified',
    'storyteller_id': storytellerId,
    'user_id': userId,
    'title': 'Web recording',
    'duration_seconds': 12.3,
    'file_size_bytes': 10,
    'format': 'm4a',
    'gcs_url': gcsUrl,
    'upload_status': uploadStatus,
    'cleaning_status': 'none',
    'recorded_at': recordedAt,
  };

  MockClient conflictHeldBy(
    Map<String, dynamic> held,
    List<String> calls, {
    List<Object?>? patches,
    int patchStatus = 200,
  }) => MockClient((request) async {
    final path = request.url.path;
    calls.add('${request.method} $path');
    if (request.method == 'PATCH' && path == '/api/oc/recordings/srv-own') {
      patches?.add(jsonDecode(request.body));
      return http.Response('{}', patchStatus);
    }
    if (path == '/api/oc/recordings') {
      return request.method == 'POST'
          ? http.Response('title already used', 409)
          : http.Response(
              jsonEncode(
                request.url.queryParameters['upload_status'] ==
                        held['upload_status']
                    ? [held]
                    : [],
              ),
              200,
            );
    }
    if (path == '/api/oc/recordings/upload-url') {
      return http.Response(
        jsonEncode({
          'upload_url': 'https://storage.googleapis.com/bucket/object',
        }),
        200,
      );
    }
    if (request.method == 'PUT') return http.Response('', 200);
    if (path == '/api/oc/recordings/srv-own/confirm-upload') {
      return http.Response('{}', 200);
    }
    return http.Response('unexpected', 500);
  });

  DirectRecordingUploader uploaderAgainst(
    MockClient client, {
    LocalRecordingRepository? rows,
  }) {
    final auth = AuthenticatedClient(client: client, storage: storage);
    return DirectRecordingUploader(
      busy: _NoHold(),
      client: auth,
      recordingApi: apiRepoFor(auth),
      resumableUploadService: resumable,
      recordingRepo: rows ?? repo,
    );
  }

  final sameRecording = <String, Map<String, dynamic>>{
    'local': holder(),
    'uploading': holder(
      uploadStatus: 'uploading',
      recordedAt: '2026-04-16T08:00:00.000Z',
    ),
  };
  for (final MapEntry(key: state, value: held) in sameRecording.entries) {
    test(
      'a 409 held by this same recording in $state continues into it',
      () async {
        final calls = <String>[];

        final serverId = await uploaderAgainst(
          conflictHeldBy(held, calls),
        ).upload(source: sampleSource(Uint8List(10)), meta: sampleMeta());

        expect(serverId, 'srv-own');
        expect(
          calls,
          contains('POST /api/oc/recordings/srv-own/confirm-upload'),
        );
        expect(
          calls.where((c) => c == 'POST /api/oc/recordings'),
          hasLength(1),
        );
        expect(calls.where((c) => c.startsWith('PATCH')), isEmpty);
      },
    );
  }

  final cutAttempt = holder(
    uploadStatus: 'uploading',
    genreId: 'g-old',
    storytellerId: 'st-old',
  );

  for (final patchStatus in [200, 503, 403, 409]) {
    test('a continued recording sends this attempt\'s details after its '
        'audio, answered $patchStatus', () async {
      final calls = <String>[];
      final patches = <Object?>[];
      var told = 0;

      final serverId =
          await uploaderAgainst(
            conflictHeldBy(
              cutAttempt,
              calls,
              patches: patches,
              patchStatus: patchStatus,
            ),
          ).upload(
            source: sampleSource(Uint8List(10)),
            meta: sampleMeta(),
            onDetailsNotSaved: () => told++,
          );

      expect(serverId, 'srv-own');
      expect(patches.single, {
        'genre_id': 'unclassified',
        'storyteller_id': 'st-1',
      });
      expect(
        calls.indexOf('PATCH /api/oc/recordings/srv-own'),
        greaterThan(
          calls.indexOf('POST /api/oc/recordings/srv-own/confirm-upload'),
        ),
      );
      expect(calls.where((c) => c.contains('confirm-upload')), hasLength(1));
      expect(told, patchStatus == 200 ? 0 : 1);
    });
  }

  final takenBy = <String, Map<String, dynamic>>{
    'another person': holder(userId: 'user-2'),
    'a recording that has audio': holder(
      uploadStatus: 'uploading',
      gcsUrl: 'https://storage.googleapis.com/bucket/object',
    ),
  };
  for (final MapEntry(key: who, value: held) in takenBy.entries) {
    test('a 409 held by $who is reported as a taken title', () async {
      final calls = <String>[];
      final auth = AuthenticatedClient(
        client: conflictHeldBy(held, calls),
        storage: storage,
      );
      final uploader = DirectRecordingUploader(
        busy: _NoHold(),
        client: auth,
        recordingApi: apiRepoFor(auth),
        resumableUploadService: resumable,
        recordingRepo: repo,
      );

      await expectLater(
        uploader.upload(
          source: sampleSource(Uint8List(10)),
          meta: sampleMeta(),
        ),
        throwsA(
          allOf(isA<ConflictException>(), predicate(isDuplicateRecordingTitle)),
        ),
      );
      expect(calls.where((c) => c.contains('confirm-upload')), isEmpty);
    });
  }

  // ENG-354 regression: a 409 on confirm-upload means the recording is already
  // registered and its bytes are already in GCS. Reporting it as a taken title
  // would offer the user a rename that fixes nothing.
  test('a 409 from confirm-upload is not reported as a taken title', () async {
    final bytes = Uint8List(10);
    final httpClient = MockClient((request) async {
      final path = request.url.path;
      if (request.method == 'POST' && path == '/api/oc/recordings') {
        return http.Response(jsonEncode({'id': 'srv-abc'}), 201);
      }
      if (request.method == 'POST' && path == '/api/oc/recordings/upload-url') {
        return http.Response(
          jsonEncode({
            'upload_url': 'https://storage.googleapis.com/bucket/object',
            'content_type': 'audio/mp4',
          }),
          200,
        );
      }
      if (request.method == 'PUT') {
        return http.Response('', 200);
      }
      if (path == '/api/oc/recordings/srv-abc/confirm-upload') {
        return http.Response('already confirmed', 409);
      }
      return http.Response('unexpected', 500);
    });
    final auth = AuthenticatedClient(client: httpClient, storage: storage);
    final uploader = DirectRecordingUploader(
      busy: _NoHold(),
      client: auth,
      recordingApi: apiRepoFor(auth),
      resumableUploadService: resumable,
      recordingRepo: repo,
    );

    await expectLater(
      uploader.upload(source: sampleSource(bytes), meta: sampleMeta()),
      throwsA(
        allOf(
          isA<ConflictException>(),
          isNot(predicate(isDuplicateRecordingTitle)),
        ),
      ),
    );
  });

  test('create 422 is a non-retryable ValidationException', () async {
    final bytes = Uint8List(10);
    final httpClient = MockClient((request) async {
      if (request.url.path == '/api/oc/recordings') {
        return http.Response('{"detail":"description is required"}', 422);
      }
      return http.Response('unexpected', 500);
    });
    final auth = AuthenticatedClient(client: httpClient, storage: storage);
    final uploader = DirectRecordingUploader(
      busy: _NoHold(),
      client: auth,
      recordingApi: apiRepoFor(auth),
      resumableUploadService: resumable,
      recordingRepo: repo,
    );

    await expectLater(
      uploader.upload(source: sampleSource(bytes), meta: sampleMeta()),
      throwsA(
        isA<ValidationException>().having(
          (e) => e.retryable,
          'retryable',
          isFalse,
        ),
      ),
    );
  });

  test('create 503 stays a retryable ServerException', () async {
    final bytes = Uint8List(10);
    final httpClient = MockClient((request) async {
      if (request.url.path == '/api/oc/recordings') {
        return http.Response('gateway down', 503);
      }
      return http.Response('unexpected', 500);
    });
    final auth = AuthenticatedClient(client: httpClient, storage: storage);
    final uploader = DirectRecordingUploader(
      busy: _NoHold(),
      client: auth,
      recordingApi: apiRepoFor(auth),
      resumableUploadService: resumable,
      recordingRepo: repo,
    );

    await expectLater(
      uploader.upload(source: sampleSource(bytes), meta: sampleMeta()),
      throwsA(
        isA<ServerException>().having((e) => e.retryable, 'retryable', isTrue),
      ),
    );
  });

  test(
    'throws a catchable ParseException when create returns a non-string id',
    () async {
      final bytes = Uint8List(10);
      final httpClient = MockClient((request) async {
        if (request.url.path == '/api/oc/recordings') {
          return http.Response(jsonEncode({'id': 123}), 201);
        }
        return http.Response('unexpected', 500);
      });
      final auth = AuthenticatedClient(client: httpClient, storage: storage);
      final uploader = DirectRecordingUploader(
        busy: _NoHold(),
        client: auth,
        recordingApi: apiRepoFor(auth),
        resumableUploadService: resumable,
        recordingRepo: repo,
      );

      await expectLater(
        uploader.upload(source: sampleSource(bytes), meta: sampleMeta()),
        throwsA(isA<ParseException>()),
      );
    },
  );

  test('throws when GCS PUT fails', () async {
    final bytes = Uint8List(10);
    final httpClient = MockClient((request) async {
      if (request.url.path == '/api/oc/recordings') {
        return http.Response(jsonEncode({'id': 'srv-abc'}), 201);
      }
      if (request.url.path == '/api/oc/recordings/upload-url') {
        return http.Response(
          jsonEncode({
            'upload_url': 'https://storage.googleapis.com/bucket/object',
            'content_type': 'audio/mp4',
          }),
          200,
        );
      }
      if (request.method == 'PUT') {
        return http.Response('forbidden', 403);
      }
      return http.Response('unexpected', 500);
    });
    final auth = AuthenticatedClient(client: httpClient, storage: storage);
    final uploader = DirectRecordingUploader(
      busy: _NoHold(),
      client: auth,
      recordingApi: apiRepoFor(auth),
      resumableUploadService: resumable,
      recordingRepo: repo,
    );

    expect(
      () => uploader.upload(source: sampleSource(bytes), meta: sampleMeta()),
      throwsA(isA<Exception>()),
    );
  });

  test('a large send that loses the connection says so', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final rows = LocalRecordingRepository(db);
    final auth = AuthenticatedClient(
      client: MockClient((request) async {
        if (request.method == 'PUT') throw http.ClientException('offline');
        return request.url.path == '/api/oc/recordings'
            ? http.Response('{"id": "srv-A"}', 201)
            : http.Response('{"session_uri": "https://gcs.test/s/1"}', 200);
      }),
      storage: storage,
    );
    final uploader = DirectRecordingUploader(
      busy: _NoHold(),
      client: auth,
      recordingApi: apiRepoFor(auth),
      resumableUploadService: ResumableUploadService(
        client: auth,
        recordingRepo: rows,
      ),
      recordingRepo: rows,
    );

    await expectLater(
      uploader.upload(
        source: sampleSource(Uint8List(5 * 1024 * 1024 + 1)),
        meta: sampleMeta(),
      ),
      throwsA(isA<NetworkException>()),
    );
  });

  test('retrying a failed resumable web import does not hit UNIQUE constraint '
      'and completes', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final realRepo = LocalRecordingRepository(db);

    final httpClient = MockClient((request) async {
      final path = request.url.path;
      if (request.method == 'POST' && path == '/api/oc/recordings') {
        return http.Response(jsonEncode({'id': 'srv-A'}), 201);
      }
      if (request.method == 'POST' &&
          path == '/api/oc/recordings/srv-A/confirm-upload') {
        return http.Response('{}', 200);
      }
      return http.Response('unexpected', 500);
    });
    final auth = AuthenticatedClient(client: httpClient, storage: storage);

    final fakeResumable = FakeResumableUploadService();
    final uploader = DirectRecordingUploader(
      busy: _NoHold(),
      client: auth,
      recordingApi: apiRepoFor(auth),
      resumableUploadService: fakeResumable,
      recordingRepo: realRepo,
    );

    // Must exceed DirectRecordingUploader's 5 MB small-file threshold so the
    // upload takes the resumable (shadow-row) path under test.
    const bigSize = 5 * 1024 * 1024 + 1;
    DirectUploadMetadata bigMeta() => DirectUploadMetadata(
      projectId: 'proj-1',
      genreId: 'unclassified',
      subcategoryId: 'unclassified',
      userId: 'user-1',
      title: 'Big web recording',
      durationSeconds: 60,
      fileSizeBytes: bigSize,
      format: 'm4a',
      recordedAt: DateTime.utc(2026, 4, 15, 10),
    );
    Uint8List bigBytes() => Uint8List(bigSize);

    // First attempt fails mid-upload, leaving a shadow row behind.
    await expectLater(
      uploader.upload(source: sampleSource(bigBytes()), meta: bigMeta()),
      throwsA(isA<Exception>()),
    );

    // Retry over the surviving shadow row must complete, not crash.
    final serverId = await uploader.upload(
      source: sampleSource(bigBytes()),
      meta: bigMeta(),
    );

    expect(serverId, 'srv-A');
    expect(await realRepo.getRecordingById('web_srv-A'), isNull);
  });

  test('a small send cut short after the create keeps a row that leads back '
      'to its stored audio, and one sent leaves none', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final rows = LocalRecordingRepository(db);
    var putFails = true;
    final auth = AuthenticatedClient(
      client: MockClient(
        (request) async => switch (request.url.path) {
          '/api/oc/recordings' => http.Response('{"id": "srv-abc"}', 201),
          '/api/oc/recordings/upload-url' => http.Response(
            '{"upload_url": "https://storage.googleapis.com/b/o"}',
            200,
          ),
          _ when request.method == 'PUT' => http.Response(
            '',
            putFails ? 503 : 200,
          ),
          _ => http.Response('{}', 200),
        },
      ),
      storage: storage,
    );
    final uploader = DirectRecordingUploader(
      busy: _NoHold(),
      client: auth,
      recordingApi: apiRepoFor(auth),
      resumableUploadService: resumable,
      recordingRepo: rows,
    );
    FileSource stored() => FileSource.fromBytes(
      Uint8List(10),
      name: 'web_record_1.m4a',
      storageKey: 'web_record_1.m4a',
    );

    await expectLater(
      uploader.upload(source: stored(), meta: sampleMeta()),
      throwsA(isA<Exception>()),
    );
    final row = await rows.getRecordingById('web_srv-abc');
    expect(
      [row?.uploadStatus, row?.serverId, row?.localFilePath, row?.userId],
      ['web_uploading', 'srv-abc', 'web_record_1.m4a', 'user-1'],
    );

    putFails = false;
    await uploader.upload(source: stored(), meta: sampleMeta());

    expect(await rows.getRecordingById('web_srv-abc'), isNull);
  });

  test('a small send that stops at the confirm has sent all of it', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final rows = LocalRecordingRepository(db);
    final progress = <int>[];
    final uploader = uploaderAgainst(
      MockClient(
        (request) async => switch (request.url.path) {
          '/api/oc/recordings' => http.Response('{"id": "srv-abc"}', 201),
          '/api/oc/recordings/upload-url' => http.Response(
            '{"upload_url": "https://storage.googleapis.com/b/o"}',
            200,
          ),
          '/api/oc/recordings/srv-abc/confirm-upload' => http.Response('', 503),
          _ => http.Response('', 200),
        },
      ),
      rows: rows,
    );

    await expectLater(
      uploader.upload(
        source: sampleSource(Uint8List(10)),
        meta: sampleMeta(),
        onProgress: (sent, total) => progress.add(sent * 100 ~/ total),
      ),
      throwsA(isA<Exception>()),
    );

    final row = await rows.getRecordingById('web_srv-abc');
    expect(
      [progress, row?.uploadedBytes],
      [
        [100],
        10,
      ],
    );
  });

  test('a large send cut short is sent again from where it stopped, on the '
      'same session', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final rows = LocalRecordingRepository(db);
    const cut = 8 * 1024 * 1024;
    const size = cut + 1024;
    final held = {
      ...holder(uploadStatus: 'uploading'),
      'file_size_bytes': size,
    };
    var created = false;
    var cutNext = true;
    final sessions = <String>[];
    final ranges = <String>[];
    final auth = AuthenticatedClient(
      client: MockClient((request) async {
        final path = request.url.path;
        if (path == '/api/oc/recordings' && request.method == 'POST') {
          if (created) return http.Response('title already used', 409);
          created = true;
          return http.Response('{"id": "srv-own"}', 201);
        }
        if (path == '/api/oc/recordings') {
          final uploading =
              request.url.queryParameters['upload_status'] == 'uploading';
          return http.Response(jsonEncode(uploading ? [held] : []), 200);
        }
        if (path == '/api/oc/recordings/resumable-upload-url') {
          sessions.add(path);
          return http.Response('{"session_uri": "https://gcs.test/s/1"}', 200);
        }
        if (request.method == 'PUT') {
          final range = request.headers['content-range']!;
          ranges.add(range);
          if (range.startsWith('bytes */') || range.startsWith('bytes 0-')) {
            return http.Response(
              '',
              308,
              headers: {'range': 'bytes=0-${cut - 1}'},
            );
          }
          if (cutNext) {
            cutNext = false;
            return http.Response('', 503);
          }
          return http.Response('', 200);
        }
        return http.Response('{}', 200);
      }),
      storage: storage,
    );
    final uploader = DirectRecordingUploader(
      busy: _NoHold(),
      client: auth,
      recordingApi: apiRepoFor(auth),
      resumableUploadService: ResumableUploadService(
        client: auth,
        recordingRepo: rows,
      ),
      recordingRepo: rows,
    );
    FileSource stored() => FileSource.fromBytes(
      Uint8List(size),
      name: 'web_record_1.m4a',
      storageKey: 'web_record_1.m4a',
    );
    final meta = DirectUploadMetadata(
      projectId: 'proj-1',
      genreId: 'unclassified',
      subcategoryId: 'unclassified',
      storytellerId: 'st-1',
      userId: 'user-1',
      title: 'Web recording',
      durationSeconds: 12.3,
      fileSizeBytes: size,
      format: 'm4a',
      recordedAt: DateTime.utc(2026, 4, 15, 10),
    );

    await expectLater(
      uploader.upload(source: stored(), meta: meta),
      throwsA(isA<Exception>()),
    );
    ranges.clear();
    await uploader.upload(source: stored(), meta: meta);

    expect(sessions, hasLength(1));
    expect(ranges, ['bytes */$size', 'bytes $cut-${size - 1}/$size']);
  });

  test('recusa upload-url http inseguro sem fazer PUT', () async {
    final bytes = Uint8List(10);
    final calls = <String>[];
    final httpClient = MockClient((request) async {
      calls.add('${request.method} ${request.url}');
      final path = request.url.path;
      if (request.method == 'POST' && path == '/api/oc/recordings') {
        return http.Response(jsonEncode({'id': 'srv-abc'}), 201);
      }
      if (request.method == 'POST' && path == '/api/oc/recordings/upload-url') {
        return http.Response(
          jsonEncode({
            'upload_url': 'http://evil.com/leak',
            'content_type': 'audio/mp4',
          }),
          200,
        );
      }
      return http.Response('unexpected', 500);
    });
    final auth = AuthenticatedClient(client: httpClient, storage: storage);
    final uploader = DirectRecordingUploader(
      busy: _NoHold(),
      client: auth,
      recordingApi: apiRepoFor(auth),
      resumableUploadService: resumable,
      recordingRepo: repo,
    );

    await expectLater(
      uploader.upload(source: sampleSource(bytes), meta: sampleMeta()),
      throwsA(isA<Exception>()),
    );
    expect(calls.any((c) => c.startsWith('PUT')), isFalse);
  });
}
