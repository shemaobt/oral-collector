import 'dart:async';
import 'dart:io';

import 'package:background_downloader/background_downloader.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:logging/logging.dart';
import 'package:path/path.dart' as p;

class UploadResult {
  final int statusCode;
  final String? responseBody;
  final String? errorReason;
  final bool cancelled;
  final bool lostConnection;
  final Map<String, String> responseHeaders;

  const UploadResult({
    required this.statusCode,
    this.responseBody,
    this.errorReason,
    this.cancelled = false,
    this.lostConnection = false,
    this.responseHeaders = const {},
  });
}

abstract class UploadDownloader {
  Future<UploadResult> putChunk({
    required String taskId,
    required String url,
    required String filePath,
    required int offset,
    required int end,
    required Map<String, String> headers,
  });

  Future<void> cancel(String taskId);

  Future<void> cancelAll();

  /// Re-arms the uploader after a [cancelAll]. The coordinator calls this
  /// when the recording mutex releases. Implementations without sticky
  /// cancel state can return immediately.
  Future<void> resumeAfterCancel();
}

UploadDownloader defaultUploadDownloader({http.Client? httpClient}) {
  // iOS uploads via background_downloader (URLSession background) so they keep
  // running while the app is minimized and are cancelled by iOS when the user
  // swipes the app away. Android (and web/desktop) run in-process; on Android
  // the loop is kept alive while minimized by a foreground service and dies on
  // swipe (stopWithTask). Both resume from the saved GCS offset on next launch.
  if (!kIsWeb && Platform.isIOS) {
    return const BackgroundDownloaderUploader();
  }
  return HttpInlineUploader(httpClient ?? http.Client());
}

/// In-process HTTP chunk transport. Used on Android so the upload loop dies
/// together with the Dart isolate when the user swipes the app away, matching
/// the iOS behaviour (pause on close, resume from offset on next launch).
class HttpInlineUploader implements UploadDownloader {
  HttpInlineUploader(this._client);

  final http.Client _client;
  final Set<String> _cancelledTaskIds = {};
  bool _cancelAllPending = false;

  @override
  Future<UploadResult> putChunk({
    required String taskId,
    required String url,
    required String filePath,
    required int offset,
    required int end,
    required Map<String, String> headers,
  }) async {
    if (_cancelAllPending || _cancelledTaskIds.contains(taskId)) {
      return const UploadResult(statusCode: 0, cancelled: true);
    }

    final file = File(filePath);
    if (!await file.exists()) {
      return const UploadResult(statusCode: 0, errorReason: 'file_not_found');
    }

    final raf = await file.open();
    Uint8List bytes;
    try {
      await raf.setPosition(offset);
      bytes = await raf.read(end - offset);
    } finally {
      await raf.close();
    }

    if (_cancelAllPending || _cancelledTaskIds.contains(taskId)) {
      return const UploadResult(statusCode: 0, cancelled: true);
    }

    final request = http.Request('PUT', Uri.parse(url));
    headers.forEach((k, v) => request.headers[k] = v);
    request.bodyBytes = bytes;

    final timeout = Duration(
      seconds: 60 + (bytes.length ~/ (1024 * 1024)) * 10,
    );

    try {
      final response = await _client.send(request).timeout(timeout);
      final body = await response.stream.bytesToString();
      if (_cancelAllPending || _cancelledTaskIds.contains(taskId)) {
        _cancelledTaskIds.remove(taskId);
        return UploadResult(
          statusCode: response.statusCode,
          responseBody: body,
          responseHeaders: response.headers,
          cancelled: true,
        );
      }
      return UploadResult(
        statusCode: response.statusCode,
        responseBody: body,
        responseHeaders: response.headers,
      );
    } on TimeoutException {
      return const UploadResult(
        statusCode: 0,
        errorReason: 'timeout',
        lostConnection: true,
      );
    } on http.ClientException catch (e) {
      return UploadResult(
        statusCode: 0,
        errorReason: e.message,
        lostConnection: true,
      );
    } on SocketException catch (e) {
      return UploadResult(
        statusCode: 0,
        errorReason: e.message,
        lostConnection: true,
      );
    }
  }

  @override
  Future<void> cancel(String taskId) async {
    _cancelledTaskIds.add(taskId);
  }

  @override
  Future<void> cancelAll() async {
    _cancelAllPending = true;
  }

