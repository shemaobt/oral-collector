import 'dart:async';

import 'package:cross_file/cross_file.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:logging/logging.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../core/auth/auth_notifier.dart';
import '../../../core/database/app_database.dart';
import '../../../core/platform/file_ops.dart' as file_ops;
import '../../../core/platform/file_source.dart';
import '../../../core/platform/web_file_picker.dart' as web_picker;
import '../../../core/router/navigation.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_disc.dart';
import '../../../shared/widgets/app_shell.dart';
import '../../../shared/widgets/app_tile.dart';
import '../../../shared/widgets/brush_sign.dart';
import '../../../shared/widgets/quick_notice.dart';
import '../../../shared/widgets/screen_header.dart';
import '../../../shared/widgets/still_rows.dart';
import '../../../shared/widgets/wide_page_sides.dart';
import '../../genre/presentation/notifiers/genre_notifier.dart';
import '../../project/presentation/notifiers/project_notifier.dart';
import '../../sync/presentation/notifiers/sync_notifier.dart';
import '../data/pick_audio_files.dart';
import '../data/providers.dart';
import '../data/repositories/local_recording_repository.dart';
import '../data/services/direct_recording_uploader.dart';
import '../data/supported_audio_formats.dart';
import '../domain/entities/classification.dart';
import 'file_import_entry.dart';
import 'file_import_rejection.dart';
import 'file_import_validation.dart';
import 'import_save_runner.dart';
import 'notifiers/imported_together_provider.dart';
import 'notifiers/recording_session_notifier.dart' show isWebPlatformProvider;
import 'notifiers/recordings_list_notifier.dart';
import 'widgets/import_drop_zone.dart';
import 'widgets/web_import_choice_windows.dart';
import 'widgets/web_import_drop.dart';
import 'widgets/web_import_entry.dart';
import 'widgets/web_import_list.dart';

const double _wideTop = 38;

class FileImportScreen extends ConsumerStatefulWidget {
  const FileImportScreen({super.key, this.initialFiles});

  final List<XFile>? initialFiles;

  @override
  ConsumerState<FileImportScreen> createState() => _FileImportScreenState();
}

class _Candidate {
  _Candidate({required this.source});
  final FileSource source;
  String get name => source.name;
  int get size => source.length;
}

class _FileImportScreenState extends ConsumerState<FileImportScreen> {
  static final _log = Logger('FileImportScreen');

  final List<FileImportEntry> _entries = [];
  bool _isAnalyzing = false;
  bool _isSaving = false;
  int _percent = 0;
  int _readingCount = 0;
  bool _picking = false;

