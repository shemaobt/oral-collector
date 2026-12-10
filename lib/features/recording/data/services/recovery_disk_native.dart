import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../../core/database/app_database.dart';
import '../repositories/recording_session_repository.dart';
import 'segment_paths.dart';
import 'wav_header_repair.dart';

typedef DocumentsPathResolver = Future<String> Function();

/// A metade da recuperação que varre o diretório de documentos.
///
/// Tudo o que precisa de `dart:io` mora aqui, e é por isso que o coordenador
/// deixou de precisar dele (ENG-519, fatia 2). O que sobrou lá é decisão sobre
/// estado, que vale nas duas plataformas.
class RecoveryDisk {
  RecoveryDisk({
    WavHeaderRepair? wavRepair,
    DocumentsPathResolver? documentsPath,
  }) : _wavRepair = wavRepair ?? const WavHeaderRepair(),
       _documentsPath =
           documentsPath ??
           (() async => (await getApplicationDocumentsDirectory()).path);

  final WavHeaderRepair _wavRepair;
  final DocumentsPathResolver _documentsPath;

  /// Um arquivo de segmento que nunca chegou ao banco — o `_stopNative` que
  /// morreu entre gravar e registrar. Existe no disco e em lugar nenhum mais,
  /// então só uma listagem o encontra.
  Future<bool> hasOrphanSegmentFiles(String sessionId) async {
    final entries = await _list();
    if (entries.isEmpty) return false;
    final prefix = SegmentPaths.prefixFor(await _documentsPath(), sessionId);
    return entries.any(
      (e) => e is File && SegmentPaths.parseIndex(e.path, prefix) != null,
    );
  }

  Future<void> repairInFlightSegments(
    RecordingSession session,
    RecordingSessionRepository repo,
  ) async {
    final String documentsPath;
    try {
      documentsPath = await _documentsPath();
    } catch (_) {
      return;
    }

    final prefix = SegmentPaths.prefixFor(documentsPath, session.id);
    final current = await repo.getById(session.id);
    if (current == null) return;
    final declaredNames = <String>{};
    final declared = <String>[];
    var doubledSeconds = 0.0;
    final listed = repo.decodeSegmentPaths(current);
    for (final path in listed) {
      if (declaredNames.add(p.basename(path))) {
        declared.add(path);
      } else {
        doubledSeconds += await _secondsOf(
          '$documentsPath/${p.basename(path)}',
        );
      }
    }
    final holdsJoinedAudio = current.finalizedAudioPath != null;
    final candidates = <_OrphanedFile>[];
    for (final entry in await _list()) {
      if (entry is! File) continue;
      final index = SegmentPaths.parseIndex(entry.path, prefix);
      if (index == null) continue;
      if (declaredNames.contains(p.basename(entry.path))) continue;
      if (holdsJoinedAudio && index <= current.lastSegmentIndex) continue;
      candidates.add(_OrphanedFile(entry, index));
    }

    final attached = <_OrphanedFile>[];
    var attachedSeconds = 0.0;
    for (final candidate in candidates) {
      final result = await _wavRepair.repair(candidate.file.path);
      if (result != null && result.duration > Duration.zero) {
        attached.add(candidate);
        attachedSeconds += result.duration.inMilliseconds / 1000.0;
      } else {
        try {
          await candidate.file.delete();
        } catch (_) {}
      }
    }
    if (attached.isEmpty && declared.length == listed.length) return;

    await repo.continueFrom(
      session.id,
      _inRecordingOrder(
        declared,
        attached,
        (path) => SegmentPaths.indexInName(path, session.id),
      ),
      current.totalDurationSeconds + attachedSeconds - doubledSeconds,
    );
  }

  Future<double> _secondsOf(String path) async {
    final result = await _wavRepair.repair(path);
    return result == null ? 0 : result.duration.inMilliseconds / 1000.0;
  }

  List<String> _inRecordingOrder(
    List<String> declared,
    List<_OrphanedFile> attached,
    int? Function(String path) ownIndex,
  ) {
    final pending = [...attached]..sort((a, b) => a.index.compareTo(b.index));
    final ordered = <String>[];
    for (final path in declared) {
      final index = ownIndex(path);
      while (index != null &&
          pending.isNotEmpty &&
          pending.first.index < index) {
        ordered.add(pending.removeAt(0).file.path);
      }
      ordered.add(path);
    }
    return [...ordered, ...pending.map((o) => o.file.path)];
  }

  Future<List<FileSystemEntity>> _list() async {
    try {
      return await Directory(await _documentsPath()).list().toList();
    } catch (_) {
      return const <FileSystemEntity>[];
    }
  }
}

class _OrphanedFile {
  const _OrphanedFile(this.file, this.index);
  final File file;
  final int index;
}
