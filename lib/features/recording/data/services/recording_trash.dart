import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/observability/error_reporter.dart';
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

  static Future<String?> putInTrash({
    required String sourcePath,
    required Map<String, dynamic> metadata,
  }) async {
    if (kIsWeb) return null;

    final source = File(sourcePath);
    if (!await source.exists()) return null;

    final dir = await _trashDir();
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final originalName = sourcePath.split(Platform.pathSeparator).last;
    final trashedName = '${stamp}_$originalName';
    final trashedPath = '${dir.path}/$trashedName';

    final note = File('$trashedPath$_metadataSuffix');
    await note.writeAsString(
      jsonEncode({
        ...metadata,
        'trashedAt': DateTime.now().toIso8601String(),
        'trashedPath': trashedPath,
      }),
    );
    try {
      try {
        await source.rename(trashedPath);
      } on FileSystemException {
        await source.copy(trashedPath);
        await source.delete();
      }
      await File(trashedPath).setLastModified(DateTime.now());
    } on FileSystemException {
      if (await File(trashedPath).exists() && !await source.exists()) {
        await File(trashedPath).rename(sourcePath);
      }
      await note.delete();
      rethrow;
    }
    return trashedPath;
  }

  static Future<bool> giveBackFile(
    String trashedPath, {
    required String to,
  }) async {
    final back = [(from: trashedPath, to: to)];
    if (!await _canMove(back) || !await _moveAll(back)) return false;
    final note = File('$trashedPath$_metadataSuffix');
    if (await note.exists()) await note.delete();
    return true;
  }

  static final _discarding = <String, Future<void>>{};

  static Future<void> putRecordingInTrash(
    RecordingSessionRepository sessions,
    String sessionId, {
    bool isWeb = kIsWeb,
  }) async {
    if (isWeb) return;
    return _discarding[sessionId] ??= _discard(sessions, sessionId)
        .whenComplete(() {
          _discarding.remove(sessionId);
        });
  }

  static Future<void> _discard(
    RecordingSessionRepository sessions,
    String sessionId,
  ) async {
    final session = await sessions.getById(sessionId);
    if (session == null || session.status == 'discarded') return;

    final dir = await _trashDir();
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final sources = await _audioOf(sessions, session);
    final moves = [
      for (final (i, from) in sources.indexed)
        (from: from, to: '${dir.path}/${stamp}_${i}_${p.basename(from)}'),
    ];
    final now = DateTime.now();
    await Future.wait([for (final f in sources) File(f).setLastModified(now)]);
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
    await sessions.markDiscarded(sessionId);
  }

  static Future<bool> giveBackRecording(
    RecordingSessionRepository sessions,
    String sessionId, {
    bool isWeb = kIsWeb,
  }) async {
    if (isWeb) return false;
    final meta = await _sessionMeta(sessionId);
    final note = meta == null ? null : await _readNote(meta);
    if (note == null) return false;
    final moves = note.back;
    if (!await _canMove(moves)) return false;

    await sessions.restoreStatus(sessionId, note.status);
    if (!await _moveAll(moves)) {
      await sessions.markDiscarded(sessionId);
      return false;
    }
    await meta!.delete();
    return true;
  }

  static Future<void> putNewPartInTrash(
    RecordingSessionRepository sessions,
    RecordingSession before, {
    required List<String> pieces,
    required List<String> segments,
    required double seconds,
  }) async {
    final dir = await _trashDir();
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final moves = [
      for (final (i, from) in pieces.indexed)
        (from: from, to: '${dir.path}/${stamp}_${i}_${p.basename(from)}'),
    ];
    final now = DateTime.now();
    await Future.wait([for (final f in pieces) File(f).setLastModified(now)]);
    final meta = File('${dir.path}/$stamp${_partMetaSuffix(before.id)}');
    await meta.writeAsString(
      jsonEncode({
        'segments': segments,
        'seconds': seconds,
        'files': [
          for (final m in moves) {'from': m.from, 'to': m.to},
        ],
      }),
    );
    if (!await _moveAll(moves)) {
      await meta.delete();
      throw FileSystemException('could not trash the new part', before.id);
    }
    await sessions.restore(before);
  }

  static Future<bool> giveBackNewPart(
    RecordingSessionRepository sessions,
    String sessionId,
  ) async {
    final meta = await _latestMeta(_partMetaSuffix(sessionId));
    if (meta == null) return false;
    final data = jsonDecode(await meta.readAsString());
    if (data case {
      'segments': final List segments,
      'seconds': final num seconds,
      'files': final List files,
    }) {
      final back = [
        for (final f in files)
          if (f case {'from': final String from, 'to': final String to})
            (from: to, to: from),
      ];
      if (back.length != files.length || !await _canMove(back)) return false;
      if (!await _moveAll(back)) return false;
      await sessions.continueFrom(sessionId, [
        for (final s in segments) '$s',
      ], seconds.toDouble());
      await meta.delete();
      return true;
    }
    return false;
  }

  static Future<void> tidyAtLaunch(
    RecordingSessionRepository sessions, {
    required Future<void> Function() thenScan,
    required ErrorReporter reporter,
  }) async {
    try {
      final corrupt = await _reconcileRecordings(sessions, reporter);
      await pruneOldTrash(keeping: corrupt);
    } on FileSystemException catch (error, stack) {
      reporter.reportError(error, stack);
      return;
    }
    await thenScan();
  }

  static Future<Set<String>> _reconcileRecordings(
    RecordingSessionRepository sessions,
    ErrorReporter reporter,
  ) async {
    final corrupt = <String>{};
    final metas = [
      await for (final entity in (await _trashDir()).list())
        if (entity is File && entity.path.endsWith(_sessionSuffix)) entity,
    ];
    for (final meta in metas) {
      final note = await _readNote(meta);
      if (note == null) {
        final name = p.basename(meta.path);
        reporter.reportError(
          FormatException('corrupt trash note', name),
          StackTrace.current,
        );
        corrupt.add(_stampOf(name));
        continue;
      }
      final row = await sessions.getById(note.sessionId);
      if (row == null || row.status == 'discarded') continue;
      final pending = [
        for (final m in note.back)
          if (await File(m.from).exists()) m,
      ];
      if (await _canMove(pending) && await _moveAll(pending)) {
        await meta.delete();
      }
    }
    return corrupt;
  }

  static String _stampOf(String name) => name.split('_').first;

  static Future<
    ({String sessionId, String status, List<({String from, String to})> back})?
  >
  _readNote(File meta) async {
    final Object? data;
    try {
      data = jsonDecode(utf8.decode(await meta.readAsBytes()));
    } on FormatException {
      return null;
    }
    if (data case {
      'sessionId': final String sessionId,
      'status': final String status,
      'files': final List files,
    }) {
      final back = [
        for (final f in files)
          if (f case {'from': final String from, 'to': final String to})
            (from: to, to: from),
      ];
      if (back.length == files.length) {
        return (sessionId: sessionId, status: status, back: back);
      }
    }
    return null;
  }

  static Future<bool> _canMove(List<({String from, String to})> moves) async {
    for (final m in moves) {
      if (!await File(m.from).exists() ||
          await FileSystemEntity.type(m.to) != FileSystemEntityType.notFound) {
        return false;
      }
    }
    return true;
  }

  static const _sessionSuffix = '.session$_metadataSuffix';

  static String _sessionMetaSuffix(String sessionId) =>
      '_$sessionId$_sessionSuffix';

  static String _partMetaSuffix(String sessionId) =>
      '_$sessionId.part$_metadataSuffix';

  static Future<File?> _sessionMeta(String sessionId) =>
      _latestMeta(_sessionMetaSuffix(sessionId));

  static Future<File?> _latestMeta(String suffix) async {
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

  static Future<void> pruneOldTrash({
    int maxAgeHours = 24,
    Set<String> keeping = const {},
  }) async {
    if (kIsWeb) return;

    final dir = await _trashDir();
    if (!await dir.exists()) return;

    final cutoff = DateTime.now().subtract(Duration(hours: maxAgeHours));

    await for (final entity in dir.list(followLinks: false)) {
      if (keeping.contains(_stampOf(p.basename(entity.path)))) continue;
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
