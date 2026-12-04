// ignore_for_file: only_kit_pieces
import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';
import 'package:logging/logging.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/auth/auth_notifier.dart';
import '../../../../core/platform/file_ops.dart' as file_ops;
import '../../../../core/platform/file_source.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/utils/recording_description.dart';
import '../../../../shared/utils/recording_title.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/error_notice.dart';
import '../../../../shared/widgets/pressable.dart';
import '../../../../shared/widgets/quick_notice.dart';
import '../../../../shared/widgets/waveform_visualizer.dart';
import '../../../project/presentation/notifiers/project_notifier.dart';
import '../../../storyteller/domain/entities/storyteller.dart';
import '../../../storyteller/presentation/notifiers/project_storytellers_notifier.dart';
import '../../../storyteller/presentation/widgets/storyteller_picker.dart';
import '../../../sync/presentation/notifiers/sync_notifier.dart';
import '../../data/providers.dart';
import '../../data/services/audio_probe.dart';
import '../../data/services/confirmation_draft_store.dart';
import '../../data/services/direct_recording_uploader.dart';
import '../../domain/entities/classification.dart';
import '../../domain/entities/local_recording_entity.dart';
import '../../domain/entities/server_recording.dart';
import '../../domain/own_server_recording.dart';
import '../notifiers/interrupted_sessions_notifier.dart';
import '../notifiers/recording_session_notifier.dart';
import '../notifiers/recording_session_state.dart';
import 'leave_recording_dialog.dart';

/// Matches the 30 s `_apiTimeout` the upload paths use for their own API calls.
const _titleLookupTimeout = Duration(seconds: 30);

const _automaticTitleCreates = 3;

class ConfirmationStep extends ConsumerStatefulWidget {
  const ConfirmationStep({
    super.key,
    required this.result,
    required this.genreId,
    required this.subcategoryId,
    this.registerId,
    required this.genreName,
    required this.subcategoryName,
    this.registerName,
    required this.onReRecord,
    required this.onDiscard,
    required this.onKeepForLater,
    this.onSaved,
    this.showReRecord = true,
  });

  final RecordingResult result;
  final String genreId;
  final String? subcategoryId;
  final String? registerId;
  final String? genreName;
  final String? subcategoryName;
  final String? registerName;
  final VoidCallback onReRecord;
  final VoidCallback onDiscard;

  /// Runs after the recording has been parked for later: the audio and the
  /// draft both stay, so the host only has to leave the screen (ENG-518).
  final VoidCallback onKeepForLater;

  /// When set, runs instead of the default `go('/home')` after a successful
  /// save (crash-recovery uses it to mark the session recovered and route to
  /// the recordings list). When null, the normal new-recording flow applies.
  final VoidCallback? onSaved;

  /// Recovery has no segments to re-record, so the host hides the button.
  final bool showReRecord;

  @override
  ConsumerState<ConfirmationStep> createState() => _ConfirmationStepState();
}