  @override
  Future<void> resumeAfterCancel() async {
    _cancelAllPending = false;
    _cancelledTaskIds.clear();
  }
}

class BackgroundDownloaderUploader implements UploadDownloader {
  const BackgroundDownloaderUploader();

  static final _log = Logger('BackgroundDownloaderUploader');

  @override
  Future<UploadResult> putChunk({
    required String taskId,
    required String url,
    required String filePath,
    required int offset,
    required int end,
    required Map<String, String> headers,
  }) async {
    final dir = p.dirname(filePath);
    final filename = p.basename(filePath);
    final task = UploadTask(
      taskId: taskId,
      url: url,
      baseDirectory: BaseDirectory.root,
      directory: dir.startsWith('/') ? dir.substring(1) : dir,
      filename: filename,
      httpRequestMethod: 'PUT',
      post: 'binary',
      // The `Range` header here is the `background_downloader` package's
      // slicing directive (it tells the native uploader which byte slice to
      // PUT) — NOT a GCS request header. GCS itself ignores `Range` on PUTs
      // and uses `Content-Range` (added by the caller). Removing this would
      // make every chunk upload the whole file from byte 0.
      headers: {...headers, 'Range': 'bytes=$offset-${end - 1}'},
      priority: 0,
      updates: Updates.statusAndProgress,
      retries: 0,
    );

    final result = await FileDownloader().upload(task);
    return uploadResultFromTaskStatus(
      status: result.status,
      responseStatusCode: result.responseStatusCode,
      responseBody: result.responseBody,
      responseHeaders: result.responseHeaders,
      exception: result.exception,
    );
  }

  /// Maps a [TaskStatusUpdate] outcome onto an [UploadResult]. Extracted so the
  /// status/header mapping is unit-testable without the `FileDownloader`
  /// singleton. The GCS `x-goog-hash` header (lowercased by the plugin) is
  /// forwarded via [UploadResult.responseHeaders] for CRC32C validation.
  @visibleForTesting
  static UploadResult uploadResultFromTaskStatus({
    required TaskStatus status,
    int? responseStatusCode,
    String? responseBody,
    Map<String, String>? responseHeaders,
    TaskException? exception,
  }) {
    final effectiveStatus = switch (status) {
      TaskStatus.complete => responseStatusCode ?? 200,
      _ when exception is TaskHttpException && exception.httpResponseCode > 0 =>
        exception.httpResponseCode,
      _ => responseStatusCode ?? 0,
    };
    switch (status) {
      case TaskStatus.complete:
        return UploadResult(
          statusCode: effectiveStatus,
          responseBody: responseBody,
          responseHeaders: responseHeaders ?? const {},
        );
      case TaskStatus.canceled:
        return UploadResult(
          statusCode: effectiveStatus,
          responseBody: responseBody,
          responseHeaders: responseHeaders ?? const {},
          cancelled: true,
        );
      case TaskStatus.failed:
      case TaskStatus.notFound:
      case TaskStatus.enqueued:
      case TaskStatus.running:
      case TaskStatus.waitingToRetry:
      case TaskStatus.paused:
        return UploadResult(
          statusCode: effectiveStatus,
          responseBody: responseBody,
          errorReason: exception?.description ?? status.name,
          lostConnection: exception is TaskConnectionException,
        );
    }
  }

  @override
  Future<void> cancel(String taskId) async {
    try {
      await FileDownloader().cancelTaskWithId(taskId);
    } on Exception catch (e) {
      // Most often the task already finished or was never enqueued — those are
      // benign. Log unexpected Exception subtypes so a misbehaving plugin
      // doesn't fail silently. Errors (TypeError, StateError) propagate.
      _log.warning('cancel($taskId) failed', e);
    }
  }

  @override
  Future<void> cancelAll() async {
    try {
      final tasks = await FileDownloader().allTasks();
      for (final task in tasks) {
        await FileDownloader().cancelTaskWithId(task.taskId);
      }
    } on Exception catch (e) {
      _log.warning('cancelAll failed', e);
    }
  }

  @override
  Future<void> resumeAfterCancel() async {
    // background_downloader holds no sticky cancel state — new UploadTasks
    // proceed regardless.
  }
}

bool fileIsReadable(String filePath) {
  try {
    final f = File(filePath);
    return f.existsSync();
  } on FileSystemException {
    return false;
  }
}
