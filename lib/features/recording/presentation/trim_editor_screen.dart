import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens.dart';
import '../../../shared/utils/format.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_link.dart';
import '../../../shared/widgets/app_question.dart';
import '../../../shared/widgets/brush_sign.dart';
import '../../../shared/widgets/needs_you_block.dart';
import '../../../shared/widgets/quick_notice.dart';
import '../../../shared/widgets/row_group.dart';
import '../../../shared/widgets/section_header.dart';
import '../../genre/presentation/notifiers/genre_notifier.dart';
import '../data/providers.dart';
import '../data/services/waveform_loader.dart';
import '../domain/entities/classification.dart';
import '../domain/volume_step.dart';
import 'exclude_range_draft.dart';
import 'notifiers/recording_session_notifier.dart' show isWebPlatformProvider;
import 'notifiers/trim_editor_notifier.dart';
import 'notifiers/trim_editor_state.dart';
import 'notifiers/trim_player_provider.dart';
import 'notifiers/what_stays_playback.dart';
import 'part_classification.dart';
import 'trim_edit_decision.dart';
import 'widgets/cut_header.dart';
import 'widgets/cut_phone_body.dart';
import 'widgets/cut_saving_row.dart';
import 'widgets/cut_top.dart';
import 'widgets/cut_waiting.dart';
import 'widgets/divide_where_listening.dart';
import 'widgets/leave_cut_guard.dart';
import 'widgets/leave_cut_question.dart';
import 'widgets/playback_key_handler.dart';
import 'widgets/save_without_parts_question.dart';
import 'widgets/trim_save_choice_dialog.dart';
import 'widgets/trim_waveform_panel.dart';
import 'widgets/trim_web_columns.dart';
import 'widgets/volume_section.dart';
import 'widgets/web_part_panel.dart';
import 'widgets/web_part_row.dart';

class TrimEditorScreen extends ConsumerStatefulWidget {
  const TrimEditorScreen({super.key, required this.recordingId});

  final String recordingId;

  @override
  ConsumerState<TrimEditorScreen> createState() => _TrimEditorScreenState();
}

class _TrimEditorScreenState extends ConsumerState<TrimEditorScreen> {
  // Editing + load state lives in TrimEditorNotifier (ENG-193); the widget keeps
  // only the audio player, transport playback and the waveform viewport.
  AudioPlayer? _player;

  int? _playingSegment;

  StreamSubscription<Duration>? _previewSub;
  StreamSubscription<Duration>? _keptSub;
  bool _dividing = false;
  StreamSubscription<Duration>? _transportPositionSub;
  StreamSubscription<PlayerState>? _transportStateSub;

  bool _isTransportPlaying = false;
  Duration _transportPosition = Duration.zero;
  final Stopwatch _playheadThrottle = Stopwatch()..start();
  final Stopwatch _sinceLocalSeek = Stopwatch();

  ExcludeRangeDraft? _excludeDraft;

  bool _saving = false;
  final Object _failedSave = Object();
  QuickNotice? _failedSaveOn;

  int? _openPart;

  TrimEditorNotifier get _notifier =>
      ref.read(trimEditorProvider(widget.recordingId).notifier);
  TrimEditorState get _state =>
      ref.read(trimEditorProvider(widget.recordingId));

  @override
  void initState() {
    super.initState();
    _player = ref
        .listenManual(trimPlayerProvider(widget.recordingId), (_, _) {})
        .read();
    Future.microtask(_load);
  }

