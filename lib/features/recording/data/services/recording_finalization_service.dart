import 'dart:async';
import 'dart:io';

import 'package:logging/logging.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../../core/observability/error_reporter.dart';
import '../../../../core/platform/ffmpeg_ops.dart' as ffmpeg_ops;
import '../../../../core/platform/file_ops.dart' as file_ops;
import '../../presentation/notifiers/recording_session_state.dart';
import 'recording_concat_service.dart';
import 'wav_concat.dart';

typedef CompressFn = Future<bool> Function(String src, String dst);
typedef DocumentsDirFn = Future<Directory> Function();
typedef DeleteFn = Future<void> Function(String path);

class FinishedJoinFailed implements Exception {
  const FinishedJoinFailed(this.sessionId);

  final String sessionId;

  @override
  String toString() => 'FinishedJoinFailed($sessionId)';
}

class FinalizationOutcome {
  const FinalizationOutcome({required this.result, this.degraded = false});

  final RecordingResult result;
  final bool degraded;
}

class RecordingFinalizationService {
  static final _log = Logger('RecordingFinalizationService');

  RecordingFinalizationService({
    required RecordingConcatService concat,
    CompressFn? compressFn,
    DocumentsDirFn? documentsDirFn,
    DeleteFn? deleteFn,
    ErrorReporter reporter = const NoopErrorReporter(),
  }) : _concat = concat,
       _compressFn = compressFn ?? ffmpeg_ops.compressToM4a,
       _documentsDirFn = documentsDirFn ?? getApplicationDocumentsDirectory,
       _deleteFn = deleteFn ?? file_ops.deleteFile,
       _reporter = reporter;

  final RecordingConcatService _concat;
  final CompressFn _compressFn;
  final DocumentsDirFn _documentsDirFn;
  final DeleteFn _deleteFn;
  final ErrorReporter _reporter;

  Future<FinalizationOutcome?> finalize({
    required String sessionId,
    required List<String> segmentPaths,
    required Duration totalDuration,
    void Function(FinalizationStage stage)? onStage,
    bool deleteSources = true,
    String? finishedHead,
  }) async {
    if (segmentPaths.isEmpty) return null;

    onStage?.call(FinalizationStage.finalizing);

    final dir = await _documentsDirFn();
    if (finishedHead != null) {
      return _joinToFinished(
        dir: dir.path,
        sessionId: sessionId,
        head: finishedHead,
        pieces: [
          for (final path in segmentPaths)
            if (p.basename(path) != p.basename(finishedHead)) path,
        ],
        totalDuration: totalDuration,
        deleteSources: deleteSources,
        onStage: onStage,
      );
    }
    String sourcePath;
    var degraded = false;
    // sourcePath is a concat temp we created, not an original recording.
    var derived = false;

    if (segmentPaths.length == 1) {
      sourcePath = segmentPaths.first;
    } else {
      onStage?.call(FinalizationStage.combiningSegments);
      final firstIsWav = segmentPaths.first.toLowerCase().endsWith('.wav');
      final concatExt = firstIsWav ? 'wav' : 'm4a';
      final concatPath = '${dir.path}/concat_$sessionId.$concatExt';

      final combined = await _combine(
        segmentPaths,
        concatPath,
        wav: firstIsWav,
      );
      final concatResult = combined.path;
      degraded = combined.degraded;

      if (concatResult != null) {
        sourcePath = concatResult;
        derived = true;
        if (deleteSources) {
          for (final p in segmentPaths) {
            unawaited(_deleteFileSafe(p));
          }
        }
      } else {
        sourcePath = segmentPaths.first;
        degraded = true;
      }
    }

    final isWav = sourcePath.toLowerCase().endsWith('.wav');
    if (isWav) {
      onStage?.call(FinalizationStage.compressingAudio);
      final m4aPath = '${dir.path}/recording_$sessionId.m4a';
      if (await _compress(sourcePath, m4aPath)) {
        // Delete sourcePath when the caller wants the sources gone, or when it
        // is a concat temp we created (never an original recording, so safe to
        // reclaim even while keeping sources).
        if (deleteSources || derived) {
          unawaited(_deleteFileSafe(sourcePath));
        }
        return FinalizationOutcome(
          result: RecordingResult(
            filePath: m4aPath,
            durationSeconds: totalDuration.inMilliseconds / 1000.0,
            sessionId: sessionId,
          ),
          degraded: degraded,
        );
      }
      return FinalizationOutcome(
        result: RecordingResult(
          filePath: sourcePath,
          durationSeconds: totalDuration.inMilliseconds / 1000.0,
          format: 'wav',
          sessionId: sessionId,
        ),
        degraded: true,
      );
    }

    return FinalizationOutcome(
      result: RecordingResult(
        filePath: sourcePath,
        durationSeconds: totalDuration.inMilliseconds / 1000.0,
        sessionId: sessionId,
      ),
      degraded: degraded,
    );
  }

