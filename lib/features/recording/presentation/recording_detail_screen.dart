// ignore_for_file: only_kit_pieces
import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';

import '../../../../core/l10n/content_l10n.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/auth/auth_notifier.dart';
import '../../../core/platform/file_ops.dart' as file_ops;
import '../../../core/router/navigation.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_question.dart';
import '../../../shared/widgets/brush_sign.dart';
import '../../../shared/widgets/error_notice.dart';
import '../../../shared/widgets/quick_notice.dart';
import '../../auth/data/providers/role_provider.dart';
import '../../genre/presentation/notifiers/genre_notifier.dart';
import '../../project/presentation/notifiers/stats_notifier.dart';
import '../../storyteller/domain/entities/storyteller.dart';
import '../../storyteller/presentation/widgets/storyteller_picker.dart';
import '../../sync/presentation/notifiers/sync_notifier.dart';
import '../data/pick_audio_files.dart';
import '../data/services/audio_exporter.dart';
import '../domain/entities/local_recording_entity.dart';
import '../domain/entities/local_recording_entity_classification.dart';
import '../domain/entities/pending_metadata_field.dart';
import '../domain/entities/register.dart';
import '../domain/entities/review_pendency.dart';
import '../domain/recording_edit_policy.dart';
import '../domain/recording_row_state.dart';
import 'notifiers/recording_detail_notifier.dart';
import 'notifiers/recording_detail_state.dart';
import 'notifiers/recording_session_notifier.dart';
import 'notifiers/recordings_list_notifier.dart';
import 'notifiers/replace_audio_outcome.dart';
import 'notifiers/storyteller_names_provider.dart';
import 'widgets/classify_recording_dialog.dart';
import 'widgets/complete_ficha_steps.dart';
import 'widgets/edit_recording_details_sheet.dart';
import 'widgets/finish_recording_first.dart';
import 'widgets/move_category_dialog.dart';
import 'widgets/recording_action_menu.dart';
import 'widgets/recording_edit_buttons.dart';
import 'widgets/recording_file_details.dart';
import 'widgets/recording_needs_block.dart';
import 'widgets/recording_page_header.dart';
import 'widgets/recording_player_bar.dart';

class RecordingDetailScreen extends ConsumerStatefulWidget {
  const RecordingDetailScreen({super.key, required this.recordingId});

  final String recordingId;

  @override
  ConsumerState<RecordingDetailScreen> createState() =>
      _RecordingDetailScreenState();
}

class _RecordingDetailScreenState extends ConsumerState<RecordingDetailScreen> {
  bool _exporting = false;
  bool _replacing = false;

  RecordingDetailNotifier get _notifier =>
      ref.read(recordingDetailProvider(widget.recordingId).notifier);
  RecordingDetailState get _state =>
      ref.read(recordingDetailProvider(widget.recordingId));

  bool get _canEditRecording {
    final recording = _state.recording;
    if (recording == null) return false;
    return canEditRecording(
      user: ref.read(authNotifierProvider).currentUser,
      canManageProject: ref
          .read(roleNotifierProvider.notifier)
          .canManageProject(recording.projectId),
      recordingUserId: recording.userId,
    );
  }

  @override
  void initState() {
    super.initState();
    Future.microtask(_notifier.load);
  }

  Future<void> _onStorytellerChanged(Storyteller? storyteller) async {
    final recording = _state.recording;
    if (recording == null) return;
    final result = await _notifier.setStoryteller(recording, storyteller);
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    switch (result) {
      case RecordingMutationResult.forbidden:
        showQuickNotice(
          context,
          l10n.recording_updateNoPermission,
          tone: QuickNoticeTone.failed,
        );
      case RecordingMutationResult.savedLocallyOnly:
        _showSavedOnDeviceOnly();
      // Only a title edit can clash; elsewhere it reads as a plain failure.
      case RecordingMutationResult.failed ||
          RecordingMutationResult.titleConflict:
        showQuickNotice(
          context,
          l10n.recording_updateFailed,
          tone: QuickNoticeTone.failed,
        );
      case RecordingMutationResult.success:
        break;
    }
  }