  final Set<String> _errorEntryIds = {};
  final Set<String> _completedEntryIds = {};
  final Set<String> _failedEntryIds = {};
  String? _sendingEntryId;
  ({QuickNotice notice, String sentence})? _notSent;
  static const _sendNoticeKey = 'webImportSend';
  final Map<String, String> _recordingIds = {};
  final Map<String, GlobalKey> _errorKeys = {};
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    final dropped = widget.initialFiles?.length ?? 0;
    _isAnalyzing = dropped > 0;
    _readingCount = dropped;
    Future.microtask(() {
      if (!mounted) return;
      if (ref.read(syncNotifierProvider).isOnline) {
        ref.read(genreNotifierProvider.notifier).fetchGenres();
      }
      final initial = widget.initialFiles;
      if (initial != null && initial.isNotEmpty) {
        _handleDrop(initial);
      }
    });
  }

  bool get _onWeb => ref.read(isWebPlatformProvider);

  @override
  void dispose() {
    if (_notSent != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _dropRetry());
    }
    for (final e in _entries) {
      e.dispose();
    }
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    if (_picking) return;
    _picking = true;
    try {
      final candidates = <_Candidate>[];
      final unread = <RejectedFile>[];

      if (_onWeb) {
        final sources = await web_picker.pickAudioFiles(
          allowedExtensions: kSupportedAudioExtensions.toList(),
          multiple: true,
        );
        for (final s in sources) {
          candidates.add(_Candidate(source: s));
        }
      } else {
        final result = await pickAudioFilesFromDevice(allowMultiple: true);
        if (result == null || result.files.isEmpty) return;
        for (final f in result.files) {
          final path = f.path;
          if (path == null) {
            unread.add(_unread(f.name));
            continue;
          }
          candidates.add(
            _Candidate(
              source: FileSource.fromPath(path, name: f.name, length: f.size),
            ),
          );
        }
      }

      await _analyzeCandidates(candidates, unread);
    } catch (e, st) {
      _log.severe('_pickFile failed', e, st);
      _showOpenFailed(_pickFile);
    } finally {
      _picking = false;
    }
  }

  Future<void> _handleDrop(List<XFile> files) async {
    if (!mounted || files.isEmpty || _picking) return;
    _picking = true;
    setState(() => _isAnalyzing = true);
    try {
      final candidates = <_Candidate>[];
      final unread = <RejectedFile>[];
      for (final f in files) {
        try {
          final source = await FileSource.fromXFile(f);
          candidates.add(_Candidate(source: source));
        } on Exception catch (e, st) {
          _log.warning('cannot read ${f.name}', e, st);
          unread.add(_unread(f.name));
        }
      }
      await _analyzeCandidates(candidates, unread);
    } catch (e, st) {
      _log.severe('_handleDrop failed', e, st);
      _showOpenFailed(() => _handleDrop(files));
    } finally {
      _picking = false;
    }
  }

  void _showOpenFailed(Future<void> Function() retry) {
    if (!mounted) return;
    setState(() => _isAnalyzing = false);
    final l10n = AppLocalizations.of(context);
    showQuickNotice(
      context,
      l10n.import_pickFailed,
      tone: QuickNoticeTone.failed,
      action: QuickNoticeAction(l10n.common_retry, () {
        if (mounted) unawaited(retry());
      }),
    );
  }

  RejectedFile _unread(String name) =>
      RejectedFile(name: name, reason: RejectionReason.missingBytes);

  Future<void> _analyzeCandidates(
    List<_Candidate> candidates,
    List<RejectedFile> unread,
  ) async {
    if (!mounted || (candidates.isEmpty && unread.isEmpty)) return;
    setState(() {
      _isAnalyzing = true;
      _readingCount = candidates.length;
    });

    final newEntries = <FileImportEntry>[];
    final rejected = [...unread];
    final probe = ref.read(audioProbeProvider);
    final compress = ref.read(compressToM4aProvider);

    for (var i = 0; i < candidates.length && mounted; i++) {
      final c = candidates[i];
      final ext = p.extension(c.name).replaceFirst('.', '').toLowerCase();

      if (ext.isEmpty || !kSupportedAudioExtensions.contains(ext)) {
        c.source.dispose();
        rejected.add(
          RejectedFile(
            name: c.name,
            reason: RejectionReason.unsupportedExtension,
          ),
        );
        continue;
      }
      if (c.size <= 0) {
        c.source.dispose();
        rejected.add(
          RejectedFile(name: c.name, reason: RejectionReason.emptyFile),
        );
        continue;
      }
      if (isImportFileTooLarge(c.size)) {
        c.source.dispose();
        rejected.add(
          RejectedFile(name: c.name, reason: RejectionReason.tooLarge),
        );
        continue;
      }

      final mime = kSupportedAudioMimeTypes[ext] ?? 'audio/mpeg';
      final probeResult = await probe.probeFromSource(
        source: c.source,
        extension: ext,
        mime: mime,
      );

      var duration = probeResult.hasDuration
          ? probeResult.durationSeconds
          : null;
      final path = c.source.filePath;
      if (duration == null && ext == 'wav' && path != null) {
        duration = await probe.durationOnceConverted(
          path,
          compress: compress,
          workDir: (await getTemporaryDirectory()).path,
        );
      }

      if (duration == null) {
        _log.info(
          'Import rejected ${c.name} (.$ext, ${c.size}B): '
          '${probeResult.diagnostic ?? "no diagnostic"}',
        );
        final reason = probeResult.codec != null && !probeResult.playable
            ? RejectionReason.unsupportedCodec
            : RejectionReason.unreadableContainer;
        c.source.dispose();
        rejected.add(RejectedFile(name: c.name, reason: reason));
        continue;
      }

      final syntheticPath =
          c.source.filePath ??
          'web_import_${DateTime.now().microsecondsSinceEpoch}_${i}_${c.name}';

      final entry = FileImportEntry(
        id: '${DateTime.now().microsecondsSinceEpoch}_$i',
        path: syntheticPath,
        fileName: c.name,
        sizeBytes: c.size,
        format: ext,
        durationSeconds: duration,
        source: c.source,
      );
      entry.descriptionController.addListener(
        () => _onDescriptionChanged(entry),
      );
      newEntries.add(entry);
    }

    if (!mounted) {
      for (final e in newEntries) {
        e.dispose();
      }
      for (final c in candidates) {
        c.source.dispose();
      }
      return;
    }

    setState(() {
      _entries.addAll(newEntries);
      _isAnalyzing = false;
    });
    _showRejections(rejected);
    if (!_onWeb && newEntries.isNotEmpty) await _save();
  }

  void _showRejections(List<RejectedFile> rejected) {
    final sentences = rejectionSentences(
      AppLocalizations.of(context),
      rejected,
      onWeb: ref.read(isWebPlatformProvider),
    );
    for (final sentence in sentences) {
      showQuickNotice(
        context,
        sentence,
        tone: QuickNoticeTone.failed,
        uncut: true,
      );
    }
  }

  bool _isEntryValid(FileImportEntry e) => isImportEntryValid(e);

  void _clearErrorIfResolved(FileImportEntry e) {
    if (!_errorEntryIds.contains(e.id)) return;
    if (_isEntryValid(e)) {
      _errorEntryIds.remove(e.id);
    }
  }

  /// Rebuilds so the inline description message re-evaluates while the user
  /// types, the way the confirmation step and the edit sheet already behave.
  void _onDescriptionChanged(FileImportEntry entry) {
    if (!_errorEntryIds.contains(entry.id)) return;
    setState(() => _clearErrorIfResolved(entry));
  }

  void _removeEntry(String id) {
    setState(() {
      final idx = _entries.indexWhere((x) => x.id == id);
      if (idx == -1) return;
      _entries[idx].dispose();
      _entries.removeAt(idx);
      _errorEntryIds.remove(id);
      _completedEntryIds.remove(id);
      _failedEntryIds.remove(id);
      _errorKeys.remove(id);
    });
    if (_entries.every((e) => _completedEntryIds.contains(e.id))) {
      _dropRetry();
    }
  }

  void _dropRetry() {
    if (_notSent case (:final notice, :final sentence)) {
      notice.show(sentence, tone: QuickNoticeTone.failed, key: _sendNoticeKey);
    }
    _notSent = null;
  }

  String get _projectId =>
      ref.read(projectNotifierProvider).activeProject?.id ?? '';

  Future<void> _pickFor(FileImportEntry entry, ImportField field) async {
    switch (field) {
      case ImportField.genre:
        final chosen = await showImportGenreWindow(context, (
          genreId: entry.genreId,
          subcategoryId: entry.subcategoryId,
        ));
        if (chosen == null || !mounted) return;
        setState(() {
          entry.genreId = chosen.genreId;
          entry.subcategoryId = chosen.subcategoryId;
        });
      case ImportField.speech:
        final chosen = await showImportSpeechWindow(context, (
          registerId: entry.registerId,
        ));
        if (chosen == null || !mounted) return;
        setState(() => entry.registerId = chosen.registerId);
      case ImportField.storyteller:
        final chosen = await showImportStorytellerWindow(
          context,
          projectId: _projectId,
          chosenId: entry.storytellerId,
        );
        if (chosen == null || !mounted) return;
        setState(() => entry.storyteller = chosen.storyteller);
    }
  }

  Future<void> _pickForAll() async {
    final genre = await showImportGenreWindow(context, (
      genreId: null,
      subcategoryId: null,
    ));
    if (genre == null || !mounted) return;
    final teller = await showImportStorytellerWindow(
      context,
      projectId: _projectId,
    );
    if (teller == null || !mounted) return;
    setState(() {
      for (final entry in _entries) {
        if (_completedEntryIds.contains(entry.id)) continue;
        entry.genreId = genre.genreId;
        entry.subcategoryId = genre.subcategoryId;
        entry.storyteller = teller.storyteller;
      }
    });
  }

  Future<void> _onSavePressed() async {
    final invalid = _entries.where((e) => !_isEntryValid(e)).toList();
    if (invalid.isNotEmpty) {
      setState(() {
        _errorEntryIds
          ..clear()
          ..addAll(invalid.map((e) => e.id));
        for (final e in invalid) {
          _errorKeys.putIfAbsent(e.id, () => GlobalKey());
        }
      });

      WidgetsBinding.instance.addPostFrameCallback((_) {
        final firstKey = _errorKeys[invalid.first.id];
        final ctx = firstKey?.currentContext;
        if (ctx != null) {
          Scrollable.ensureVisible(
            ctx,
            duration: context.motion.base,
            alignment: 0.1,
            alignmentPolicy: ScrollPositionAlignmentPolicy.explicit,
          );
        }
      });

      if (mounted) {
        final l10n = AppLocalizations.of(context);
        showQuickNotice(
          context,
          l10n.import_undescribed(invalid.length),
          tone: QuickNoticeTone.failed,
        );
      }
      return;
    }

    if (_errorEntryIds.isNotEmpty) {
      setState(_errorEntryIds.clear);
    }
    await _save();
  }

  void _tellNotSent(
    QuickNotice notice,
    AppLocalizations l10n,
    List<FileImportEntry> entries,
  ) {
    final failed = entries.where((e) => _failedEntryIds.contains(e.id));
    final sentence = failed.length == 1
        ? l10n.import_notSentName(
            failed.single.fileName.replaceAll(RegExp(r'\.[^.]+$'), ''),
          )
        : l10n.import_notSentCount(failed.length);
    final here = mounted;
    _notSent = here ? (notice: notice, sentence: sentence) : null;
    notice.show(
      sentence,
      tone: QuickNoticeTone.failed,
      key: _sendNoticeKey,
      action: here
          ? QuickNoticeAction(l10n.common_retry, () => unawaited(_retrySend()))
          : null,
    );
  }

  Future<void> _retrySend() async {
    if (mounted) await _onSavePressed();
  }

  Future<void> _save() async {
    if (_entries.isEmpty) return;
    await _saveRun()();
  }

  void _setSaving(bool saving) {
    _isSaving = saving;
    _showProgress(0);
  }

  void _showProgress(int sent, [int total = 0]) {
    if (!mounted) return;
    setState(() => _percent = total > 0 ? sent * 100 ~/ total : 0);
  }

  Future<void> Function() _saveRun() {
    final projectId = _projectId;
    final currentUserId = ref.read(authNotifierProvider).currentUser?.id;
    final repo = ref.read(localRecordingRepositoryProvider);
    final uploader = ref.read(directRecordingUploaderProvider);
    final compress = ref.read(compressToM4aProvider);
    final sync = ref.read(syncNotifierProvider.notifier);
    final recordings = ref.read(recordingsListNotifierProvider.notifier);
    final l10n = AppLocalizations.of(context);
    final notice = quickNoticeOf(context);
    final router = GoRouter.of(context);
    final onWeb = ref.read(isWebPlatformProvider);
    final entries = _entries.toList();
    final together = ref.read(importedTogetherProvider.notifier);

    late final Future<void> Function() run;
    run = () async {
      if (_isSaving) return;
      _notSent = null;
      final sentBefore = _completedEntryIds.length;
      _setSaving(true);
      try {
        await runImportSave(
          entries,
          _completedEntryIds,
          (entry) {
            _sendingEntryId = entry.id;
            _failedEntryIds.remove(entry.id);
            _showProgress(0);
            return _saveEntry(
              entry,
              projectId: projectId,
              currentUserId: currentUserId,
              repo: repo,
              uploader: uploader,
              compress: compress,
              onWeb: onWeb,
              onDetailsNotSaved: () => notice.show(
                l10n.recording_updateFailed,
                tone: QuickNoticeTone.failed,
                uncut: true,
              ),
            );
          },
          onProgress: (_) => _showProgress(0),
          onRefused: onWeb
              ? (entry, e, st) {
                  _log.severe('import refused ${entry.fileName}', e, st);
                  _failedEntryIds.add(entry.id);
                  _showProgress(0);
                }
              : null,
        );
      } catch (e, st) {
        _log.severe('import save failed', e, st);
        final failed = entries.firstWhere(
          (entry) => entry.id == _sendingEntryId,
        );
        _failedEntryIds.add(failed.id);
        _setSaving(false);
        if (onWeb) {
          _tellNotSent(notice, l10n, entries);
          return;
        }
        notice.show(
          l10n.import_writeFailed(failed.fileName),
          tone: QuickNoticeTone.failed,
          action: QuickNoticeAction(l10n.common_retry, () => unawaited(run())),
        );
        return;
      }

      unawaited(recordings.fetchRecordings());
      if (onWeb) {
        _setSaving(false);
        if (entries.any((e) => _failedEntryIds.contains(e.id))) {
          _tellNotSent(notice, l10n, entries);
          return;
        }
        notice.show(
          l10n.import_sentCount(_completedEntryIds.length - sentBefore),
          key: _sendNoticeKey,
          action: QuickNoticeAction(
            l10n.import_view,
            () => router.go('/recordings'),
          ),
        );
        return;
      }
      unawaited(sync.processQueue());
      if (entries.length > 1) {
        together.update(
          (batches) => [
            ...batches,
            [for (final entry in entries) _recordingIds[entry.id]!],
          ],
        );
      }
      final firstId = _recordingIds[entries.first.id];
      notice.show(
        l10n.import_importedCount(entries.length),
        action: QuickNoticeAction(
          l10n.recording_completeFicha,
          () => router.push('/recording/$firstId?open=ficha'),
        ),
      );
      if (mounted) popOrGo(context, '/recordings');
    };
    return run;
  }

  Future<void> _saveEntry(
    FileImportEntry entry, {
    required String projectId,
    required String? currentUserId,
    required LocalRecordingRepository repo,
    required DirectRecordingUploader uploader,
    required Future<bool> Function(String input, String output) compress,
    required bool onWeb,
    required void Function() onDetailsNotSaved,
  }) async {
    String savedFilePath = entry.path;
    int fileSizeBytes = entry.sizeBytes;
    String format = entry.format;

    if (onWeb) {
      final source = entry.source;
      if (source == null || source.length <= 0) {
        throw Exception('Import "${entry.fileName}" has no source');
      }

      final title = entry.fileName.replaceAll(RegExp(r'\.[^.]+$'), '');
      final description = entry.descriptionController.text.trim();

      await uploader.upload(
        source: source,
        onDetailsNotSaved: onDetailsNotSaved,
        meta: DirectUploadMetadata(
          projectId: projectId,
          genreId: entry.genreId ?? kUnclassifiedGenreId,
          subcategoryId:
              entry.subcategoryId != null && entry.subcategoryId!.isNotEmpty
              ? entry.subcategoryId!
              : kUnclassifiedSubcategoryId,
          registerId: entry.registerId,
          storytellerId: entry.storytellerId,
          userId: currentUserId,
          title: title,
          description: description.isEmpty ? null : description,
          durationSeconds: entry.durationSeconds,
          fileSizeBytes: source.length,
          format: format,
          recordedAt: entry.recordedAt,
        ),
        onProgress: _showProgress,
      );
      return;
    }

    final appDir = await getApplicationDocumentsDirectory();
    final recordingsPath = '${appDir.path}/recordings';
    if (!await file_ops.dirExists(recordingsPath)) {
      await file_ops.createDir(recordingsPath);
    }
    final destFileName =
        '${DateTime.now().millisecondsSinceEpoch}_${entry.fileName}';
    final destPath = '$recordingsPath/$destFileName';
    await file_ops.copyFile(entry.path, destPath);
    savedFilePath = destPath;

    if (format == 'wav') {
      final m4aPath = destPath.replaceAll(
        RegExp(r'\.wav$', caseSensitive: false),
        '.m4a',
      );
      final success = await compress(destPath, m4aPath);
      if (success) {
        await file_ops.deleteFile(destPath);
        savedFilePath = m4aPath;
        format = 'm4a';
      }
    }

    fileSizeBytes = await file_ops.fileLength(savedFilePath);

    final id = '${DateTime.now().microsecondsSinceEpoch}_${entry.id}';
    final title = entry.fileName.replaceAll(RegExp(r'\.[^.]+$'), '');

    await repo.insertRecording(
      LocalRecordingsCompanion(
        id: Value(id),
        projectId: Value(projectId),
        genreId: const Value(kUnclassifiedGenreId),
        subcategoryId: const Value(kUnclassifiedSubcategoryId),
        userId: currentUserId != null
            ? Value(currentUserId)
            : const Value.absent(),
        title: Value(title),
        durationSeconds: Value(entry.durationSeconds),
        fileSizeBytes: Value(fileSizeBytes),
        format: Value(format),
        localFilePath: Value(savedFilePath),
        recordedAt: Value(DateTime.now()),
      ),
    );
    _recordingIds[entry.id] = id;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final wide = MediaQuery.sizeOf(context).width >= AppShell.wideBreakpoint;
    final header = ScreenHeader(
      title: l10n.import_title,
      onBack: () => popOrGo(context, '/recordings'),
    );

    return Scaffold(
      appBar: wide
          ? PreferredSize(
              preferredSize: Size.fromHeight(
                header.preferredSize.height + _wideTop,
              ),
              child: WidePageSides(
                start: SpacingScale.s20,
                end: SpacingScale.s20,
                builder: (context, start, end) => Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    start - SpacingScale.s20,
                    _wideTop,
                    end - SpacingScale.s20,
                    0,
                  ),
                  child: header,
                ),
              ),
            )
          : header,
      body: ImportDropZone(
        onFilesDropped: _handleDrop,
        enabled: !_isSaving && !_isAnalyzing,
        hoverLabel: l10n.import_dropHint,
        child: wide
            ? Padding(
                padding: const EdgeInsets.only(top: SpacingScale.s24),
                child: _body(),
              )
            : _body(),
      ),
    );
  }

  Widget _body() {
    if (!_onWeb || _isAnalyzing) return _buildPickingState();
    if (_entries.isEmpty) {
      return WidePageSides(
        start: SpacingScale.s20,
        end: SpacingScale.s20,
        builder: (context, start, end) => SingleChildScrollView(
          padding: EdgeInsetsDirectional.fromSTEB(start, 0, end, 40),
          child: SizedBox(
            width: double.infinity,
            child: WebImportDrop(onChoose: _pickFile),
          ),
        ),
      );
    }
    return WebImportList(
      entries: _entries,
      genres: ref.watch(genreNotifierProvider).genres,
      errorEntryIds: _errorEntryIds,
      sentEntryIds: _completedEntryIds,
      failedEntryIds: _failedEntryIds,
      sendingEntryId: _sendingEntryId,
      errorKeys: _errorKeys,
      scrollController: _scrollController,
      onRemove: _removeEntry,
      onPick: _pickFor,
      onPickForAll: _pickForAll,
      onChoose: _pickFile,
      onSend: _onSavePressed,
      sending: _isSaving,
      percent: _percent,
    );
  }

  Widget _buildPickingState() {
    final l10n = AppLocalizations.of(context);
    final reading = _isAnalyzing || _isSaving;
    return WidePageSides(
      start: SpacingScale.s12,
      end: SpacingScale.s12,
      builder: (context, start, end) => Padding(
        padding: EdgeInsetsDirectional.fromSTEB(start, 0, end, 90),
        child: Center(
          child: SingleChildScrollView(
            child: reading
                ? AppTile(
                    padding: const EdgeInsets.all(18),
                    child: Semantics(
                      image: true,
                      label: l10n.import_readingLabel,
                      excludeSemantics: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l10n.import_reading(_readingCount),
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  fontSize: 15,
                                  color: AppColors.of(context).foreground,
                                ),
                          ),
                          const SizedBox(height: SpacingScale.s16),
                          StillRows(count: _readingCount),
                        ],
                      ),
                    ),
                  )
                : _ImportIntro(onChoose: _pickFile),
          ),
        ),
      ),
    );
  }
}

class _ImportIntro extends StatelessWidget {
  const _ImportIntro({required this.onChoose});

  final VoidCallback onChoose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = AppColors.of(context).secondary;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const AppDisc(
          size: DiscSize.empty,
          tone: DiscTone.onCard,
          child: BrushSign(Sign.file),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            l10n.import_introTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          l10n.import_introNote,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontSize: 15,
            color: muted,
          ),
        ),
        const SizedBox(height: 22),
        SizedBox(
          width: double.infinity,
          child: AppButton(
            label: l10n.import_chooseFiles,
            sign: Sign.folder,
            onPressed: onChoose,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          l10n.import_formatsLine,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(color: muted),
        ),
      ],
    );
  }
}
