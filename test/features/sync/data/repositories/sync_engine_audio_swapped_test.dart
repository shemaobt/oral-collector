import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/network/authenticated_client.dart';
import 'package:oral_collector/features/recording/data/repositories/local_recording_repository.dart';
import 'package:oral_collector/features/storyteller/data/repositories/local_storyteller_repository.dart';
import 'package:oral_collector/features/sync/data/repositories/sync_engine.dart';
import 'package:oral_collector/features/sync/data/services/upload_downloader.dart';
import 'package:oral_collector/features/sync/domain/repositories/connectivity_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../support/pump_until.dart';
import '../../../../support/sync_engine_api.dart';

class _Online implements ConnectivityService {
  @override
  Future<bool> get isOnline async => true;
  @override
  Future<bool> get isOnWifi async => true;
  @override
  Stream<bool> get onConnectivityChanged => const Stream.empty();
}

class _Token implements FlutterSecureStorage {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<String?>.value('t');
}

class _Uploads implements UploadDownloader {
  final puts = <String>[];
  final held = <String, Completer<void>>{};

  @override
  Future<UploadResult> putChunk({
    required String taskId,
    required String url,
    required String filePath,
    required int offset,
    required int end,
    required Map<String, String> headers,
  }) async {
    puts.add(filePath);
    await held[filePath]?.future;
    if (!File(filePath).existsSync()) {
      throw FileSystemException('gone', filePath);
    }
    return const UploadResult(statusCode: 200);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory dir;
  late File a;
  late File b;
  late AppDatabase db;
  late LocalRecordingRepository repo;
  late _Uploads uploads;
  late Map<String, int> serverSize;
  late Completer<void>? patchHeld;
  late Completer<void>? createHeld;
  late Completer<void>? confirmHeld;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    dir = Directory.systemTemp.createTempSync('audio_swapped_');
    a = File('${dir.path}/a.m4a')..writeAsBytesSync([1, 2, 3]);
    b = File('${dir.path}/b.m4a')..writeAsBytesSync([4, 5, 6, 7, 8]);
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = LocalRecordingRepository(db);
    uploads = _Uploads();
    serverSize = {};
    patchHeld = null;
    createHeld = null;
    confirmHeld = null;
  });

  tearDown(() async {
    await db.close();
    dir.deleteSync(recursive: true);
  });

  SyncEngineImpl engine() {
    final client = AuthenticatedClient(
      storage: _Token(),
      client: MockClient((request) async {
        final path = request.url.path;
        final id = path.split('/').length > 4 ? path.split('/')[4] : '';
        if (request.method == 'POST' && path.endsWith('/oc/recordings')) {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          final created = 'srv-${(body['title'] as String).split(' ').last}';
          serverSize[created] = body['file_size_bytes'] as int;
          final held = createHeld;
          createHeld = null;
          await held?.future;
          return http.Response(jsonEncode({'id': created}), 201);
        }
        if (request.method == 'PATCH') {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          final held = patchHeld;
          patchHeld = null;
          await held?.future;
          serverSize[id] = body['file_size_bytes'] as int? ?? serverSize[id]!;
          return http.Response(jsonEncode({'id': id}), 200);
        }
        if (path.endsWith('/confirm-upload')) {
          final held = confirmHeld;
          confirmHeld = null;
          await held?.future;
          return id.contains('other') ||
                  File(uploads.puts.last).lengthSync() == serverSize[id]
              ? http.Response(jsonEncode({'gcs_url': 'gs://b'}), 200)
              : http.Response('size mismatch', 400);
        }
        return http.Response(
          jsonEncode({
            'upload_url': 'https://storage.googleapis.com/t',
            'content_type': 'audio/mp4',
          }),
          200,
        );
      }),
    );
    return SyncEngineImpl(
      recordingRepo: repo,
      storytellerRepo: LocalStorytellerRepository(db),
      connectivity: _Online(),
      client: client,
      recordingApi: apiRepoFor(client),
      signedInUserId: () => 'u1',
      uploadDownloader: uploads,
    );
  }

  Future<void> insert(String id, File audio, {String? serverId}) =>
      repo.insertRecording(
        LocalRecordingsCompanion(
          id: Value(id),
          projectId: const Value('proj'),
          userId: const Value('u1'),
          genreId: const Value('genre-1'),
          subcategoryId: const Value('sub-1'),
          serverId: Value(serverId),
          title: Value('Story $id'),
          description: const Value('a description with enough substance'),
          durationSeconds: const Value(30),
          fileSizeBytes: Value(audio.lengthSync()),
          format: const Value('m4a'),
          localFilePath: Value(audio.path),
          uploadStatus: Value(serverId == null ? 'local' : 'uploaded'),
          recordedAt: Value(DateTime.utc(2026, 5, 1)),
        ),
      );

  Future<void> swapTo(File audio) => repo.replaceAudioAndQueueResend(
    recordingId: 'rec',
    newFilePath: audio.path,
    newDurationSeconds: 30,
    newFileSizeBytes: audio.lengthSync(),
    editedBy: 'u1',
  );

  Future<void> expectServerEndsWithA(String serverId) async {
    final row = (await repo.getRecordingById('rec'))!;
    expect(uploads.puts.last, a.path);
    expect(serverSize[serverId], 3);
    expect((row.localFilePath, row.uploadStatus), (a.path, 'uploaded'));
    expect(await repo.getPendingMetadataSyncsOf('u1'), isEmpty);
  }

  test('audio swapped back while the new audio goes up costs the owed edit '
      'nothing, and the next pass sends the audio on the phone', () async {
    await insert('rec', a, serverId: 'srv-1');
    serverSize['srv-1'] = 3;
    final sync = engine();
    await swapTo(b);
    final arrives = uploads.held[b.path] = Completer<void>();

    final pass = sync.processQueue();
    await waitUntil(() => uploads.puts.isNotEmpty);
    await swapTo(a);
    b.deleteSync();
    arrives.complete();
    await pass;
    await sync.processQueue();

    await expectServerEndsWithA('srv-1');
  });

  test('audio swapped back while its new size is on its way to the server '
      'waits for the old size to go first', () async {
    await insert('rec', a, serverId: 'srv-1');
    serverSize['srv-1'] = 3;
    final sync = engine();
    await swapTo(b);
    final patched = patchHeld = Completer<void>();

    final pass = sync.processQueue();
    await pumpEventQueue();
    await swapTo(a);
    patched.complete();
    await pass;
    await sync.processQueue();

    await expectServerEndsWithA('srv-1');
  });

  test('a phone-only recording swapped back while others go up sends the '
      'audio on the phone', () async {
    for (final n in [1, 2, 3]) {
      final other = File('${dir.path}/other$n.m4a')..writeAsBytesSync([9]);
      uploads.held[other.path] = Completer<void>();
      await insert('a-other-$n', other);
    }
    await insert('rec', b);
    final sync = engine();

    final pass = sync.processQueue(maxConcurrency: 3);
    await waitUntil(() => uploads.puts.length >= 3);
    await repo.replaceAudio(
      recordingId: 'rec',
      newFilePath: a.path,
      newDurationSeconds: 30,
      newFileSizeBytes: 3,
    );
    b.deleteSync();
    for (final held in uploads.held.values) {
      held.complete();
    }
    await pass;
    await sync.processQueue();

    final row = (await repo.getRecordingById('rec'))!;
    expect(row.uploadStatus, 'uploaded');
    expect(
      uploads.puts.where((p) => p.endsWith('m4a') && !p.contains('other')),
      [a.path],
    );
  });

  test('a phone-only recording swapped back while its create is on its way '
      'owes the server the audio on the phone', () async {
    await insert('rec', b);
    final sync = engine();
    final created = createHeld = Completer<void>();

    final pass = sync.processQueue();
    await waitUntil(() => serverSize.isNotEmpty);
    await swapTo(a);
    b.deleteSync();
    created.complete();
    await pass;
    await repo.updateRecording(
      'rec',
      LocalRecordingsCompanion(lastRetryAt: Value(DateTime.utc(2000))),
    );
    await sync.processQueue();
    await sync.processQueue();

    await expectServerEndsWithA('srv-rec');
  });

  test('a sent recording swapped while it waits behind other uploads is not '
      'sent ahead of its new size', () async {
    for (final n in [1, 2, 3]) {
      final other = File('${dir.path}/other$n.m4a')..writeAsBytesSync([9]);
      uploads.held[other.path] = Completer<void>();
      await insert('a-other-$n', other);
    }
    await insert('rec', a, serverId: 'srv-rec');
    await repo.updateRecording(
      'rec',
      const LocalRecordingsCompanion(uploadStatus: Value('failed')),
    );
    serverSize['srv-rec'] = 3;
    final sync = engine();

    final pass = sync.processQueue(maxConcurrency: 3);
    await waitUntil(() => uploads.puts.length >= 3);
    await swapTo(b);
    for (final held in uploads.held.values) {
      held.complete();
    }
    await pass;

    expect(uploads.puts, isNot(contains(b.path)));
    await sync.processQueue();
    final row = (await repo.getRecordingById('rec'))!;
    expect((uploads.puts.last, serverSize['srv-rec']), (b.path, 5));
    expect(row.uploadStatus, 'uploaded');
  });

  test('audio swapped back to a file of the same length while the new one is '
      'being confirmed still owes the server the file on the phone', () async {
    final same = File('${dir.path}/same.m4a')..writeAsBytesSync([7, 7, 7]);
    await insert('rec', a, serverId: 'srv-1');
    serverSize['srv-1'] = 3;
    final sync = engine();
    await swapTo(same);
    final confirmed = confirmHeld = Completer<void>();

    final pass = sync.processQueue();
    await waitUntil(() => uploads.puts.isNotEmpty);
    await pumpEventQueue();
    await swapTo(a);
    confirmed.complete();
    await pass;
    await sync.processQueue();

    expect(uploads.puts, [same.path, a.path]);
    expect(await repo.getPendingMetadataSyncsOf('u1'), isEmpty);
  });
}