  @override
  void dispose() {
    _previewSub?.cancel();
    _keptSub?.cancel();
    _transportPositionSub?.cancel();
    _transportStateSub?.cancel();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ModalRoute.isCurrentOf(context) ?? true) return;
    final on = _failedSaveOn;
    _failedSaveOn = null;
    WidgetsBinding.instance.addPostFrameCallback((_) => on?.drop(_failedSave));
  }

  /// The notifier resolves the recording row; the widget owns the player, the
  /// file-availability check and the waveform/duration, finishing the load via
  /// the notifier's [TrimEditorNotifier.setUnavailable]/[completeLoad].
  Future<void> _load() async {
    await _notifier.load(isWeb: kIsWeb);
    if (!mounted) return;
    final recording = _state.recording;
    if (recording == null) return; // notifier set not-found / load error

    // A row whose secondary triple already equals its primary cannot be split
    // at all: every child inherits that triple and the split guard rejects it.
    // Refusing here costs nothing; letting the editor open costs a full ffmpeg
    // export before the failure surfaces (ENG-72).
    if (secondaryEqualsPrimary(
      primaryRegisterId: recording.registerId,
      primaryGenreId: recording.genreId,
      primarySubcategoryId: recording.subcategoryId,
      secondaryRegisterId: recording.secondaryRegisterId,
      secondaryGenreId: recording.secondaryGenreId,
      secondarySubcategoryId: recording.secondarySubcategoryId,
    )) {
      _notifier.setUnavailable(TrimUnavailable.secondaryEqualsPrimary);
      return;
    }

    try {
      if (kIsWeb) {
        if (recording.gcsUrl == null) {
          _notifier.setUnavailable(TrimUnavailable.noAudio);
          return;
        }
        try {
          await _player!.setUrl(recording.gcsUrl!);
        } catch (_) {}
      } else {
        if (recording.localFilePath.isEmpty ||
            !await ref.read(fileExistsProvider)(recording.localFilePath)) {
          _notifier.setUnavailable(TrimUnavailable.noAudio);
          return;
        }
        await _player!.setFilePath(recording.localFilePath);
      }
      if (!mounted) return;

      var duration = _player!.duration ?? Duration.zero;
      if (duration == Duration.zero && recording.durationSeconds > 0) {
        duration = Duration(
          milliseconds: (recording.durationSeconds * 1000).round(),
        );
      }

      const barCount = 2000;
      List<double> bars;
      if (!kIsWeb && recording.localFilePath.isNotEmpty) {
        final peaks = await ref.read(waveformLoaderProvider)(
          recording.localFilePath,
          targetCount: barCount,
        );
        if (peaks.isEmpty) {
          final rng = Random(recording.localFilePath.hashCode);
          bars = List.generate(barCount, (_) => 0.15 + rng.nextDouble() * 0.85);
        } else {
          bars = peaks;
        }
      } else {
        final rng = Random((recording.gcsUrl ?? recording.id).hashCode);
        bars = List.generate(barCount, (_) => 0.15 + rng.nextDouble() * 0.85);
      }
      if (!mounted) return;

      _notifier.completeLoad(totalDuration: duration, bars: bars);
      _attachTransportListeners();
    } catch (_) {
      if (!mounted) return;
      if (kIsWeb) {
        _notifier.loadFailed();
      } else {
        _notifier.setUnavailable(TrimUnavailable.noAudio);
      }
    }
  }

  void _attachTransportListeners() {
    final player = _player;
    if (player == null) return;

    _transportPositionSub?.cancel();
    _transportPositionSub = player.positionStream.listen((pos) {
      if (!mounted) return;
      if (_sinceLocalSeek.isRunning &&
          _sinceLocalSeek.elapsedMilliseconds < 250) {
        return;
      }
      if (_playheadThrottle.elapsedMilliseconds < 33) return;
      _playheadThrottle.reset();
      setState(() => _transportPosition = pos);
    });

    _transportStateSub?.cancel();
    _transportStateSub = player.playerStateStream.listen((state) {
      if (!mounted) return;
      final playing = state.playing && _playingSegment == null;
      if (playing != _isTransportPlaying) {
        setState(() => _isTransportPlaying = playing);
      }
      if (state.processingState == ProcessingState.completed) {
        player.pause();
        player.seek(Duration.zero);
        if (mounted) {
          setState(() {
            _isTransportPlaying = false;
            _transportPosition = Duration.zero;
          });
        }
      }
    });
  }

  String _classification(AppLocalizations l10n, TrimEditorState state, int i) =>
      state.hasOwnClassification(i)
      ? describePart(
          l10n,
          ref.read(genreNotifierProvider).genres,
          state.part(i),
        )
      : l10n.trim_partSameAsRecording;

  void _seekPlayheadTo(double fraction) {
    final player = _player;
    if (player == null) return;
    final totalMs = _state.totalDuration.inMilliseconds;
    if (totalMs <= 0) return;
    final target = Duration(
      milliseconds: (fraction.clamp(0.0, 1.0) * totalMs).round(),
    );

    if (_playingSegment != null) {
      _previewSub?.cancel();
      _previewSub = null;
    }
    if (mounted) {
      setState(() {
        _transportPosition = target;
        _playingSegment = null;
      });
    }
    _sinceLocalSeek
      ..reset()
      ..start();

    player.pause();
    player.seek(target);
  }

  void _seekAndPlay(double fraction) {
    final player = _player;
    if (player == null) return;

    _seekPlayheadTo(fraction);

    if (!player.playing) {
      _applyPreviewVolume();
      player.play();
    }
  }

  Future<void> _toggleTransport() async {
    final player = _player;
    if (player == null) return;

    if (_playingSegment != null) {
      await _stopPreview();
    }

    if (player.playing) {
      await player.pause();
      if (mounted) {
        setState(() => _transportPosition = player.position);
      }
    } else {
      await _applyPreviewVolume();
      if (!mounted) return;
      if (!ref.read(isWebPlatformProvider) && !await _cueWhatStays(player)) {
        return;
      }
      await player.play();
    }
  }

  Future<bool> _cueWhatStays(AudioPlayer player) async {
    if (!await seekToWhatStays(player, _state) || !mounted) return false;
    _watchWhatStays(player);
    return true;
  }

  void _watchWhatStays(AudioPlayer player) {
    _keptSub ??= watchPlayhead(player, _keepToWhatStays);
  }

  void _keepToWhatStays(Duration position) {
    final player = _player;
    if (player == null || _dividing) return;
    final stop = keepToWhatStays(player, _state, position);
    if (stop != null) setState(() => _transportPosition = stop);
  }

  Future<void> _applyPreviewVolume() async {
    final player = _player;
    if (player == null) return;
    final clamped = _state.gainDb.clamp(-12.0, 0.0);
    final multiplier = pow(10, clamped / 20).toDouble();
    try {
      await player.setVolume(multiplier.clamp(0.0, 1.0));
    } on Exception {
      // ignore
    }
  }

  void _leave() => context.canPop()
      ? context.pop()
      : context.go('/recording/${widget.recordingId}');

  Future<void> _close() async {
    if (_saving || _state.isSaving) return;
    if (_state.decision.hasEdits && !await askToLeaveCut(context)) return;
    if (mounted) _leave();
  }

  Future<void> _openDivide() async {
    _dividing = true;
    final left = await context.push<bool>(
      '/recording/${widget.recordingId}/trim/divide',
    );
    _dividing = false;
    if (!mounted) return;
    if (left == true) return _leave();
    final player = _player;
    if (player == null || !player.playing) return;
    _watchWhatStays(player);
    _keepToWhatStays(player.position);
  }

  void _confirmExcludeRange() {
    final draft = _excludeDraft;
    if (draft == null) return;
    final accepted = _notifier.confirmExcludedRange(
      startFraction: draft.start,
      endFraction: draft.end,
    );
    if (accepted) {
      setState(() => _excludeDraft = null);
    } else {
      showQuickNotice(
        context,
        AppLocalizations.of(context).trim_somethingMustRemain,
        tone: QuickNoticeTone.failed,
      );
    }
  }

  void _toggleExclude(int index) {
    HapticFeedback.lightImpact();
    if (!_notifier.toggleExclude(index)) {
      final l10n = AppLocalizations.of(context);
      showQuickNotice(
        context,
        l10n.trim_atLeastOneSegment,
        tone: QuickNoticeTone.failed,
      );
    } else if (_playingSegment == index) {
      unawaited(_stopPreview());
    }
  }

  Future<void> _previewSegment(int index) async {
    if (_player == null) return;

    final wasPlaying = _playingSegment == index && _player!.playing;

    await _stopPreview();

    if (wasPlaying) return;

    if (_isTransportPlaying) {
      await _player!.pause();
      if (mounted) setState(() => _isTransportPlaying = false);
    }

    final startTime = _state.segmentStart(index);
    final endTime = _state.segmentEnd(index);

    await _applyPreviewVolume();
    await _player!.seek(startTime);

    setState(() => _playingSegment = index);

    _previewSub = _player!.positionStream.listen((position) {
      if (position < startTime - const Duration(milliseconds: 100)) return;
      if (position >= endTime) {
        _player!.pause();
        if (mounted) setState(() => _playingSegment = null);
      }
    });

    await _player!.play();
  }

  void _divideWhereListening() {
    final position = _transportPosition;
    if (_playingSegment != null) unawaited(_stopPreview());
    _notifier.divideAt(position);
  }

  void _joinAll() {
    HapticFeedback.lightImpact();
    if (_playingSegment != null) unawaited(_stopPreview());
    _notifier.joinAll();
  }

  Future<void> _stopPreview() async {
    unawaited(_previewSub?.cancel());
    _previewSub = null;
    await _player?.pause();
    if (mounted) setState(() => _playingSegment = null);
  }

  Future<void> _saveSplit({bool partsAsked = false}) async {
    if (_saving || !mounted) return;
    final recording = _state.recording;
    if (recording == null) return;
    final withDivisions = ref.read(isWebPlatformProvider);
    final decision = withDivisions ? _state.decision : _state.cutDecision;
    if (!decision.canSave) return;
    final losesParts = !withDivisions && _state.countedSplits.isNotEmpty;
    if (losesParts && !partsAsked && !await askToSaveWithoutParts(context)) {
      return;
    }
    if (!mounted) return;

    final chosenMode = await (decision.offersJoinChoice(isWeb: withDivisions)
        ? showTrimSaveChoiceDialog(context)
        : withDivisions
        ? _askBeforeServerSave(decision)
        : Future.value(decision.mode));
    if (chosenMode == null || !mounted) return;
    await _runSave(chosenMode, withDivisions: withDivisions);
  }

  Future<void> _retryServerSave() async {
    if (_saving || !mounted) return;
    _saving = true;
    final outcome = await _notifier.resumeServerSave();
    _saving = false;
    if (!mounted) return;
    if (outcome == null) return _saveSplit();
    _endSave(
      AppLocalizations.of(context),
      outcome,
      withDivisions: true,
      retry: _retryServerSave,
    );
  }

  Future<void> _retryLocalSave(TrimSaveMode chosenMode) {
    final cuts = _state.cutDecision.mode != TrimSaveMode.boostOnly;
    return cuts == (chosenMode != TrimSaveMode.boostOnly)
        ? _runSave(chosenMode, withDivisions: false)
        : _saveSplit(partsAsked: true);
  }

  Future<void> _runSave(
    TrimSaveMode chosenMode, {
    required bool withDivisions,
  }) async {
    if (_saving || !mounted) return;
    setState(() => _saving = true);
    try {
      await _stopPreview();
      await _player?.stop();
      if (!mounted) return;

      final l10n = AppLocalizations.of(context);
      final localeTag = Localizations.localeOf(context).toString();
      final outcome = await _notifier.saveSplit(
        isWeb: kIsWeb,
        localeTag: localeTag,
        mode: chosenMode,
        withDivisions: withDivisions,
      );
      if (!mounted) return;
      _endSave(
        l10n,
        outcome,
        withDivisions: withDivisions,
        retry: withDivisions
            ? _retryServerSave
            : () => _retryLocalSave(chosenMode),
      );
    } finally {
      _saving = false;
      if (mounted) setState(() {});
    }
  }

  void _endSave(
    AppLocalizations l10n,
    TrimSaveOutcome outcome, {
    required bool withDivisions,
    required Future<void> Function() retry,
  }) {
    switch (outcome) {
      case TrimSaveSucceeded() when withDivisions:
        _landOnRecordings(l10n, outcome);
      case TrimSaveSucceeded(:final mode, :final recordingIds):
        unawaited(HapticFeedback.mediumImpact());
        final router = GoRouter.of(context);
        final newId = recordingIds.firstOrNull;
        showQuickNotice(
          context,
          switch (mode) {
            TrimSaveMode.boostOnly => l10n.trim_volumeAdjusted,
            TrimSaveMode.saveAsNew => l10n.trim_savedAsNewRecording,
            _ => l10n.trim_cutSaved,
          },
          action: mode == TrimSaveMode.saveAsNew && newId != null
              ? QuickNoticeAction(
                  l10n.common_see,
                  () => unawaited(router.push('/recording/$newId')),
                )
              : null,
        );
        _leave();
      case TrimSaveFailed():
        final notices = quickNoticeOf(context);
        _failedSaveOn = withDivisions ? null : notices;
        notices.show(
          l10n.trim_notSaved,
          tone: QuickNoticeTone.failed,
          action: QuickNoticeAction(
            l10n.common_retry,
            () => unawaited(retry()),
          ),
          key: _failedSave,
        );
      case TrimSaveStillRunning():
        showQuickNotice(context, l10n.trim_stillRunning);
        context.go('/recordings');
      case TrimSaveAborted():
        break;
    }
  }

  void _landOnRecordings(AppLocalizations l10n, TrimSaveSucceeded outcome) {
    final router = GoRouter.of(context);
    final divided = outcome.mode == TrimSaveMode.split;
    final first = outcome.recordingIds.firstOrNull;
    showQuickNotice(
      context,
      divided
          ? l10n.trim_dividedInto(outcome.keptCount)
          : l10n.trim_volumeSaved,
      action: divided && first != null
          ? QuickNoticeAction(
              l10n.common_see,
              () => router.go('/recording/$first'),
            )
          : null,
    );
    router.go('/recordings');
  }

  Future<TrimSaveMode?> _askBeforeServerSave(TrimEditDecision decision) async {
    final l10n = AppLocalizations.of(context);
    final divides = decision.mode == TrimSaveMode.split;
    final kept = decision.keptCount;
    final out = _state.excludedSegments.toList()..sort();
    final yes = await showAppQuestion<bool>(
      context: context,
      title: divides
          ? l10n.trim_divideQuestion(kept)
          : l10n.trim_saveVolumeQuestion,
      message: !divides
          ? l10n.trim_saveVolumeBody
          : out.isEmpty
          ? l10n.trim_webDivideBody(kept)
          : l10n.trim_webDivideBodyTakenOut(
              kept,
              out.length,
              out.map((i) => '${i + 1}').join(', '),
            ),
      actionsBuilder: (ctx) => [
        AppButton(
          label: l10n.common_cancel,
          tone: HandCutButtonTone.quiet,
          size: HandCutButtonSize.small,
          onPressed: () => Navigator.of(ctx).pop(false),
        ),
        AppButton(
          label: divides ? l10n.trim_divide : l10n.common_save,
          size: HandCutButtonSize.small,
          onPressed: () => Navigator.of(ctx).pop(true),
        ),
      ],
    );
    return yes == true ? decision.mode : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final state = ref.watch(trimEditorProvider(widget.recordingId));
    ref.listen(
      trimEditorProvider(widget.recordingId).select((s) => s.splitPoints),
      (_, _) => setState(() => _openPart = null),
    );
    final isWeb = ref.watch(isWebPlatformProvider);

    if (state.isLoading ||
        state.unavailable != null ||
        state.loadError != null ||
        state.recording == null) {
      return isWeb
          ? _webWaitingScaffold(l10n, state)
          : _phoneWaitingScaffold(l10n, state);
    }

    final colors = AppColors.of(context);
    final hasSplits = state.splitPoints.isNotEmpty;

    final totalMs = state.totalDuration.inMilliseconds;
    final hasPosition =
        _transportPosition > Duration.zero || _isTransportPlaying;
    final double? playheadFraction = (hasPosition && totalMs > 0)
        ? (_transportPosition.inMilliseconds / totalMs).clamp(0.0, 1.0)
        : null;

    if (!isWeb) {
      return _phoneScaffold(state, playheadFraction ?? 0);
    }

    final partsColumn = Column(
      spacing: 22,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasSplits) ...[
          Column(
            spacing: 6,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader(
                title: l10n.trim_partsHeading,
                trailing: AppLink(
                  label: l10n.trim_joinAll,
                  onPressed: state.isSaving ? null : _joinAll,
                  flush: true,
                ),
              ),
              RowGroup(
                padding: const EdgeInsets.symmetric(
                  horizontal: SpacingScale.s16,
                ),
                children: [
                  for (var i = 0; i < state.segmentCount; i++)
                    WebPartRow(
                      number: i + 1,
                      times:
                          '${formatClock(state.segmentStart(i))}'
                          ' – ${formatClock(state.segmentEnd(i))}',
                      classification: _classification(l10n, state, i),
                      out: state.excludedSegments.contains(i),
                      playing: _playingSegment == i,
                      onOpen: () => setState(() => _openPart = i),
                      onListen: () => _previewSegment(i),
                      onTakeOut: state.isSaving
                          ? null
                          : () => _toggleExclude(i),
                      onBringBack: state.isSaving
                          ? null
                          : () => _toggleExclude(i),
                    ),
                ],
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: SpacingScale.s4),
            child: Text(
              l10n.trim_partsHint,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontSize: 15,
                height: 1.45,
                color: colors.secondary,
              ),
            ),
          ),
        ],
        Padding(
          padding: EdgeInsets.only(top: hasSplits ? 6 : 0),
          child: _webActions(l10n, state),
        ),
      ],
    );

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: PlaybackKeyHandler(
          onSpace: state.isSaving ? () {} : _toggleTransport,
          child: AbsorbPointer(
            absorbing: state.isSaving,
            child: ExcludeFocus(
              excluding: state.isSaving,
              child: TrimWebColumns(
                first: _webWaveColumn(l10n, state, playheadFraction),
                second: _openPart != null
                    ? WebPartPanel(
                        recordingId: widget.recordingId,
                        index: _openPart!,
                        onClose: () => setState(() => _openPart = null),
                      )
                    : partsColumn,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _webActions(AppLocalizations l10n, TrimEditorState state) {
    if (state.isSaving) {
      final divides = state.decision.mode == TrimSaveMode.split;
      return CutSavingRow(
        heard: divides ? l10n.trim_splitting : l10n.trim_saving,
        label: divides
            ? l10n.trim_dividingDontClose
            : l10n.trim_savingDontClose,
      );
    }
    final divided = state.splitPoints.isNotEmpty;
    return Row(
      spacing: SpacingScale.s12,
      children: [
        Expanded(
          flex: 2,
          child: AppButton(
            label: l10n.common_cancel,
            tone: HandCutButtonTone.quiet,
            onPressed: _leave,
          ),
        ),
        Expanded(
          flex: 3,
          child: AppButton(
            label: divided
                ? l10n.trim_saveParts(state.keptCount)
                : l10n.common_save,
            sign: divided ? Sign.scissors : null,
            onPressed: state.decision.canSave ? _saveSplit : null,
          ),
        ),
      ],
    );
  }

  Widget _webWaitingScaffold(AppLocalizations l10n, TrimEditorState state) {
    final Widget card;
    if (state.isLoading) {
      card = const CutOpeningCard.web();
    } else if (state.unavailable == TrimUnavailable.secondaryEqualsPrimary) {
      card = NeedsYouBlock(
        title: l10n.sendState_needsYou,
        text: l10n.trim_secondaryEqualsPrimary,
        action: AppButton(
          label: l10n.common_fix,
          size: HandCutButtonSize.small,
          onPressed: _leave,
        ),
      );
    } else if (state.unavailable != null || state.loadError != null) {
      card = CutNotOpenedCard(
        message: l10n.trim_audioUrlNotAvailable,
        onRetry: _load,
      );
    } else {
      card = CutNotOpenedCard(message: l10n.trim_notFound);
    }
    return Scaffold(
      body: SafeArea(
        child: TrimWebColumns(
          first: Column(
            spacing: 22,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CutTop(
                back: true,
                title: l10n.recording_editAudio,
                recording: state.recording,
                onLeave: _leave,
              ),
              card,
            ],
          ),
          second: const SizedBox.shrink(),
        ),
      ),
    );
  }

  Widget _phoneWaitingScaffold(AppLocalizations l10n, TrimEditorState state) {
    final Widget card;
    if (state.isLoading) {
      card = const CutOpeningCard();
    } else if (state.unavailable == TrimUnavailable.secondaryEqualsPrimary) {
      card = CutNotOpenedCard(message: l10n.recording_secondaryCollisionBanner);
    } else if (state.unavailable != null || state.loadError != null) {
      card = CutNotOpenedCard(message: l10n.trim_openFailed, onRetry: _load);
    } else {
      card = CutNotOpenedCard(message: l10n.trim_notFound);
    }
    return Scaffold(
      body: SafeArea(
        child: CutWaitingBody(
          recording: state.recording,
          onLeave: _leave,
          card: card,
        ),
      ),
    );
  }

  Widget _phoneScaffold(TrimEditorState state, double playheadFraction) {
    final busy = _saving || state.isSaving;
    return LeaveCutGuard(
      guarding: state.decision.hasEdits,
      onLeave: () => unawaited(_close()),
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: PlaybackKeyHandler(
            onSpace: _toggleTransport,
            child: CutPhoneBody(
              recording: state.recording!,
              total: state.totalDuration,
              position: _transportPosition,
              playing: _isTransportPlaying,
              bars: state.bars,
              playheadFraction: playheadFraction,
              volume: _volumeSection(state, busy: busy),
              saving: state.isSaving,
              onLeave: state.isSaving ? null : () => unawaited(_close()),
              onToggle: _toggleTransport,
              onSeek: _seekPlayheadTo,
              onSave: state.cutDecision.canSave ? _saveSplit : null,
              start: state.startFraction,
              end: state.endFraction,
              kept: state.keptShown,
              onStartChanged: busy ? (_) {} : _notifier.setStart,
              onEndChanged: busy ? (_) {} : _notifier.setEnd,
              marking: _excludeDraft,
              markedLength: _excludeDraft == null
                  ? Duration.zero
                  : state.shownLength(_excludeDraft!),
              onMarkingChanged: (d) => setState(() => _excludeDraft = d),
              takenOut: state.takenOut,
              onTakeOut: busy
                  ? null
                  : () => setState(
                      () => _excludeDraft = state.offeredStretch(
                        _transportPosition,
                      ),
                    ),
              divided: state.countedSplits.isNotEmpty,
              onDivide: busy ? null : _openDivide,
              onCancelMarking: () => setState(() => _excludeDraft = null),
              onConfirmMarking: busy ? null : _confirmExcludeRange,
              onBringBack: busy ? null : _notifier.bringBack,
            ),
          ),
        ),
      ),
    );
  }

  Widget _volumeSection(TrimEditorState state, {bool busy = false}) =>
      VolumeSection(
        step: VolumeStep.values.firstWhere(
          (step) => step.gainDb == state.gainDb,
        ),
        onChanged: (step) {
          if (busy) return;
          _notifier.setGain(step);
          _applyPreviewVolume();
        },
      );

  Widget _webWaveColumn(
    AppLocalizations l10n,
    TrimEditorState state,
    double? playheadFraction,
  ) {
    return Column(
      spacing: 22,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CutHeader(
          back: true,
          title: l10n.recording_editAudio,
          recording: state.recording!,
          total: state.totalDuration,
          position: _transportPosition,
          playing: _isTransportPlaying,
          onLeave: state.isSaving ? null : _leave,
          onToggle: _toggleTransport,
        ),
        TrimWaveformPanel(
          waveformBars: state.bars,
          splitPoints: state.splitPoints,
          totalDuration: state.totalDuration,
          onSplitPointsChanged: _notifier.setSplitPoints,
          excludedSegments: state.excludedSegments,
          excludedRanges: state.excludedRanges,
          keptDuration: state.keptDuration,
          playheadFraction: playheadFraction,
          onPlayheadSeek: _seekPlayheadTo,
          onSeekAndPlay: _seekAndPlay,
          chosenPart: _openPart,
        ),
        DivideWhereListening(
          position: _transportPosition,
          onDivide: !state.isSaving && state.canDivideAt(_transportPosition)
              ? _divideWhereListening
              : null,
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: _volumeSection(state),
          ),
        ),
      ],
    );
  }
}
