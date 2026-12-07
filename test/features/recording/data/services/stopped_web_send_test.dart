import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/errors/app_exception.dart';
import 'package:oral_collector/features/recording/data/repositories/local_recording_repository.dart';
import 'package:oral_collector/features/recording/data/services/stopped_web_send.dart';
import 'package:oral_collector/features/recording/domain/entities/server_recording.dart';
import 'package:oral_collector/features/recording/domain/repositories/recording_api_repository.dart';

class _Server implements RecordingApiRepository {
  final held = <String, String>{};
  final deleted = <String>[];
  bool hangs = false;

  @override
  Future<ServerRecording> getRecording(String serverId) async {
    if (hangs) await Completer<void>().future;
    final status = held[serverId];
    if (status == null) {
      throw const ValidationException(code: 'client_404', statusCode: 404);
    }
    return ServerRecording(
      id: serverId,
      projectId: 'proj-1',
      genreId: 'genre-1',
      durationSeconds: 305,
      fileSizeBytes: 4096,
      format: 'webm',
      uploadStatus: status,
      cleaningStatus: 'none',
      recordedAt: DateTime.utc(2026, 12, 1),
    );
  }

  @override
  Future<void> deleteRecording(String serverId) async {
    deleted.add(serverId);
    held.remove(serverId);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

void main() {
  late AppDatabase db;
  late LocalRecordingRepository rows;
  late _Server server;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    rows = LocalRecordingRepository(db);
    server = _Server();
    await db
        .into(db.localRecordings)
        .insert(
          LocalRecordingsCompanion.insert(
            id: 'web_srv-1',
            projectId: 'proj-1',
            genreId: 'genre-1',
            localFilePath: 'web_record_1.webm',
            uploadStatus: const Value('web_uploading'),
            serverId: const Value('srv-1'),
            userId: const Value('A'),
            recordedAt: DateTime.utc(2026, 12, 1),
          ),
        );
  });

  Future<bool> discard({Duration wait = const Duration(seconds: 30)}) async =>
      discardStoppedWebSends(
        server,
        rows,
        await rows.getPendingWebUploads(),
        wait: wait,
      );

  test('a send the server holds cut short leaves the server and the '
      'browser', () async {
    server.held['srv-1'] = 'uploading';

    expect(await discard(), isTrue);

    expect(server.deleted, ['srv-1']);
    expect(await rows.getPendingWebUploads(), isEmpty);
  });

  test('a send the server already holds complete stays on the server; only '
      'the row leaves', () async {
    server.held['srv-1'] = 'uploaded';

    expect(await discard(), isTrue);

    expect(server.deleted, isEmpty);
    expect(server.held, {'srv-1': 'uploaded'});
    expect(await rows.getPendingWebUploads(), isEmpty);
  });

  test('a send the server no longer has leaves the browser', () async {
    expect(await discard(), isTrue);

    expect(await rows.getPendingWebUploads(), isEmpty);
  });

  test('a server that never answers counts as unreachable and nothing '
      'leaves', () async {
    server.hangs = true;

    expect(await discard(wait: const Duration(milliseconds: 50)), isFalse);

    expect(server.deleted, isEmpty);
    expect(await rows.getPendingWebUploads(), hasLength(1));
  });
}
