import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../../core/database/app_database.dart';
import '../repositories/recording_session_repository.dart';
import 'audio_path_resolver.dart';

class RecordingTrash {
  static const _folderName = '.trash';
  static const _metadataSuffix = '.json';

  static Future<Directory> _trashDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/$_folderName');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  static Future<void> putInTrash({
    required String sourcePath,
    required Map<String, dynamic> metadata,
  }) async {
    if (kIsWeb) return;

    final source = File(sourcePath);
    if (!await source.exists()) return;

    final dir = await _trashDir();
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final originalName = sourcePath.split(Platform.pathSeparator).last;
    final trashedName = '${stamp}_$originalName';
    final trashedPath = '${dir.path}/$trashedName';

    try {
      await source.rename(trashedPath);
    } on FileSystemException {
      await source.copy(trashedPath);
      await source.delete();
    }
    await File(trashedPath).setLastModified(DateTime.now());

    final meta = {
      ...metadata,
      'trashedAt': DateTime.now().toIso8601String(),
      'trashedPath': trashedPath,
    };
    await File('$trashedPath$_metadataSuffix').writeAsString(jsonEncode(meta));
  }

  static Future<void> putRecordingInTrash(
    RecordingSessionRepository sessions,
    String sessionId, {
    bool isWeb = kIsWeb,
  }) async {
    if (isWeb) return;
    final session = await sessions.getById(sessionId);
    if (session == null || session.status == 'discarded') return;

    final dir = await _trashDir();
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final sources = await _audioOf(sessions, session);
    final moves = [
      for (final (i, from) in sources.indexed)
        (from: from, to: '${dir.path}/${stamp}_${i}_${p.basename(from)}'),
    ];
    final meta = File('${dir.path}/$stamp${_sessionMetaSuffix(sessionId)}');
    await meta.writeAsString(
      jsonEncode({
        'sessionId': sessionId,
        'status': session.status,
        'files': [
          for (final m in moves) {'from': m.from, 'to': m.to},
        ],
      }),
    );

    if (!await _moveAll(moves)) {
      await meta.delete();
      throw FileSystemException('could not trash the recording', sessionId);
    }
    for (final m in moves) {
      await File(m.to).setLastModified(DateTime.now());
    }
    await sessions.markDiscarded(sessionId);
  }

  static Future<bool> giveBackRecording(
    RecordingSessionRepository sessions,
    String sessionId, {
    bool isWeb = kIsWeb,
  }) async {
    if (isWeb) return false;
    final meta = await _sessionMeta(sessionId);
    if (meta == null) return false;

    final data = jsonDecode(await meta.readAsString()) as Map<String, dynamic>;
    final moves = [
      for (final f in (data['files'] as List).cast<Map<String, dynamic>>())
        (from: f['to'] as String, to: f['from'] as String),
    ];
    for (final m in moves) {
      if (await FileSystemEntity.type(m.to) != FileSystemEntityType.notFound) {
        return false;
      }
    }

    if (!await _moveAll(moves)) return false;
    await sessions.restoreStatus(sessionId, data['status'] as String);
    await meta.delete();
    return true;
  }

  static String _sessionMetaSuffix(String sessionId) =>
      '_$sessionId.session$_metadataSuffix';

  static Future<File?> _sessionMeta(String sessionId) async {
    final suffix = _sessionMetaSuffix(sessionId);
    final found = [
      await for (final entity in (await _trashDir()).list())
        if (entity is File && entity.path.endsWith(suffix)) entity.path,
    ]..sort();
    return found.isEmpty ? null : File(found.last);
  }

  static Future<List<String>> _audioOf(
    RecordingSessionRepository sessions,
    RecordingSession session,
  ) async {
    final segments = await resolveSegmentPaths(
      sessions.decodeSegmentPaths(session),
    );
    final anchor = await resolveRecordingPath(session.finalizedAudioPath ?? '');
    return {...segments, ?anchor}.toList();
  }

  static Future<bool> _moveAll(List<({String from, String to})> moves) async {
    final done = <({String from, String to})>[];
    for (final m in moves) {
      try {
        await File(m.from).rename(m.to);
      } on FileSystemException {
        for (final back in done.reversed) {
          await File(back.to).rename(back.from);
        }
        return false;
      }
      done.add(m);
    }
    return true;
  }

  static Future<void> pruneOldTrash({int maxAgeHours = 24}) async {
    if (kIsWeb) return;

    final dir = await _trashDir();
    if (!await dir.exists()) return;

    final cutoff = DateTime.now().subtract(Duration(hours: maxAgeHours));

    await for (final entity in dir.list(followLinks: false)) {
      try {
        final stat = await entity.stat();
        if (stat.modified.isBefore(cutoff)) {
          if (entity is File) {
            await entity.delete();
          } else if (entity is Directory) {
            await entity.delete(recursive: true);
          }
        }
      } on FileSystemException {
        continue;
      }
    }
  }
}