  Future<void> _pickStoryteller() async {
    final recording = _state.recording;
    if (recording == null) return;
    final picked = await showStorytellerPickerSheet(
      context,
      projectId: recording.projectId,
      showAddNew: true,
      chosenId: recording.storytellerId,
    );
    if (picked == null) return;
    await _onStorytellerChanged(picked);
  }

  Future<void> _openEditDetails({bool forDescription = false}) async {
    final recording = _state.recording;
    if (recording == null) return;
    final tried = <PendingMetadataField>{};
    await showEditRecordingDetailsSheet(
      context,
      initialTitle: recording.title ?? '',
      initialDescription: recording.description ?? '',
      forDescription: forDescription,
      projectId: recording.projectId,
      initialStoryteller: _state.resolvedStoryteller,
      initialStorytellerId: recording.storytellerId,
      onSave: (details) => _notifier.saveDetails(
        recording,
        title: details.title,
        description: details.description,
        storyteller: details.storyteller,
        tried: tried,
      ),
    );
  }

  Future<void> _toggleCleaningStatus() async {
    final recording = _state.recording;
    if (recording == null) return;
    final marking = const {
      'none',
      'cleaned',
    }.contains(recording.cleaningStatus);
    final result = await _notifier.toggleCleaningStatus(recording);
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    if (marking &&
        (result == RecordingMutationResult.success ||
            result == RecordingMutationResult.savedLocallyOnly)) {
      return _offerUndoOfMark(l10n);
    }
    switch (result) {
      case RecordingMutationResult.forbidden:
        showQuickNotice(
          context,
          l10n.recording_updateNoPermission,
          tone: QuickNoticeTone.failed,
        );
      case RecordingMutationResult.savedLocallyOnly:
        _showSavedOnDeviceOnly();
      // Only a title edit can clash; elsewhere it reads as a plain failure.
      case RecordingMutationResult.failed ||
          RecordingMutationResult.titleConflict:
        showQuickNotice(
          context,
          l10n.recording_cleaningStatusFailed,
          tone: QuickNoticeTone.failed,
        );
      case RecordingMutationResult.success:
        break;
    }
  }

  ProviderSubscription<RecordingDetailNotifier> Function() _recordingKeeper() {
    final container = ProviderScope.containerOf(context, listen: false);
    final recording = recordingDetailProvider(widget.recordingId).notifier;
    return () => container.listen(recording, (_, _) {});
  }

  void _offerUndoOfMark(AppLocalizations l10n) {
    final notice = quickNoticeOf(context);
    final keepAlive = _recordingKeeper();
    final shown = keepAlive();
    Future<void> undo() async {
      final undoing = keepAlive();
      try {
        final result = await undoing.read().undoCleaningMark();
        if (result != RecordingMutationResult.success &&
            result != RecordingMutationResult.savedLocallyOnly) {
          notice.show(
            l10n.recording_cleaningStatusFailed,
            tone: QuickNoticeTone.failed,
          );
        }
      } finally {
        undoing.close();
      }
    }

    notice.show(
      l10n.recording_markedForCleaning,
      action: QuickNoticeAction.undo(() => unawaited(undo())),
      onGone: shown.close,
    );
  }

  /// The edit is on this device and the metadata outbox will resend it on
  /// reconnect (ENG-403), so the message says to expect that. Under ENG-399 it
  /// asked the user to redo the edit online, which is now wasted work: every
  /// mutation that reports `savedLocallyOnly` has a server copy to owe, and
  /// marks the fields it touched as pending in the same breath.
  ///
  /// The one mutation that can report it without queuing is `moveCategory` on a
  /// recording the server has never seen — it asks the server without checking
  /// for a `serverId` first. The promise still holds there: that recording is
  /// in the upload queue, and its genre and subcategory ride along on the
  /// create call. (Reporting it as pending at all is an ENG-399 quirk, not a
  /// lost edit.)
  void _showSavedOnDeviceOnly() {
    showQuickNotice(
      context,
      AppLocalizations.of(context).recording_savedOnDeviceOnly,
      sign: Sign.device,
    );
  }