class _ConfirmationStepState extends ConsumerState<ConfirmationStep>
    with WidgetsBindingObserver {
  static final _log = Logger('ConfirmationStep');

  final _descriptionController = TextEditingController();
  final _titleController = TextEditingController();
  AudioPlayer? _player;
  StreamSubscription<PlayerState>? _playerStateSub;
  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<Duration?>? _durationSub;
  String? _playerBlobUrl;
  bool _isPlaying = false;
  bool _isSaving = false;
  Duration _position = Duration.zero;
  Duration _totalDuration = Duration.zero;
  Storyteller? _selectedStoryteller;
  List<String?> _existingTitles = const [];
  bool _titleConflict = false;
  DateTime _startedAt = DateTime.now();
  DateTime? _recordedAt;
  DirectUploadMetadata? _lastWebCreate;
  String? _generatedTitle;
  String? _descriptionError;

  static const _draftStore = ConfirmationDraftStore();
  static const _draftWriteDelay = Duration(milliseconds: 400);
  Timer? _draftWriteTimer;
  String? _pendingStorytellerId;
  bool _titleTouched = false;
  bool _descriptionTouched = false;
  bool _draftDirty = false;
  bool _draftClosed = false;
  late final String? _draftOwnerId;

  // Captured in initState so dispose() can clear the marker without touching
  // `ref` — flutter_riverpod 2.x invalidates `ref` before State.dispose runs
  // and any ref.read() in dispose throws "Cannot use ref after disposed",
  // which would leave the provider dirty and trip AppShell's discard dialog
  // on the next tab tap.
  late final StateController<RecordingResult?> _pendingDecisionController;

  double get _progress {
    if (_totalDuration.inMilliseconds == 0) return 0.0;
    return (_position.inMilliseconds / _totalDuration.inMilliseconds).clamp(
      0.0,
      1.0,
    );
  }

  @override
  void initState() {
    super.initState();
    _pendingDecisionController = ref.read(
      pendingRecordingDecisionProvider.notifier,
    );
    _draftOwnerId = ref.read(authNotifierProvider).currentUser?.id;
    _descriptionController.addListener(_clearDescriptionError);
    WidgetsBinding.instance.addObserver(this);
    unawaited(_restoreDraft());
    _initPlayer();
    Future.microtask(_prefetchStorytellers);
    Future.microtask(_loadExistingTitles);
    // Defer until after the current build/layout pass: Riverpod forbids
    // mutating providers inside widget lifecycle callbacks, and initState
    // runs inside a build when this widget is mounted under a LayoutBuilder
    // (the Scaffold body in QuickRecordingScreen does exactly that).
    Future.microtask(() {
      if (!mounted) return;
      _pendingDecisionController.state = widget.result;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_titleController.text.isEmpty) _showGeneratedTitle();
  }

  void _showGeneratedTitle() {
    _generatedTitle = defaultRecordingTitle(
      locale: Localizations.localeOf(context).toString(),
      now: _startedAt,
      existing: _existingTitles,
    );
    _titleController.text = _generatedTitle!;
  }

  void _prefetchStorytellers() {
    if (!mounted) return;
    final projectId = ref.read(projectNotifierProvider).activeProject?.id;
    if (projectId == null || projectId.isEmpty) return;
    final state = ref.read(projectStorytellersNotifierProvider);
    if (state.projectId != projectId || state.storytellers.isEmpty) {
      ref.read(projectStorytellersNotifierProvider.notifier).fetch(projectId);
    }
  }

  /// The local half of the duplicate-title guard: the titles already stored on
  /// this device answer while the user types, and keep working offline where
  /// [_holderOnServer] cannot. Skipped on web, where the local mirror is
  /// written best-effort and may not hold the project's recordings.
  Future<void> _loadExistingTitles() async {
    if (!mounted) return;
    final startedAt = _loadStartedAt();
    final titles = await _loadDeviceTitles();
    final started = await startedAt;
    if (!mounted) return;
    setState(() {
      _startedAt = started ?? _startedAt;
      _existingTitles = titles;
      if (_titleController.text == _generatedTitle) _showGeneratedTitle();
      _titleConflict = _titleTakenLocally(_titleController.text);
    });
  }

  Future<DateTime?> _loadStartedAt() async {
    final sessionId = widget.result.sessionId;
    if (sessionId == null) return null;
    final session = await ref
        .read(recordingSessionRepositoryProvider)
        .getById(sessionId);
    return session?.startedAt;
  }

  Future<List<String?>> _loadDeviceTitles() async {
    final projectId = ref.read(projectNotifierProvider).activeProject?.id;
    if (kIsWeb || projectId == null || projectId.isEmpty) return const [];
    final recordings = await ref
        .read(localRecordingRepositoryProvider)
        .getAllRecordings(projectId);
    return recordings.map((r) => r.title).toList();
  }

  /// Judges the title the save would actually persist, not the raw text: `_save`
  /// stores `resolveRecordingTitle(...)`, so comparing the raw value lets
  /// `"Taken "` slip past the inline warning and collide once trimmed.
  bool _titleTakenLocally(String value) => isTitleTaken(
    _existingTitles,
    resolveRecordingTitle(value, now: _startedAt, existing: _existingTitles),
  );

  void _clearDescriptionError() {
    if (_descriptionError != null) {
      setState(() => _descriptionError = null);
    }
  }

  void _onTitleChanged(String value) {
    _titleTouched = true;
    _refreshTitleConflict(value);
    _scheduleDraftWrite();
  }

  void _refreshTitleConflict(String value) {
    final conflict = _titleTakenLocally(value);
    if (conflict != _titleConflict) {
      setState(() => _titleConflict = conflict);
    }
  }

  void _onDescriptionChanged(String value) {
    _descriptionTouched = true;
    _scheduleDraftWrite();
  }

  void _onStorytellerChanged(Storyteller? storyteller) {
    _pendingStorytellerId = null;
    setState(() => _selectedStoryteller = storyteller);
    _scheduleDraftWrite();
  }

  ConfirmationDraft get _currentDraft => ConfirmationDraft(
    title: _titleController.text == _generatedTitle
        ? ''
        : _titleController.text,
    description: _descriptionController.text,
    storytellerId: _selectedStoryteller?.id ?? _pendingStorytellerId,
  );

  /// Coalesces keystrokes: a long description would otherwise hit the store
  /// once per character. Every path that ends the screen — dispose, and the app
  /// going to the background — flushes whatever is still waiting, so the delay
  /// never decides whether the text survives.
  void _scheduleDraftWrite() {
    if (_draftClosed) return;
    _draftDirty = true;
    _draftWriteTimer?.cancel();
    _draftWriteTimer = Timer(_draftWriteDelay, _flushDraft);
  }

  void _flushDraft() {
    _draftWriteTimer?.cancel();
    _draftWriteTimer = null;
    if (_draftClosed || !_draftDirty) return;
    final owner = _draftOwnerId;
    if (owner == null) return;
    unawaited(_draftStore.write(owner, widget.result.filePath, _currentDraft));
  }

  void _releaseDecision() => _pendingDecisionController.update(
    (owner) => owner == widget.result ? null : owner,
  );

  /// The recording's fate is decided: the draft has no owner left.
  Future<void> _closeDraft() async {
    _releaseDecision();
    _draftWriteTimer?.cancel();
    _draftWriteTimer = null;
    _draftClosed = true;
    _draftDirty = false;
    final owner = _draftOwnerId;
    if (owner == null) return;
    await _draftStore.clear(owner, widget.result.filePath);
  }

  Future<void> _restoreDraft() async {
    final owner = _draftOwnerId;
    if (owner == null) return;
    final draft = await _draftStore.read(owner, widget.result.filePath);
    if (!mounted || draft == null) return;
    // A late read must never fight the person typing: whatever they already
    // touched wins, and what is restored puts the caret after the text rather
    // than at the start.
    if (!_titleTouched && draft.title.isNotEmpty) {
      _titleController.value = _valueWithCaretAtEnd(draft.title);
      _refreshTitleConflict(draft.title);
    }
    if (!_descriptionTouched && draft.description.isNotEmpty) {
      _descriptionController.value = _valueWithCaretAtEnd(draft.description);
    }
    if (_selectedStoryteller == null && draft.storytellerId != null) {
      _pendingStorytellerId = draft.storytellerId;
      _adoptPendingStoryteller(
        ref.read(projectStorytellersNotifierProvider).storytellers,
      );
    }
  }

  static TextEditingValue _valueWithCaretAtEnd(String text) => TextEditingValue(
    text: text,
    selection: TextSelection.collapsed(offset: text.length),
  );

  /// The storyteller list may still be in flight when the draft lands, so the
  /// id waits for it. A storyteller deleted between two openings simply never
  /// matches and the picker opens unselected — the save button stays disabled
  /// until one is chosen, which is the existing behaviour.
  void _adoptPendingStoryteller(List<Storyteller> storytellers) {
    final id = _pendingStorytellerId;
    if (id == null || _selectedStoryteller != null) return;
    final match = storytellers.where((s) => s.id == id).firstOrNull;
    if (match == null) return;
    _pendingStorytellerId = null;
    setState(() => _selectedStoryteller = match);
  }

  Future<void> _initPlayer() async {
    _player = AudioPlayer();
    _playerStateSub = _player!.playerStateStream.listen((playerState) {
      if (!mounted) return;
      final playing = playerState.playing;
      final completed =
          playerState.processingState == ProcessingState.completed;
      setState(() {
        _isPlaying = playing && !completed;
      });
      if (completed) {
        _player!.seek(Duration.zero);
        _player!.pause();
      }
    });
    _positionSub = _player!.positionStream.listen((pos) {
      if (!mounted) return;
      setState(() => _position = pos);
    });
    _durationSub = _player!.durationStream.listen((dur) {
      if (!mounted || dur == null) return;
      setState(() => _totalDuration = dur);
    });
    try {
      if (kIsWeb) {
        final bytes = await file_ops.readFileBytes(widget.result.filePath);
        if (bytes.isEmpty) {
          _log.warning('Recording file is empty at ${widget.result.filePath}');
          return;
        }
        final mime = _mimeForFormat(widget.result.format);
        _playerBlobUrl = createPlayableBlobUrl(bytes, mime);
        await _player!.setUrl(_playerBlobUrl!);
      } else {
        final fileSize = await file_ops.fileLength(widget.result.filePath);
        if (fileSize <= 0) {
          _log.warning(
            'Recording file is 0 bytes at ${widget.result.filePath} — '
            'microphone likely did not capture audio.',
          );
          return;
        }
        await _player!.setFilePath(widget.result.filePath);
      }
    } catch (e, st) {
      _log.warning('Player load failed', e, st);
    }
  }

  String _mimeForFormat(String format) {
    switch (format) {
      case 'webm':
        return 'audio/webm';
      case 'mp4':
      case 'm4a':
        return 'audio/mp4';
      case 'ogg':
        return 'audio/ogg';
      case 'mp3':
        return 'audio/mpeg';
      case 'wav':
        return 'audio/wav';
      default:
        return 'audio/mp4';
    }
  }

  /// Going to the background is the last moment the process is guaranteed to
  /// exist: flush before the system is free to kill it.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _flushDraft();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _flushDraft();
    _descriptionController.dispose();
    _titleController.dispose();
    _playerStateSub?.cancel();
    _positionSub?.cancel();
    _durationSub?.cancel();
    _player?.dispose();
    final url = _playerBlobUrl;
    if (url != null) {
      revokePlayableBlobUrl(url);
      _playerBlobUrl = null;
    }
    // Identity equality is intentional here: if a successor widget has already
    // replaced the provider with its own RecordingResult, the references will
    // differ even when the values look similar, and we leave that successor's
    // marker untouched. RecordingResult does not override `==`, so this is
    // the same as `identical(...)`.
    //
    // Defer the actual mutation: dispose() runs inside finalizeTree, and
    // Riverpod refuses to notify listeners during a build phase. The
    // controller object outlives the widget, so the microtask can use it
    // safely.
    final controller = _pendingDecisionController;
    final ownedResult = widget.result;
    Future.microtask(() {
      if (controller.state == ownedResult) {
        controller.state = null;
      }
    });
    super.dispose();
  }

  Future<void> _togglePlayback() async {
    if (_player == null) return;
    unawaited(HapticFeedback.lightImpact());
    if (_isPlaying) {
      await _player!.pause();
    } else {
      await _player!.play();
    }
  }

  void _seekTo(double fraction) {
    if (_totalDuration.inMilliseconds == 0) return;
    _player?.seek(
      Duration(
        milliseconds: (_totalDuration.inMilliseconds * fraction.clamp(0.0, 1.0))
            .round(),
      ),
    );
  }

  /// The backend deduplicates on (project_id, title), so a clash would silently
  /// overwrite the earlier recording. Best-effort by design: offline or on any
  /// API failure this answers null and the save proceeds untouched — losing a
  /// recording to a flaky lookup would be far worse than a late 409. The
  /// timeout is part of that: the save blocks on this answer, and the HTTP
  /// client only bounds the connect phase, so a connected-but-silent server
  /// would otherwise hold the spinner up forever.
  Future<ServerRecording?> _holderOnServer(
    String projectId,
    String title,
  ) async {
    if (projectId.isEmpty || !ref.read(syncNotifierProvider).isOnline) {
      return null;
    }
    try {
      final matches = await ref
          .read(recordingApiRepositoryProvider)
          .listRecordings(projectId, title: title, limit: 1)
          .timeout(_titleLookupTimeout);
      return matches.where((r) => r.title == title).firstOrNull;
    } catch (_) {
      return null;
    }
  }

  bool _isOwnFinished(ServerRecording holder) {
    final sent = _lastWebCreate;
    return sent != null &&
        isOwnFinishedRecording(
          holder,
          OwnRecordingClaim(
            projectId: sent.projectId,
            title: holder.title,
            userId: sent.userId,
            recordedAt: sent.recordedAt,
            fileSizeBytes: sent.fileSizeBytes,
          ),
        );
  }

  String _nextAutomaticTitle(String automatic, String refused) =>
      recordingTitleWithSeconds(
        automatic,
        refused == automatic ? _startedAt : DateTime.now(),
      );

  Future<({String title, String? ownId})?> _titleToSaveOrWarn(
    String projectId,
    String title,
    String? automatic,
  ) async {
    final sent = _lastWebCreate?.title;
    if (sent != null) {
      final copy = await _holderOnServer(projectId, sent);
      if (!mounted) return null;
      if (copy != null && _isOwnFinished(copy)) {
        return (title: sent, ownId: copy.id);
      }
    }
    var candidate = title;
    for (var lookups = 0; lookups < 2; lookups++) {
      final holder = await _holderOnServer(projectId, candidate);
      if (holder == null || !mounted) break;
      if (_isOwnFinished(holder)) return (title: candidate, ownId: holder.id);
      if (automatic == null) {
        _showDuplicateTitleMessage(candidate);
        return null;
      }
      candidate = _nextAutomaticTitle(automatic, candidate);
    }
    return (title: candidate, ownId: null);
  }

  void _showDuplicateTitleMessage(String title) {
    final l10n = AppLocalizations.of(context);
    showErrorNotice(
      context,
      '',
      template: (_) => l10n.recording_duplicateTitleMessage(title),
    );
  }

  Future<void> _save() async {
    if (_selectedStoryteller == null) return;
    final l10n = AppLocalizations.of(context);
    if (!isDescriptionSufficient(_descriptionController.text)) {
      setState(
        () => _descriptionError = l10n.recording_descriptionTooShort(
          minDescriptionGraphemes,
        ),
      );
      return;
    }
    setState(() => _isSaving = true);

    final localeTag = Localizations.localeOf(context).toString();
    final projectState = ref.read(projectNotifierProvider);
    final projectId = projectState.activeProject?.id ?? '';
    final currentUserId = ref.read(authNotifierProvider).currentUser?.id;
    final resolvedTitle = resolveRecordingTitle(
      _titleController.text,
      locale: localeTag,
      now: _startedAt,
      existing: _existingTitles,
    );
    final automatic = _automaticTitle(localeTag);

    final checked = await _titleToSaveOrWarn(
      projectId,
      resolvedTitle,
      automatic,
    );
    if (!mounted) return;
    if (checked == null) {
      setState(() => _isSaving = false);
      return;
    }

    if (ref.read(isWebPlatformProvider)) {
      await _saveWebDirect(
        projectId,
        currentUserId,
        checked,
        shownTitle: resolvedTitle,
        automatic: automatic,
      );
      return;
    }

    final repo = ref.read(localRecordingRepositoryProvider);
    final syncNotifier = ref.read(syncNotifierProvider.notifier);

    int fileSize = 0;
    try {
      fileSize = await file_ops.fileLength(widget.result.filePath);
    } catch (_) {}

    final id =
        '${DateTime.now().millisecondsSinceEpoch}_${widget.genreId.hashCode}';
    final recordedAt = _recordedAt ??= DateTime.now();

    try {
      await repo.saveRecording(
        LocalRecordingEntity(
          id: id,
          projectId: projectId,
          genreId: widget.genreId,
          storytellerId: _selectedStoryteller!.id,
          userId: currentUserId,
          title: checked.title,
          automaticTitle: automatic,
          description: _descriptionController.text.trim(),
          durationSeconds: widget.result.durationSeconds,
          fileSizeBytes: fileSize,
          format: widget.result.format,
          localFilePath: widget.result.filePath,
          recordedAt: recordedAt,
          subcategoryId: widget.subcategoryId,
          registerId: widget.registerId,
          uploadStatus: 'local',
          cleaningStatus: 'none',
          createdAt: recordedAt,
          retryCount: 0,
          uploadedBytes: 0,
        ),
      );

      await _closeDraft();

      unawaited(syncNotifier.processQueue());

      if (mounted) {
        unawaited(HapticFeedback.mediumImpact());
        showQuickNotice(context, l10n.recording_saved);
        if (widget.onSaved != null) {
          widget.onSaved!();
        } else {
          context.go('/home');
        }
      }
    } catch (e) {
      if (mounted) {
        showErrorNotice(context, e, template: l10n.recording_uploadFailed);
        setState(() => _isSaving = false);
      }
    }
  }

  String? _automaticTitle(String locale) {
    final text = _titleController.text;
    if (text != _generatedTitle && text.trim().isNotEmpty) return null;
    return defaultRecordingTitle(locale: locale, now: _startedAt);
  }

  Future<void> _saveWebDirect(
    String projectId,
    String? currentUserId,
    ({String title, String? ownId}) checked, {
    required String shownTitle,
    required String? automatic,
  }) async {
    final l10n = AppLocalizations.of(context);
    final uploader = ref.read(directRecordingUploaderProvider);
    final localRepo = ref.read(localRecordingRepositoryProvider);
    var sentTitle = checked.title;
    try {
      final bytes = await file_ops.readFileBytes(widget.result.filePath);
      if (bytes.isEmpty) {
        throw Exception('Recording has no bytes');
      }

      final subcategoryId =
          widget.subcategoryId != null && widget.subcategoryId!.isNotEmpty
          ? widget.subcategoryId!
          : 'unclassified';
      final description = _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim();
      final recordedAt = _recordedAt ??= DateTime.now();

      final source = FileSource.fromBytes(
        bytes,
        name: widget.result.filePath,
        storageKey: widget.result.filePath,
        mimeType: _mimeForFormat(widget.result.format),
      );

      var detailsSaved = true;
      var serverId = checked.ownId;
      for (var creates = 1; serverId == null; creates++) {
        final meta = _lastWebCreate = DirectUploadMetadata(
          projectId: projectId,
          genreId: widget.genreId,
          subcategoryId: subcategoryId,
          registerId: widget.registerId,
          storytellerId: _selectedStoryteller!.id,
          userId: currentUserId,
          title: sentTitle,
          description: description,
          durationSeconds: widget.result.durationSeconds,
          fileSizeBytes: bytes.length,
          format: widget.result.format,
          recordedAt: recordedAt,
        );
        try {
          serverId = await uploader.upload(
            source: source,
            meta: meta,
            onDetailsNotSaved: () => detailsSaved = false,
          );
        } catch (e) {
          if (!isDuplicateRecordingTitle(e)) rethrow;
          final holder = await _holderOnServer(projectId, sentTitle);
          if (holder != null && _isOwnFinished(holder)) {
            serverId = holder.id;
          } else if (automatic == null || creates == _automaticTitleCreates) {
            rethrow;
          } else {
            sentTitle = _nextAutomaticTitle(automatic, sentTitle);
          }
        }
      }

      final localId =
          '${recordedAt.millisecondsSinceEpoch}_${widget.genreId.hashCode}';
      try {
        await localRepo.deleteRecording(webShadowRecordingId(serverId));
        await localRepo.saveRecording(
          LocalRecordingEntity(
            id: localId,
            projectId: projectId,
            genreId: widget.genreId,
            storytellerId: _selectedStoryteller!.id,
            userId: currentUserId,
            title: sentTitle,
            description: description,
            durationSeconds: widget.result.durationSeconds,
            fileSizeBytes: bytes.length,
            format: widget.result.format,
            localFilePath: '',
            recordedAt: recordedAt,
            subcategoryId: subcategoryId,
            registerId: widget.registerId,
            uploadStatus: 'uploaded',
            serverId: serverId,
            cleaningStatus: 'none',
            createdAt: recordedAt,
            retryCount: 0,
            uploadedBytes: 0,
          ),
        );
      } catch (_) {}

      await _closeDraft();

      // The bytes are on the server and the local row is written, and on web
      // they live in IndexedDB, which outlives the tab (ENG-421). Without this
      // they would pile up there for every recording and never be collected.
      // Cleanup that fails must not be reported as a failed upload, so it is
      // caught here rather than left to the outer handler.
      try {
        await file_ops.deleteFile(widget.result.filePath);
      } catch (e, st) {
        _log.warning('Failed to drop uploaded audio', e, st);
      }

      if (mounted) {
        unawaited(HapticFeedback.mediumImpact());
        if (detailsSaved) {
          showQuickNotice(context, l10n.recording_saved);
        } else {
          showQuickNotice(
            context,
            l10n.recording_updateFailed,
            tone: QuickNoticeTone.failed,
          );
        }
        context.go('/home');
      }
    } catch (e) {
      if (mounted) {
        if (isDuplicateRecordingTitle(e)) {
          _showDuplicateTitleMessage(shownTitle);
        } else {
          showErrorNotice(context, e, template: l10n.recording_uploadFailed);
        }
        setState(() => _isSaving = false);
      }
    }
  }

  /// The one way out of this screen that is not saving: park the recording, or
  /// delete it (ENG-518). Leaving used to cost the recording, because deleting
  /// was the only door offered.
  Future<void> _leave() async {
    final sessionId = widget.result.sessionId;
    // Read before the dialog awaits: `ref` must not be touched after the
    // widget may have gone.
    final interrupted = ref.read(interruptedSessionsNotifierProvider.notifier);

    final choice = await showLeaveRecordingDialog(
      context,
      canKeepForLater: sessionId != null,
    );
    if (choice == null) return;
    _releaseDecision();

    if (choice == LeaveRecordingChoice.keepForLater) {
      // Neither the audio nor the draft is touched: the person is coming back
      // to both.
      await interrupted.keepForLater(sessionId!);
      if (mounted) widget.onKeepForLater();
      return;
    }

    await _closeDraft();
    try {
      await file_ops.deleteFile(widget.result.filePath);
    } catch (_) {}

    if (mounted) {
      widget.onDiscard();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);

    ref.listen(projectStorytellersNotifierProvider, (_, next) {
      _adoptPendingStoryteller(next.storytellers);
    });

    final seed = widget.result.durationSeconds.hashCode;
    final amplitudes = List.generate(
      80,
      (i) => (0.15 + 0.7 * (((i * 7 + seed) * 13 + 3) % 17) / 16.0).clamp(
        0.1,
        0.9,
      ),
    );

    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        unawaited(_leave());
      },
      child: SizedBox.expand(
        child: ColoredBox(
          color: colors.background,
          child: SafeArea(
            bottom: false,
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: SpacingScale.s20),
                        child: Text(
                          formatDurationMinSec(widget.result.durationSeconds),
                          style: theme.textTheme.displayLarge?.copyWith(
                            color: colors.foreground,
                            fontWeight: FontWeight.w200,
                            fontSize: 48,
                            fontFeatures: [const FontFeature.tabularFigures()],
                          ),
                        ),
                      ),

                      _ClassificationTag(
                        genreId: widget.genreId,
                        genreName: widget.genreName,
                        subcategoryName: widget.subcategoryName,
                        registerName: widget.registerName,
                      ),

                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: SpacingScale.s20,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SizedBox(height: SpacingScale.s12),
                            _buildWaveformPlayer(colors, amplitudes),
                            const SizedBox(height: SpacingScale.s8),
                            Text(
                              '${formatPositionMS(_position)} / ${formatDurationMinSec(widget.result.durationSeconds)}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.secondary,
                                fontFeatures: [
                                  const FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.only(
                          bottom: SpacingScale.s12,
                        ),
                        child: Pressable(
                          onTap: _togglePlayback,
                          customBorder: const CircleBorder(),
                          child: Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: colors.accent,
                              boxShadow: [
                                BoxShadow(
                                  color: colors.accent.withValues(alpha: 0.3),
                                  blurRadius: 16,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Icon(
                              _isPlaying ? LucideIcons.pause : LucideIcons.play,
                              color: AppColors.white,
                              size: 24,
                            ),
                          ),
                        ),
                      ),

                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          SpacingScale.s20,
                          0,
                          SpacingScale.s20,
                          AppShell.scrollPaddingFor(context),
                        ),
                        child: Column(
                          children: [
                            _DetailsForm(
                              titleController: _titleController,
                              onTitleChanged: _onTitleChanged,
                              titleConflict: _titleConflict,
                              descriptionController: _descriptionController,
                              onDescriptionChanged: _onDescriptionChanged,
                              descriptionError: _descriptionError,
                              selectedStoryteller: _selectedStoryteller,
                              onStorytellerChanged: _onStorytellerChanged,
                              projectId:
                                  ref
                                      .read(projectNotifierProvider)
                                      .activeProject
                                      ?.id ??
                                  '',
                            ),
                            const SizedBox(height: SpacingScale.s16),
                            _ActionButtons(
                              isSaving: _isSaving,
                              onSave:
                                  (_isSaving ||
                                      _selectedStoryteller == null ||
                                      _titleConflict)
                                  ? null
                                  : _save,
                              showReRecord: widget.showReRecord,
                              onReRecord: _isSaving
                                  ? null
                                  : () {
                                      _player?.stop();
                                      widget.onReRecord();
                                    },
                              onDiscard: _isSaving ? null : _leave,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWaveformPlayer(AppColorSet colors, List<double> amplitudes) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (d) => _seekTo(d.localPosition.dx / width),
          onHorizontalDragUpdate: (d) => _seekTo(d.localPosition.dx / width),
          child: SizedBox(
            height: 100,
            child: Stack(
              children: [
                WaveformVisualizer(
                  amplitudes: amplitudes,
                  barColor: colors.foreground.withValues(alpha: 0.3),
                  fillWidth: true,
                  height: 100,
                  barCount: 80,
                ),

                ClipRect(
                  clipper: _ProgressClipper(progress: _progress),
                  child: WaveformVisualizer(
                    amplitudes: amplitudes,
                    barColor: colors.accent,
                    fillWidth: true,
                    height: 100,
                    barCount: 80,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ProgressClipper extends CustomClipper<Rect> {
  final double progress;
  const _ProgressClipper({required this.progress});

  @override
  Rect getClip(Size size) {
    return Rect.fromLTWH(0, 0, size.width * progress, size.height);
  }

  @override
  bool shouldReclip(covariant _ProgressClipper oldClipper) {
    return oldClipper.progress != progress;
  }
}

class _ClassificationTag extends StatelessWidget {
  const _ClassificationTag({
    required this.genreId,
    required this.genreName,
    required this.subcategoryName,
    required this.registerName,
  });

  final String genreId;
  final String? genreName;
  final String? subcategoryName;
  final String? registerName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = AppColors.of(context);

    final tagParts = <String>[];
    if (genreName != null) tagParts.add(genreName!);
    if (subcategoryName != null) tagParts.add(subcategoryName!);
    if (registerName != null) tagParts.add(registerName!);
    final tagLabel = tagParts.join(' / ');

    return Padding(
      padding: const EdgeInsets.only(top: SpacingScale.s8),
      child: genreId == kUnclassifiedGenreId
          ? Container(
              padding: const EdgeInsets.symmetric(
                horizontal: SpacingScale.s12,
                vertical: SpacingScale.s4,
              ),
              decoration: BoxDecoration(
                color: colors.accent.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(RadiusScale.r16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(LucideIcons.tag, size: 12, color: colors.accent),
                  const SizedBox(width: SpacingScale.s4),
                  Text(
                    l10n.quickRecord_classifyLater,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.accent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            )
          : tagLabel.isNotEmpty
          ? Container(
              padding: const EdgeInsets.symmetric(
                horizontal: SpacingScale.s12,
                vertical: SpacingScale.s4,
              ),
              decoration: BoxDecoration(
                color: colors.surfaceAlt,
                borderRadius: BorderRadius.circular(RadiusScale.r16),
              ),
              child: Text(
                tagLabel,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.secondary,
                ),
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}

class _DetailsForm extends StatelessWidget {
  const _DetailsForm({
    required this.titleController,
    required this.onTitleChanged,
    required this.titleConflict,
    required this.descriptionController,
    required this.onDescriptionChanged,
    required this.descriptionError,
    required this.selectedStoryteller,
    required this.onStorytellerChanged,
    required this.projectId,
  });

  final TextEditingController titleController;
  final ValueChanged<String> onTitleChanged;
  final bool titleConflict;
  final TextEditingController descriptionController;
  final ValueChanged<String> onDescriptionChanged;
  final String? descriptionError;
  final Storyteller? selectedStoryteller;
  final ValueChanged<Storyteller?> onStorytellerChanged;
  final String projectId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = AppColors.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          decoration: BoxDecoration(
            color: colors.surfaceAlt,
            borderRadius: BorderRadius.circular(RadiusScale.r16),
          ),
          padding: const EdgeInsets.fromLTRB(
            SpacingScale.s16,
            SpacingScale.s8,
            SpacingScale.s16,
            SpacingScale.s8,
          ),
          child: Row(
            children: [
              Icon(LucideIcons.type, size: 20, color: colors.secondary),
              const SizedBox(width: SpacingScale.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.recording_title,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.secondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    TextField(
                      controller: titleController,
                      onChanged: onTitleChanged,
                      maxLines: 1,
                      textInputAction: TextInputAction.next,
                      textCapitalization: TextCapitalization.sentences,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                        color: colors.foreground,
                      ),
                      decoration: const InputDecoration(
                        isDense: true,
                        filled: false,
                        fillColor: AppColors.transparent,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (titleConflict)
          Padding(
            padding: const EdgeInsets.only(top: SpacingScale.s8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                l10n.recording_duplicateTitleTitle,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.error,
                ),
              ),
            ),
          ),
        const SizedBox(height: SpacingScale.s12),
        StorytellerPicker(
          projectId: projectId,
          selected: selectedStoryteller,
          onChanged: onStorytellerChanged,
          showAddNew: true,
        ),
        if (selectedStoryteller == null)
          Padding(
            padding: const EdgeInsets.only(top: SpacingScale.s8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                l10n.storyteller_required,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.error,
                ),
              ),
            ),
          ),
        const SizedBox(height: SpacingScale.s12),
        TextField(
          controller: descriptionController,
          onChanged: onDescriptionChanged,
          minLines: 2,
          maxLines: 4,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: l10n.recording_descriptionHint,
            hintStyle: TextStyle(color: colors.secondary),
            errorText: descriptionError,
            filled: true,
            fillColor: colors.surfaceAlt,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(RadiusScale.r12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(RadiusScale.r12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(RadiusScale.r12),
              borderSide: BorderSide(color: colors.accent, width: 1.5),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: SpacingScale.s16,
              vertical: SpacingScale.s16,
            ),
          ),
        ),
      ],
    );
  }
}

class _ActionButtons extends StatelessWidget {
  const _ActionButtons({
    required this.isSaving,
    required this.onSave,
    required this.showReRecord,
    required this.onReRecord,
    required this.onDiscard,
  });

  final bool isSaving;
  final VoidCallback? onSave;
  final bool showReRecord;
  final VoidCallback? onReRecord;
  final VoidCallback? onDiscard;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = AppColors.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: onSave,
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.accent,
              foregroundColor: AppColors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(RadiusScale.r16),
              ),
              elevation: 0,
            ),
            child: isSaving
                ? const SizedBox(
                    width: SpacingScale.s20,
                    height: SpacingScale.s20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.white,
                    ),
                  )
                : Text(
                    l10n.recording_saveRecording,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
        if (showReRecord) ...[
          const SizedBox(height: SpacingScale.s8),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton(
              onPressed: onReRecord,
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: colors.border.withValues(alpha: 0.5)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(RadiusScale.r16),
                ),
              ),
              child: Text(
                l10n.recording_recordAgain,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: colors.foreground,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: SpacingScale.s4),
        TextButton(
          onPressed: onDiscard,
          style: TextButton.styleFrom(foregroundColor: colors.error),
          child: Text(l10n.recording_discard),
        ),
      ],
    );
  }
}