  Future<FinalizationOutcome> _joinToFinished({
    required String dir,
    required String sessionId,
    required String head,
    required List<String> pieces,
    required Duration totalDuration,
    required bool deleteSources,
    void Function(FinalizationStage stage)? onStage,
  }) async {
    final headIsWav = _isWav(head);
    if (pieces.isEmpty) return _outcome(head, sessionId, totalDuration);
    onStage?.call(FinalizationStage.combiningSegments);
    final name = '${sessionId}_${DateTime.now().millisecondsSinceEpoch}';
    final combined = '$dir/concat_$name.wav';
    final tail = '$dir/tail_$name.m4a';
    final m4a = '$dir/recording_$name.m4a';
    String? joined;
    try {
      final wav = (await _combine(
        headIsWav ? [head, ...pieces] : pieces,
        combined,
        wav: true,
      )).path;
      if (wav == null) throw FinishedJoinFailed(sessionId);
      onStage?.call(FinalizationStage.compressingAudio);
      if (headIsWav) {
        joined = await _compress(wav, m4a) ? m4a : wav;
      } else {
        if (!await _compress(wav, tail)) throw FinishedJoinFailed(sessionId);
        final copied = await _concat.concatSegments(
          segmentPaths: [head, tail],
          outputPath: m4a,
        );
        if (copied == null) throw FinishedJoinFailed(sessionId);
        joined = copied;
      }
      if (deleteSources) {
        for (final piece in pieces) {
          unawaited(_deleteFileSafe(piece));
        }
      }
      return _outcome(joined, sessionId, totalDuration);
    } finally {
      for (final temp in {combined, tail, m4a}..remove(joined)) {
        await _deleteFileSafe(temp);
      }
    }
  }

  Future<({String? path, bool degraded})> _combine(
    List<String> paths,
    String outputPath, {
    required bool wav,
  }) async {
    try {
      final copied = await _concat.concatSegments(
        segmentPaths: paths,
        outputPath: outputPath,
      );
      if (copied != null) return (path: copied, degraded: false);
    } catch (e, st) {
      _log.severe('concat failed', e, st);
    }
    if (wav) {
      try {
        if (await concatWavFilesInDart(
          segments: paths,
          outputPath: outputPath,
        )) {
          return (path: outputPath, degraded: true);
        }
      } catch (e, st) {
        _log.severe('pure-dart WAV concat failed', e, st);
      }
    }
    return (path: null, degraded: true);
  }

  Future<bool> _compress(String src, String dst) async {
    try {
      return await _compressFn(src, dst);
    } catch (e, st) {
      _log.severe('compress failed', e, st);
      return false;
    }
  }

  static bool _isWav(String path) => path.toLowerCase().endsWith('.wav');

  static FinalizationOutcome _outcome(
    String path,
    String sessionId,
    Duration totalDuration,
  ) => FinalizationOutcome(
    result: RecordingResult(
      filePath: path,
      durationSeconds: totalDuration.inMilliseconds / 1000.0,
      format: _isWav(path) ? 'wav' : 'm4a',
      sessionId: sessionId,
    ),
    degraded: _isWav(path),
  );

  Future<void> _deleteFileSafe(String path) async {
    // Best-effort cleanup stays fire-and-forget, but a real failure (permission,
    // I/O) must not vanish silently. file_ops tolerates a missing file, so
    // anything thrown here is a genuine failure worth surfacing.
    try {
      await _deleteFn(path);
    } catch (e, st) {
      _reporter.reportError(e, st);
    }
  }
}