  Future<void> _deleteRecording() async {
    final recording = _state.recording;
    if (recording == null) return;

    final colors = AppColors.of(context);
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAppDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.recording_deleteTitle),
        content: Text(l10n.recording_deleteMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.common_cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: colors.error),
            child: Text(l10n.common_delete),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final result = await ref
        .read(recordingsListNotifierProvider.notifier)
        .deleteRecording(recording);
    if (!mounted) return;
    switch (result) {
      case DeleteRecordingResult.forbidden:
        showQuickNotice(
          context,
          l10n.recording_deleteNoPermission,
          tone: QuickNoticeTone.failed,
        );
        return;
      case DeleteRecordingResult.failed:
        showQuickNotice(
          context,
          l10n.recording_deleteFailed,
          tone: QuickNoticeTone.failed,
        );
        return;
      case DeleteRecordingResult.ok:
        break;
    }

    if (ref.read(syncNotifierProvider).isOnline) {
      unawaited(
        ref
            .read(statsNotifierProvider.notifier)
            .fetchGenreStats(recording.projectId),
      );
    }

    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/recordings');
    }
  }

  Future<bool> _ensureLocalFile(LocalRecordingEntity recording) async {
    if (kIsWeb) return false;

    if (await _hasLocalFile(recording)) return true;

    if (recording.gcsUrl == null || recording.gcsUrl!.isEmpty) return false;
    if (!mounted) return false;

    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final shouldDownload = await showAppDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.recording_downloadAudio),
        content: Text(l10n.recording_downloadAudioMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.common_cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: colors.accent),
            child: Text(l10n.common_download),
          ),
        ],
      ),
    );

    if (shouldDownload != true || !mounted) return false;

    unawaited(
      showAppDialog(
        context: context,
        isDismissible: false,
        builder: (context) => const PopScope(
          canPop: false,
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
    );

    try {
      await _notifier.downloadAndCache(recording);
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop();
        showErrorNotice(context, e);
      }
      return false;
    }

    if (mounted) Navigator.of(context).pop();
    return true;
  }

  Future<bool> _hasLocalFile(LocalRecordingEntity recording) async =>
      recording.localFilePath.isNotEmpty &&
      await file_ops.fileExists(recording.localFilePath);

  bool _announceDownload(LocalRecordingEntity recording) {
    final l10n = AppLocalizations.of(context);
    final url = recording.gcsUrl;
    if (url == null || url.isEmpty) {
      showQuickNotice(
        context,
        l10n.recording_audioNotAvailable,
        tone: QuickNoticeTone.failed,
      );
      return false;
    }
    if (!ref.read(isWebPlatformProvider) &&
        !ref.read(syncNotifierProvider).isOnline) {
      showQuickNotice(
        context,
        l10n.recording_downloadNeedsInternet,
        tone: QuickNoticeTone.failed,
        sign: Sign.offline,
      );
      return false;
    }
    showQuickNotice(
      context,
      l10n.recording_downloadingAudio,
      sign: Sign.import,
    );
    return true;
  }

  Future<bool> _downloadToDevice(LocalRecordingEntity recording) async {
    if (!mounted || !_announceDownload(recording)) return false;
    final downloading = _recordingKeeper()();
    try {
      await downloading.read().downloadAndCache(recording);
    } catch (e) {
      if (mounted) showErrorNotice(context, e);
      return false;
    } finally {
      downloading.close();
    }
    return true;
  }

  Rect? _shareAnchorRect() {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    final offset = box.localToGlobal(Offset.zero);
    return offset & box.size;
  }

  Future<double> _probeDuration(String filePath) async {
    final player = AudioPlayer();
    try {
      final duration = await player.setFilePath(filePath);
      if (duration != null) {
        return duration.inMilliseconds / 1000.0;
      }
    } catch (_) {
      return 0.0;
    } finally {
      await player.dispose();
    }
    return 0.0;
  }

  Future<void> _handleTrim() async {
    if (refusedWhileRecording(context, ref)) return;
    final recording = _state.recording;
    if (recording == null) return;

    if (kIsWeb && recording.serverId != null) {
      if (!mounted) return;
      unawaited(
        openScreen<void>(
          context,
          ref,
          '/recording/${recording.serverId ?? recording.id}/trim',
        ),
      );
      return;
    }

    final hasLocalFile = await _ensureLocalFile(recording);
    if (!hasLocalFile) {
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        showQuickNotice(
          context,
          l10n.recording_audioNotAvailable,
          tone: QuickNoticeTone.failed,
        );
      }
      return;
    }

    if (!mounted) return;
    final result = await openScreen<bool>(
      context,
      ref,
      '/recording/${widget.recordingId}/trim',
    );
    if (result == true) {
      if (mounted) {
        if (context.canPop()) {
          context.pop(true);
        } else {
          context.go('/recordings');
        }
      }
    }
  }

  Future<void> _handleExportAudio() async {
    if (_exporting) return;
    _exporting = true;
    try {
      await _exportAudio();
    } finally {
      _exporting = false;
    }
  }

  Future<void> _exportAudio() async {
    final recording = _state.recording;
    if (recording == null) return;

    final l10n = AppLocalizations.of(context);
    final suggestedName =
        '${(recording.title ?? 'recording').trim().isEmpty ? 'recording' : recording.title!.trim()}'
        '.${recording.format}';

    if (kIsWeb) {
      if (!_announceDownload(recording)) return;
      try {
        final tempPath = await _notifier.downloadForExport(recording);
        final result = await AudioExporter.shareAudio(
          localFilePath: tempPath,
          suggestedName: suggestedName,
          sharePositionOrigin: _shareAnchorRect(),
        );
        // The download key carries a timestamp, so on web every export used to
        // leave a whole extra copy behind. That died with the tab before the
        // bytes became durable (ENG-421); now it would never be collected.
        await file_ops.deleteFile(tempPath);
        if (!result.success && mounted) {
          // O motivo de AudioExporter é técnico/inglês (já registrado em log);
          // mapeá-lo dispararia ramos de import (ex.: "file not found"), então
          // ao usuário mostramos só a mensagem localizada de share.
          showErrorNotice(
            context,
            '',
            template: (_) => l10n.recording_exportShareFailed,
          );
        }
      } catch (e) {
        if (mounted) showErrorNotice(context, e);
      }
      return;
    }

    if (!await _hasLocalFile(recording) &&
        !await _downloadToDevice(recording)) {
      return;
    }
    if (!mounted) return;

    final fresh = _state.recording;
    if (fresh == null) return;
    final result = await AudioExporter.shareAudio(
      localFilePath: fresh.localFilePath,
      suggestedName: suggestedName,
      sharePositionOrigin: _shareAnchorRect(),
    );
    if (!result.success && mounted) {
      showErrorNotice(
        context,
        '',
        template: (_) => l10n.recording_exportShareFailed,
      );
    }
  }

  Future<void> _handleReplaceAudio() async {
    if (_replacing) return;
    _replacing = true;
    try {
      await _replaceAudio();
    } finally {
      _replacing = false;
    }
  }

  Future<bool> _askReplaceForGood() async {
    final l10n = AppLocalizations.of(context);
    final yes = await showAppQuestion<bool>(
      context: context,
      title: l10n.recording_replaceForGoodTitle,
      message: l10n.recording_replaceForGoodMessage,
      actionsBuilder: (ctx) => [
        AppButton(
          label: l10n.common_cancel,
          tone: HandCutButtonTone.quiet,
          size: HandCutButtonSize.small,
          onPressed: () => Navigator.of(ctx).pop(false),
        ),
        AppButton(
          label: l10n.recording_replaceForGoodConfirm,
          tone: HandCutButtonTone.danger,
          size: HandCutButtonSize.small,
          onPressed: () => Navigator.of(ctx).pop(true),
        ),
      ],
    );
    return yes ?? false;
  }

  Future<void> _replaceAudio() async {
    final recording = _state.recording;
    if (recording == null) return;
    final l10n = AppLocalizations.of(context);
    final notice = quickNoticeOf(context);
    final keepAlive = _recordingKeeper();
    final forGood = await _notifier.replaceCannotBeUndone(recording.id);
    if (!mounted || forGood && !await _askReplaceForGood()) return;

    final FilePickerResult? picked;
    try {
      picked = await pickAudioFilesFromDevice(allowMultiple: false);
    } on PlatformException {
      notice.show(l10n.recording_replaceFailed, tone: QuickNoticeTone.failed);
      return;
    }
    final file = picked?.files.firstOrNull;
    final path = file?.path;
    if (file == null || path == null) return;

    final replacing = keepAlive();
    final ReplaceAudioOutcome outcome;
    try {
      outcome = await replacing.read().replaceAudio(
        recording,
        sourcePath: path,
        fileName: file.name,
        durationOf: () => _probeDuration(path),
        confirmForGood: () async =>
            forGood || mounted && await _askReplaceForGood(),
      );
    } finally {
      replacing.close();
    }
    switch (outcome) {
      case AudioReplaced(trashedPath: null):
        notice.show(l10n.recording_replaceSuccess);
      case final AudioReplaced replaced:
        _offerUndoOfReplace(notice, l10n, keepAlive, replaced);
      case AudioRefused(reason: AudioRefusal.otherFormat):
        notice.show(
          l10n.recording_replaceFormatMismatch(recording.format.toUpperCase()),
          tone: QuickNoticeTone.failed,
        );
      case AudioRefused(reason: AudioRefusal.unreadable):
        notice.show(
          l10n.recording_replaceInvalidAudio,
          tone: QuickNoticeTone.failed,
        );
      case AudioRefused(reason: AudioRefusal.failed):
        notice.show(l10n.recording_replaceFailed, tone: QuickNoticeTone.failed);
      case AudioRefused(reason: AudioRefusal.declined):
        break;
    }
  }

  void _offerUndoOfReplace(
    QuickNotice notice,
    AppLocalizations l10n,
    ProviderSubscription<RecordingDetailNotifier> Function() keepAlive,
    AudioReplaced replaced,
  ) {
    final shown = keepAlive();
    Future<void> undo() async {
      final undoing = keepAlive();
      try {
        if (!await undoing.read().undoReplaceAudio(replaced)) {
          notice.show(l10n.common_undoFailed, tone: QuickNoticeTone.failed);
        }
      } finally {
        undoing.close();
      }
    }

    notice.show(
      l10n.recording_replaceSuccess,
      action: QuickNoticeAction.undo(() => unawaited(undo())),
      onGone: shown.close,
    );
  }

  Future<void> _moveCategory() async {
    final recording = _state.recording;
    if (recording == null) return;

    final result = await showAppDialog<MoveCategoryResult>(
      context: context,
      builder: (context) => MoveCategoryDialog(
        currentGenreId: recording.genreId,
        currentSubcategoryId: recording.subcategoryId,
        currentPrimaryRegisterId: recording.registerId,
        currentSecondaryGenreId: recording.secondaryGenreId,
        currentSecondarySubcategoryId: recording.secondarySubcategoryId,
        currentSecondaryRegisterId: recording.secondaryRegisterId,
      ),
    );

    if (result == null) return;

    final outcome = await _notifier.moveCategory(recording, result);
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    switch (outcome) {
      case RecordingMutationResult.forbidden:
        showQuickNotice(
          context,
          l10n.recording_moveNoPermission,
          tone: QuickNoticeTone.failed,
        );
      case RecordingMutationResult.savedLocallyOnly:
        _showSavedOnDeviceOnly();
      // Only a title edit can clash; elsewhere it reads as a plain failure.
      case RecordingMutationResult.failed ||
          RecordingMutationResult.titleConflict:
        showQuickNotice(
          context,
          l10n.recording_updateFailed,
          tone: QuickNoticeTone.failed,
        );
      case RecordingMutationResult.success:
        showQuickNotice(context, l10n.recording_movedSuccess);
    }
  }

  Future<void> _classifyRecording() async {
    final recording = _state.recording;
    if (recording == null) return;

    final result = await showAppDialog<ClassifyResult>(
      context: context,
      builder: (context) => const ClassifyRecordingDialog(),
    );

    if (result == null) return;

    final outcome = await _notifier.classify(recording, result);
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    switch (outcome) {
      case RecordingMutationResult.forbidden:
        showQuickNotice(
          context,
          l10n.recording_moveNoPermission,
          tone: QuickNoticeTone.failed,
        );
      case RecordingMutationResult.savedLocallyOnly:
        _showSavedOnDeviceOnly();
      // Only a title edit can clash; elsewhere it reads as a plain failure.
      case RecordingMutationResult.failed ||
          RecordingMutationResult.titleConflict:
        showQuickNotice(
          context,
          l10n.recording_updateFailed,
          tone: QuickNoticeTone.failed,
        );
      case RecordingMutationResult.success:
        showQuickNotice(context, l10n.classify_success);
    }
  }

  Future<void> _clearSecondaryClassification() async {
    final recording = _state.recording;
    if (recording == null) return;
    final outcome = await _notifier.saveSecondary(recording, null);
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    switch (outcome) {
      case RecordingMutationResult.forbidden:
        showQuickNotice(
          context,
          l10n.recording_moveNoPermission,
          tone: QuickNoticeTone.failed,
        );
      case RecordingMutationResult.savedLocallyOnly:
        _showSavedOnDeviceOnly();
      // Only a title edit can clash; elsewhere it reads as a plain failure.
      case RecordingMutationResult.failed ||
          RecordingMutationResult.titleConflict:
        showQuickNotice(
          context,
          l10n.recording_updateFailed,
          tone: QuickNoticeTone.failed,
        );
      case RecordingMutationResult.success:
        showQuickNotice(context, l10n.recording_secondaryRemoved);
    }
  }

  Future<void> _retryUpload() async {
    final recording = _state.recording;
    if (recording == null) return;
    await ref.read(syncNotifierProvider.notifier).resetAndRetry(recording.id);
    await _notifier.load();
  }

  Future<void> _onNeed(RecordingNeedAction action) => switch (action) {
    RecordingNeedAction.rename ||
    RecordingNeedAction.editAgain => _openEditDetails(),
    RecordingNeedAction.writeDescription => _openEditDetails(
      forDescription: true,
    ),
    RecordingNeedAction.retry => _retryUpload(),
    RecordingNeedAction.delete => _deleteRecording(),
    RecordingNeedAction.removeSecondary => _clearSecondaryClassification(),
  };

  Future<void> _openCompleteFichaSheet() async {
    final recording = _state.recording;
    if (recording == null) return;
    final missing = whatIsMissing(recording);
    if (missing.contains(MissingDetail.genre) ||
        missing.contains(MissingDetail.register)) {
      final saves = <Future<RecordingMutationResult>>[];
      await showCompleteFichaSteps(
        context,
        recording: recording,
        storyteller: storytellerNameOf(
          recording,
          resolved: _state.resolvedStoryteller,
          names: ref.read(storytellerNamesProvider).valueOrNull,
        ),
        onAnswer: (answer) {
          final save = switch (_state.recording) {
            final now? => _notifier.classify(now, answer),
            null => Future.value(RecordingMutationResult.failed),
          };
          saves.add(save);
          return save;
        },
      );
      final outcomes = await Future.wait(saves);
      if (outcomes.contains(RecordingMutationResult.savedLocallyOnly) &&
          mounted) {
        _showSavedOnDeviceOnly();
      }
      return;
    }
    if (missing.contains(MissingDetail.storyteller)) return _pickStoryteller();
    if (missing.contains(MissingDetail.description)) return _openEditDetails();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(recordingDetailProvider(widget.recordingId));

    final l10n = AppLocalizations.of(context);

    if (state.isLoading) {
      return Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: () => popOrGo(context, '/recordings')),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final recording = state.recording;
    if (recording == null) {
      return Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: () => popOrGo(context, '/recordings')),
        ),
        body: Center(child: Text(l10n.recording_notFound)),
      );
    }

    final genreNotifier = ref.read(genreNotifierProvider.notifier);
    final rawGenreName = genreNotifier.getGenreName(recording.genreId);
    final rawSubcategoryName = recording.subcategoryId != null
        ? genreNotifier.getSubcategoryName(recording.subcategoryId!)
        : null;
    final rawRegisterName = getRegisterName(recording.registerId);

    final genreName = rawGenreName != null
        ? localizedGenreName(l10n, rawGenreName, id: recording.genreId)
        : null;
    final subcategoryName = rawSubcategoryName != null
        ? localizedSubcategoryName(
            l10n,
            rawSubcategoryName,
            id: recording.subcategoryId!,
          )
        : null;
    final registerName = rawRegisterName != null
        ? localizedRegisterName(l10n, rawRegisterName)
        : null;

    final isUnclassified = recording.isUnclassified;

    final secondaryGenreId = recording.secondaryGenreId;
    final secondarySubId = recording.secondarySubcategoryId;
    final secondaryGenre = secondaryGenreId == null
        ? null
        : genreNotifier.getGenreName(secondaryGenreId);
    final secondarySub = secondarySubId == null
        ? null
        : genreNotifier.getSubcategoryName(secondarySubId);
    final secondaryRegister = getRegisterName(recording.secondaryRegisterId);
    final secondaryLine = [
      if (secondaryGenre != null)
        localizedGenreName(l10n, secondaryGenre, id: secondaryGenreId!),
      if (secondarySub != null)
        localizedSubcategoryName(l10n, secondarySub, id: secondarySubId!),
      if (secondaryRegister != null)
        localizedRegisterName(l10n, secondaryRegister),
    ].join(' · ');

    final menuButton = RecordingActionMenu(
      canEdit: _canEditRecording,
      canReplace: !ref.watch(isWebPlatformProvider),
      isFlaggedForCleaning:
          recording.cleaningStatus != 'none' &&
          recording.cleaningStatus != 'cleaned',
      onClassify: isUnclassified ? _classifyRecording : _moveCategory,
      onDownload: _handleExportAudio,
      onReplace: _handleReplaceAudio,
      onToggleCleaning: _toggleCleaningStatus,
      onDelete: _deleteRecording,
    );

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            16,
            6,
            16,
            24 + MediaQuery.paddingOf(context).bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 18,
            children: [
              RecordingPageHeader(
                recording: recording,
                resolvedStoryteller: state.resolvedStoryteller,
                genreName: genreName,
                subcategoryName: subcategoryName,
                registerName: registerName,
                secondaryLine: isUnclassified || secondaryLine.isEmpty
                    ? null
                    : secondaryLine,
                onBack: () => popOrGo(context, '/recordings'),
                menu: menuButton,
              ),
              RecordingPlayerBar(recording: recording),
              RecordingEditButtons(
                onEditAudio: _canEditRecording ? _handleTrim : null,
                onEditDetails: _canEditRecording ? _openEditDetails : null,
              ),
              if (RecordingNeedsBlock.showsFor(recording))
                RecordingNeedsBlock(
                  recording: recording,
                  canEdit: _canEditRecording,
                  onAction: _onNeed,
                  onCompleteFicha: _openCompleteFichaSheet,
                ),
              RecordingFileDetails(recording: recording),
            ],
          ),
        ),
      ),
    );
  }
}
