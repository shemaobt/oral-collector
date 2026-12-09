import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_exception.dart' as errors;
import '../../../../core/platform/file_source.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/error_notice.dart';
import '../../../../shared/widgets/leaving_row.dart';
import '../../../../shared/widgets/needs_you_block.dart';
import '../../../../shared/widgets/quick_notice.dart';
import '../../data/providers.dart';
import '../../data/services/recovery_coordinator.dart';
import '../../data/services/stopped_web_send.dart';
import '../../data/supported_audio_formats.dart';
import '../../domain/entities/local_recording_entity.dart';
import '../notifiers/interrupted_sessions_notifier.dart';
import '../notifiers/recording_session_notifier.dart';
import '../notifiers/recordings_list_notifier.dart';
import '../notifiers/stopped_web_sends_provider.dart';
import 'stopped_web_send_row.dart';

class PendingWebUploadsBanner extends ConsumerStatefulWidget {
  const PendingWebUploadsBanner({super.key, this.padding = EdgeInsets.zero});

  final EdgeInsetsGeometry padding;

  @override
  ConsumerState<PendingWebUploadsBanner> createState() =>
      _PendingWebUploadsBannerState();
}

class _PendingWebUploadsBannerState
    extends ConsumerState<PendingWebUploadsBanner> {
  final Map<String, bool> _stored = {};
  final Map<String, LocalRecordingEntity> _continuing = {};
  final Map<String, int?> _percent = {};
  final Map<String, LocalRecordingEntity> _leaving = {};

  @override
  void initState() {
    super.initState();
    ref.listenManual(
      stoppedWebSendsProvider,
      (_, sends) => unawaited(_checkStored(sends)),
      fireImmediately: true,
    );
  }

  Future<void> _checkStored(List<LocalRecordingEntity> sends) async {
    for (final send in sends) {
      if (_stored.containsKey(send.id)) continue;
      final stored = await _hasStoredAudio(send);
      if (!mounted) return;
      setState(() => _stored[send.id] = stored);
    }
  }

  Future<bool> _hasStoredAudio(LocalRecordingEntity row) async {
    final key = row.localFilePath;
    if (key.isEmpty) return false;
    return ref.read(fileExistsProvider)(key);
  }

  /// The audio this row points at, or null when there is none to point at.
  ///
  /// Null is the ordinary answer, not a failure: rows written before the
  /// address was recorded carry an invented name that addresses nothing, a web
  /// import never had bytes in storage to begin with, and a recording older
  /// than a day may have been collected by the startup sweep. All of them mean
  /// the same thing here — ask the person for the file.
  Future<FileSource?> _storedAudio(LocalRecordingEntity row) async {
    final read = ref.read(readFileBytesProvider);
    if (!await _hasStoredAudio(row)) return null;
    final key = row.localFilePath;
    final bytes = await read(key);
    if (bytes.isEmpty) return null;
    return FileSource.fromBytes(
      bytes,
      name: key,
      mimeType: audioMimeTypeOf(row.format),
      // Carried through so an upload that is cut short again writes a row that
      // still leads back to these bytes (ENG-427).
      storageKey: key,
    );
  }

  Future<void> _continue(LocalRecordingEntity row) async {
    final l10n = AppLocalizations.of(context);
    final busy = ref.read(webSendsBusyProvider.notifier)..hold(row.id);
    final rows = ref.read(localRecordingRepositoryProvider);
    final pick = ref.read(audioFilePickerProvider);
    final service = ref.read(resumableUploadServiceProvider);
    final uploader = ref.read(directRecordingUploaderProvider);
    final deleteFile = ref.read(deleteFileProvider);
    final list = ref.read(recordingsListNotifierProvider.notifier);
    final coordinator = ref.read(recoveryCoordinatorProvider);
    setState(() => _continuing[row.id] = row);
    var gone = false;
    try {
      final ext = row.format;
      var source = await _storedAudio(row);
      if (source == null) {
        source = await pick(allowedExtensions: [ext]);
        if (source == null) {
          return;
        }
        if (source.length != row.fileSizeBytes) {
          if (mounted) {
            showQuickNotice(
              context,
              l10n.recording_resumeSizeMismatch,
              tone: QuickNoticeTone.failed,
            );
          }
          source.dispose();
          return;
        }
      }

      final serverId = row.serverId;
      if (serverId == null) {
        await rows.deleteRecording(row.id);
        gone = true;
        source.dispose();
        await coordinator.refresh();
        return;
      }

      final result = await service.uploadFromSource(
        recordingId: row.id,
        serverId: serverId,
        source: source,
        format: ext,
        onProgress: (sent, total) {
          if (!mounted || total <= 0) return;
          setState(() => _percent[row.id] = sent * 100 ~/ total);
        },
      );

      if (!result.success) {
        if (mounted) {
          showQuickNotice(
            context,
            l10n.recording_continueFailed,
            tone: QuickNoticeTone.failed,
          );
        }
        return;
      }

      await uploader.confirm(serverId, crc32c: result.clientCrc32c);
      await ref
          .read(interruptedSessionsNotifierProvider.notifier)
          .settleSendOf(row.localFilePath);
      final storageKey = source.storageKey;
      if (storageKey != null) {
        await deleteFile(storageKey);
      }
      await rows.deleteRecording(row.id);
      gone = true;
      unawaited(list.fetchRecordings());
    } on Exception catch (e) {
      if (mounted) {
        switch (e) {
          case errors.NetworkException() ||
              errors.TimeoutException() ||
              TimeoutException() ||
              errors.UnauthorizedException() ||
              errors.ForbiddenException():
            showErrorNotice(context, e);
          default:
            showQuickNotice(
              context,
              l10n.recording_continueFailed,
              tone: QuickNoticeTone.failed,
            );
        }
      }
    } finally {
      if (!gone) busy.release(row.id);
      if (mounted) {
        setState(() {
          _continuing.remove(row.id);
          _percent.remove(row.id);
        });
      }
    }
  }

  Future<void> _discard(LocalRecordingEntity row) async {
    final l10n = AppLocalizations.of(context);
    final notice = quickNoticeOf(context);
    final busy = ref.read(webSendsBusyProvider.notifier)..hold(row.id);
    final leaving = ref.read(webSendsLeavingProvider.notifier)..add(row.id);
    final api = ref.read(recordingApiRepositoryProvider);
    final rows = ref.read(localRecordingRepositoryProvider);
    final deleteFile = ref.read(deleteFileProvider);
    final sessions = ref.read(recordingSessionRepositoryProvider);
    final list = ref.read(recordingsListNotifierProvider.notifier);
    final coordinator = ref.read(recoveryCoordinatorProvider);
    final interrupted = ref.read(interruptedSessionsNotifierProvider.notifier);
    setState(() => _leaving[row.id] = row);
    var givenBack = false;
    final key = row.localFilePath;
    final keptIds = [
      if (key.isNotEmpty)
        for (final kept in await sessions.findKeptByAudio(key)) kept.id,
    ];
    for (final id in keptIds) {
      await interrupted.putInTrash(id);
    }

    Future<void> forget() async {
      var gone = false;
      try {
        final still = [
          for (final r in await rows.getPendingWebUploads())
            if (r.id == row.id) r,
        ];
        gone = await discardStoppedWebSends(api, rows, still);
        if (!gone) {
          for (final id in keptIds) {
            await interrupted.keepForLater(id);
          }
          notice.show(
            l10n.recording_deleteFailed,
            tone: QuickNoticeTone.failed,
          );
        } else {
          unawaited(list.fetchRecordings());
          unawaited(coordinator.refresh());
          final kept = await sessions.getLiveAudioAnchors();
          if (key.isNotEmpty && !kept.contains(key)) await deleteFile(key);
        }
      } finally {
        if (!gone) busy.release(row.id);
        leaving.remove(row.id);
        if (mounted) setState(() => _leaving.remove(row.id));
      }
    }

    notice.show(
      l10n.saveForm_discarded,
      sign: Sign.trash,
      action: QuickNoticeAction.undo(() {
        givenBack = true;
        for (final id in keptIds) {
          unawaited(interrupted.giveBack(id));
        }
        busy.release(row.id);
        leaving.remove(row.id);
        if (mounted) setState(() => _leaving.remove(row.id));
      }),
      onGone: () {
        if (!givenBack) unawaited(forget());
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final sends = ref.watch(stoppedWebSendsProvider);
    final shown = {
      for (final send in sends)
        if (_stored.containsKey(send.id)) send.id: send,
      ..._continuing,
      ..._leaving,
    }.values.toList()..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    if (!ref.watch(isWebPlatformProvider) || shown.isEmpty) {
      return const SizedBox.shrink();
    }
    final block = NeedsYouBlock(
      title: AppLocalizations.of(context).sendState_needsYou,
      children: [
        for (final send in shown)
          LeavingRow(
            key: ValueKey(send.id),
            gone: _leaving.containsKey(send.id),
            child: StoppedWebSendRow(
              send: send,
              hasStoredAudio: _stored[send.id] ?? false,
              sendingPercent: _percent[send.id],
              onContinue: _continuing.containsKey(send.id)
                  ? null
                  : () => _continue(send),
              onDiscard: () => unawaited(_discard(send)),
            ),
          ),
      ],
    );
    return LeavingRow(
      gone: shown.every((s) => _leaving.containsKey(s.id)),
      child: Padding(padding: widget.padding, child: block),
    );
  }
}
