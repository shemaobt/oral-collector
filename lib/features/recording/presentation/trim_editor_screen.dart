// ignore_for_file: only_kit_pieces
import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../core/l10n/content_l10n.dart';
import '../../../core/router/navigation.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens.dart';
import '../../../shared/utils/error_helpers.dart';
import '../../../shared/utils/format.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_question.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../../../shared/widgets/brush_sign.dart';
import '../../../shared/widgets/pressable.dart';
import '../../../shared/widgets/quick_notice.dart';
import '../../../shared/widgets/round_button.dart';
import '../../../shared/widgets/screen_foot.dart';
import '../../genre/presentation/notifiers/genre_notifier.dart';
import '../data/providers.dart';
import '../data/services/waveform_loader.dart';
import '../domain/entities/classification.dart';
import '../domain/entities/register.dart';
import '../domain/volume_step.dart';
import 'exclude_range_draft.dart';
import 'notifiers/recording_player_notifier.dart';
import 'notifiers/recording_session_notifier.dart' show isWebPlatformProvider;
import 'notifiers/storyteller_names_provider.dart';
import 'notifiers/trim_editor_notifier.dart';
import 'notifiers/trim_editor_state.dart';
import 'trim_edit_decision.dart';
import 'widgets/cut_wave_card.dart';
import 'widgets/edit_transport_bar.dart';
import 'widgets/exclude_range_handles.dart';
import 'widgets/playback_key_handler.dart';
import 'widgets/segment_card.dart';
import 'widgets/segment_taxonomy_sheet.dart';
import 'widgets/trim_action_bar.dart';
import 'widgets/trim_save_choice_dialog.dart';
import 'widgets/trim_waveform_panel.dart';
import 'widgets/volume_section.dart';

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
  List<double> _waveformBars = [];

  StreamSubscription<Duration>? _previewSub;
  StreamSubscription<Duration>? _transportPositionSub;
  StreamSubscription<PlayerState>? _transportStateSub;

  bool _isTransportPlaying = false;
  Duration _transportPosition = Duration.zero;
  final Stopwatch _playheadThrottle = Stopwatch()..start();
  final Stopwatch _sinceLocalSeek = Stopwatch();

  ExcludeRangeDraft? _excludeDraft;

  bool _saving = false;

  TrimEditorNotifier get _notifier =>
      ref.read(trimEditorProvider(widget.recordingId).notifier);
  TrimEditorState get _state =>
      ref.read(trimEditorProvider(widget.recordingId));

  @override
  void initState() {
    super.initState();
    _player = ref.read(audioPlayerFactoryProvider)();
    Future.microtask(_load);
  }

  @override
  void dispose() {
    _previewSub?.cancel();
    _transportPositionSub?.cancel();
    _transportStateSub?.cancel();
    _player?.dispose();
    super.dispose();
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
      _notifier.setUnavailable(
        AppLocalizations.of(context).recording_secondaryCollisionBanner,
      );
      return;
    }

    try {
      if (kIsWeb) {
        if (recording.gcsUrl == null) {
          _notifier.setUnavailable(
            'Audio URL not available for this recording.',
          );
          return;
        }
        try {
          await _player!.setUrl(recording.gcsUrl!);
        } catch (_) {}
      } else {
        if (recording.localFilePath.isEmpty ||
            !await ref.read(fileExistsProvider)(recording.localFilePath)) {
          _notifier.setUnavailable(
            'Local audio file not available. Download the recording first.',
          );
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

      setState(() => _waveformBars = bars);
      _notifier.completeLoad(totalDuration: duration);
      _attachTransportListeners();
    } catch (_) {
      if (mounted) _notifier.loadFailed();
    }
  }

  void _attachTransportListeners() {
    final player = _player;
    if (player == null) return;

    _transportPositionSub?.cancel();
    _transportPositionSub = player.positionStream.listen((pos) {
      if (!mounted) return;
      if (_playingSegment != null) return;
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

  String? _subcategoryNameFor(
    AppLocalizations l10n,
    String? subcategoryId,
    String? genreId,
  ) {
    if (subcategoryId == null || subcategoryId.isEmpty) return null;
    final genres = ref.read(genreNotifierProvider).genres;
    final genre = genres
        .where((g) => g.id == (genreId ?? _state.recording?.genreId))
        .firstOrNull;
    final sub = genre?.subcategories
        .where((s) => s.id == subcategoryId)
        .firstOrNull;
    if (sub == null) return null;
    return localizedSubcategoryName(l10n, sub.name, id: sub.id);
  }

  String? _genreNameFor(AppLocalizations l10n, String? genreId) {
    if (genreId == null || genreId.isEmpty) return null;
    final genres = ref.read(genreNotifierProvider).genres;
    final genre = genres.where((g) => g.id == genreId).firstOrNull;
    if (genre == null) return null;
    return localizedGenreName(l10n, genre.name, id: genre.id);
  }

  String? _registerNameFor(AppLocalizations l10n, String? registerId) {
    if (registerId == null || registerId.isEmpty) return null;
    final reg = kRegisters.where((r) => r.id == registerId).firstOrNull;
    if (reg == null) return null;
    return localizedRegisterName(l10n, reg.name);
  }

  Future<void> _openTaxonomySheet(int index) async {
    final recording = _state.recording;
    if (recording == null) return;

    final sig = _state.sigForSegment(index);
    final initialGenre = _state.segGenreBySig.containsKey(sig)
        ? _state.segGenreBySig[sig]
        : null;
    final initialSub = _state.segSubcatBySig.containsKey(sig)
        ? _state.segSubcatBySig[sig]
        : recording.subcategoryId;
    final initialReg = _state.segRegisterBySig.containsKey(sig)
        ? _state.segRegisterBySig[sig]
        : recording.registerId;

    final result = await showAppSheet<SegmentTaxonomyResult>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SegmentTaxonomySheet(
        parentGenreId: recording.genreId,
        parentSubcategoryId: recording.subcategoryId,
        parentRegisterId: recording.registerId,
        parentSecondaryGenreId: recording.secondaryGenreId,
        parentSecondarySubcategoryId: recording.secondarySubcategoryId,
        parentSecondaryRegisterId: recording.secondaryRegisterId,
        initialGenreId: initialGenre,
        initialSubcategoryId: initialSub,
        initialRegisterId: initialReg,
      ),
    );

    if (result == null || !mounted) return;

    _notifier.setSegmentTaxonomy(
      index: index,
      applyToAll: result.applyToAll,
      genreId: result.genreId,
      subcategoryId: result.subcategoryId,
      registerId: result.registerId,
    );
  }

  void _copyFromPrevious(int index) {
    HapticFeedback.lightImpact();
    _notifier.copyFromPrevious(index);
  }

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
      await player.play();
    }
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

  void _leave() => popOrGo(context, '/recording/${widget.recordingId}');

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
        AppLocalizations.of(context).trim_atLeastOneSegment,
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

  Future<void> _stopPreview() async {
    unawaited(_previewSub?.cancel());
    _previewSub = null;
    await _player?.pause();
    if (mounted) setState(() => _playingSegment = null);
  }

  Future<void> _saveSplit() async {
    if (_saving) return;
    final recording = _state.recording;
    if (recording == null) return;
    if (!_state.decision.canSave) return;

    final l10n = AppLocalizations.of(context);
    final chosenMode = await (_state.decision.offersJoinChoice(isWeb: kIsWeb)
        ? showTrimSaveChoiceDialog(context)
        : _confirmSave(l10n));
    if (chosenMode == null || !mounted) return;

    // Block re-entry during the stop window before the notifier flips isSaving
    // (the original disabled the save button via setState before stopping).
    _saving = true;
    await _stopPreview();
    await _player?.stop();
    if (!mounted) return;

    final localeTag = Localizations.localeOf(context).toString();
    final outcome = await _notifier.saveSplit(
      isWeb: kIsWeb,
      localeTag: localeTag,
      mode: chosenMode,
    );
    if (!mounted) return;

    switch (outcome) {
      case TrimSaveSucceeded(
        :final mode,
        :final keptCount,
        :final excludedCount,
      ):
        // The local save path haptic-confirms; the server path never did.
        if (!kIsWeb) unawaited(HapticFeedback.mediumImpact());
        final msg = switch (mode) {
          TrimSaveMode.boostOnly => l10n.trim_boostApplied,
          TrimSaveMode.removeStretch => l10n.trim_stretchRemoved,
          TrimSaveMode.saveAsNew => l10n.trim_savedAsNewRecording,
          TrimSaveMode.split when excludedCount > 0 => l10n.trim_savedSegments(
            keptCount,
            excludedCount,
          ),
          TrimSaveMode.split => l10n.trim_splitInto(keptCount),
        };
        showQuickNotice(context, msg);
        if (context.canPop()) {
          context.pop(true);
        } else {
          context.go('/recordings');
        }
      case TrimSaveFailed(:final error):
        final friendly = friendlyErrorFor(error, l10n);
        showQuickNotice(
          context,
          l10n.trim_splitError(friendly),
          tone: QuickNoticeTone.failed,
        );
      case TrimSaveAborted():
        break;
    }
    _saving = false;
  }

  Future<TrimSaveMode?> _confirmSave(AppLocalizations l10n) async {
    final confirmed = await showAppDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.trim_saveConfirmTitle),
        content: Text(l10n.trim_saveConfirmBody(_state.keptCount)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.common_cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.common_save),
          ),
        ],
      ),
    );
    return confirmed == true ? _state.decision.mode : null;
  }

  String _fmtShort(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final state = ref.watch(trimEditorProvider(widget.recordingId));

    if (state.isLoading) {
      return Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: _leave),
          title: Text(l10n.trim_title),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    // Error takes precedence over not-found: a failed load leaves the recording
    // null, so checking not-found first would mask the real error (ENG-140 F21).
    final errorText =
        state.errorMessage ??
        (state.loadError != null
            ? friendlyErrorFor(state.loadError!, l10n)
            : null);
    if (errorText != null) {
      return Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: _leave),
          title: Text(l10n.trim_title),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(SpacingScale.s32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  LucideIcons.downloadCloud,
                  size: 48,
                  color: theme.colorScheme.secondary,
                ),
                const SizedBox(height: SpacingScale.s16),
                Text(
                  errorText,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (state.recording == null) {
      return Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: _leave),
          title: Text(l10n.trim_title),
        ),
        body: Center(child: Text(l10n.trim_notFound)),
      );
    }

    final colors = AppColors.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final hasSplits = state.splitPoints.isNotEmpty;

    final totalMs = state.totalDuration.inMilliseconds;
    final hasPosition =
        _transportPosition > Duration.zero || _isTransportPlaying;
    final double? playheadFraction = (hasPosition && totalMs > 0)
        ? (_transportPosition.inMilliseconds / totalMs).clamp(0.0, 1.0)
        : null;

    if (!ref.watch(isWebPlatformProvider)) {
      return Scaffold(
        body: SafeArea(
          bottom: false,
          child: PlaybackKeyHandler(
            onSpace: _toggleTransport,
            child: _buildPhoneBody(l10n, state, playheadFraction),
          ),
        ),
      );
    }

    final hasExclusion = state.decision.hasExclusion;
    final restoreAll = Pressable(
      onTap: () {
        HapticFeedback.lightImpact();
        _notifier.restoreAllExcluded();
      },
      child: Text(
        l10n.trim_restoreAll,
        style: theme.textTheme.labelSmall?.copyWith(color: colors.accent),
      ),
    );

    final actionBar = TrimActionBar(
      state: state,
      onCancel: _leave,
      onSave: _saveSplit,
      onConfirmRange: _excludeDraft == null || state.isSaving
          ? null
          : _confirmExcludeRange,
      onCancelRange: () => setState(() => _excludeDraft = null),
    );
    final segmentsList = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasSplits) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.trim_segments,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (hasExclusion) restoreAll,
            ],
          ),
          const SizedBox(height: SpacingScale.s8),
          ...List.generate(state.segmentCount, (i) {
            final isPlaying = _playingSegment == i;
            final isExcluded = state.excludedSegments.contains(i);
            final effGenre = state.effectiveGenre(i);
            final effSubcat = state.effectiveSubcategory(i);
            final effRegister = state.effectiveRegister(i);
            final subName = _subcategoryNameFor(l10n, effSubcat, effGenre);
            final regName = _registerNameFor(l10n, effRegister);
            final sig = state.sigForSegment(i);
            final hasSubcatOverride = state.segSubcatBySig.containsKey(sig);
            final hasRegOverride = state.segRegisterBySig.containsKey(sig);
            final hasGenreOverride = state.segGenreBySig.containsKey(sig);
            final genreName = hasGenreOverride
                ? _genreNameFor(l10n, effGenre)
                : null;
            final subDisplay = genreName != null
                ? (subName != null
                      ? '$genreName · $subName'
                      : '$genreName · ${l10n.trim_inheritLabel}')
                : subName;
            return Padding(
              padding: const EdgeInsets.only(bottom: SpacingScale.s8),
              child: SegmentCard(
                index: i,
                total: state.segmentCount,
                start: formatPositionCentis(state.segmentStart(i)),
                end: formatPositionCentis(state.segmentEnd(i)),
                duration: _fmtShort(state.segmentDuration(i)),
                isPlaying: isPlaying,
                isExcluded: isExcluded,
                onPlayPause: () => _previewSegment(i),
                onToggleExclude: () => _toggleExclude(i),
                colors: colors,
                isDark: isDark,
                subcategoryLabel: subDisplay,
                registerLabel: regName,
                inheritLabel: l10n.trim_inheritLabel,
                copyFromPreviousLabel: l10n.trim_copyFromPrevious,
                hasSubcategoryOverride: hasSubcatOverride || hasGenreOverride,
                hasRegisterOverride: hasRegOverride,
                canCopyFromPrevious: i > 0,
                onClassify: () => _openTaxonomySheet(i),
                onCopyFromPrevious: i > 0 ? () => _copyFromPrevious(i) : null,
              ),
            );
          }),
        ] else ...[
          if (hasExclusion)
            Align(alignment: Alignment.centerRight, child: restoreAll),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: SpacingScale.s24,
              vertical: SpacingScale.s32,
            ),
            decoration: BoxDecoration(
              border: Border.all(color: colors.border.withValues(alpha: 0.2)),
              borderRadius: BorderRadius.circular(RadiusScale.r16),
            ),
            child: Column(
              children: [
                Icon(
                  LucideIcons.splitSquareHorizontal,
                  size: 36,
                  color: colors.foreground.withValues(alpha: 0.2),
                ),
                const SizedBox(height: SpacingScale.s12),
                Text(
                  l10n.trim_instructions,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.foreground.withValues(alpha: 0.4),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: _leave),
        title: Text(l10n.trim_title),
        actions: [
          TextButton(
            onPressed: _leave,
            child: Text(
              l10n.common_cancel,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.foreground.withValues(alpha: 0.6),
              ),
            ),
          ),
        ],
      ),
      body: PlaybackKeyHandler(
        onSpace: _toggleTransport,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 700;

            if (isWide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(SpacingScale.s24),
                      child: _buildWaveformPanel(
                        l10n,
                        state,
                        hasSplits,
                        playheadFraction,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Column(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(
                              0,
                              SpacingScale.s24,
                              SpacingScale.s24,
                              SpacingScale.s16,
                            ),
                            child: segmentsList,
                          ),
                        ),
                        actionBar,
                      ],
                    ),
                  ),
                ],
              );
            }

            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: SpacingScale.s16,
                      vertical: SpacingScale.s16,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildWaveformPanel(
                          l10n,
                          state,
                          hasSplits,
                          playheadFraction,
                        ),
                        const SizedBox(height: SpacingScale.s20),
                        segmentsList,
                      ],
                    ),
                  ),
                ),
                actionBar,
              ],
            );
          },
        ),
      ),
    );
  }

  ExcludeRangeEditing? get _excludeEditing {
    final draft = _excludeDraft;
    if (draft == null) return null;
    return ExcludeRangeEditing(
      draft: draft,
      onChanged: (d) => setState(() => _excludeDraft = d),
    );
  }

  Widget _volumeSection(TrimEditorState state) => VolumeSection(
    step: VolumeStep.values.firstWhere((step) => step.gainDb == state.gainDb),
    onChanged: (step) {
      _notifier.setGain(step);
      _applyPreviewVolume();
    },
  );

  Widget _buildPhoneBody(
    AppLocalizations l10n,
    TrimEditorState state,
    double? playheadFraction,
  ) {
    final text = Theme.of(context).textTheme;
    final colors = AppColors.of(context);
    final recording = state.recording!;
    final locale = Localizations.localeOf(context).languageCode;
    final storyteller =
        recording.storytellerName ??
        ref
            .watch(storytellerNamesProvider)
            .valueOrNull?[recording.storytellerId];
    final name = recording.title?.trim() ?? '';
    final total = formatClock(state.totalDuration);
    final muted = text.bodyMedium!.copyWith(
      fontSize: 15,
      color: colors.secondary,
    );
    final time = text.bodyLarge!.copyWith(
      fontSize: 17,
      fontWeight: FontWeight.w600,
      color: colors.foreground,
    );

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 18),
            child: Column(
              spacing: 18,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Column(
                  spacing: 14,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: RoundButton.sign(
                        sign: Sign.plus,
                        turns: 0.125,
                        semanticLabel: l10n.common_close,
                        onPressed: _leave,
                        size: RoundButtonSize.small,
                        tone: RoundButtonTone.resting,
                      ),
                    ),
                    Text(
                      l10n.trim_cutTitle,
                      style: text.displayMedium!.copyWith(
                        color: colors.foreground,
                      ),
                    ),
                    Column(
                      spacing: 4,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name.isEmpty
                              ? formatDayAndTime(recording.recordedAt, locale)
                              : name,
                          style: time,
                        ),
                        Text(
                          '${storyteller ?? l10n.recordings_noStoryteller}'
                          ' · $total · ${l10n.trim_recordedOn(formatDayAndMonth(recording.recordedAt, locale))}',
                          style: muted,
                        ),
                      ],
                    ),
                  ],
                ),
                Row(
                  spacing: 14,
                  children: [
                    RoundButton.sign(
                      sign: _isTransportPlaying ? Sign.pause : Sign.play,
                      semanticLabel: _isTransportPlaying
                          ? l10n.a11y_pauseAudio
                          : l10n.trim_listen,
                      onPressed: _toggleTransport,
                      size: RoundButtonSize.player,
                    ),
                    Flexible(
                      child: Text.rich(
                        TextSpan(
                          text: formatClock(_transportPosition),
                          style: time,
                          children: [
                            TextSpan(
                              text: ' / $total',
                              style: time.copyWith(
                                fontWeight: FontWeight.w500,
                                color: colors.secondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                CutWaveCard(
                  bars: _waveformBars,
                  playheadFraction: playheadFraction ?? 0,
                  onSeek: _seekPlayheadTo,
                ),
                _volumeSection(state),
              ],
            ),
          ),
        ),
        ScreenFoot(
          children: [
            AppButton(
              label: l10n.common_save,
              onPressed: state.isSaving || !state.decision.canSave
                  ? null
                  : _saveSplit,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildWaveformPanel(
    AppLocalizations l10n,
    TrimEditorState state,
    bool hasSplits,
    double? playheadFraction,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EditTransportBar(
          isPlaying: _isTransportPlaying,
          position: _transportPosition,
          duration: state.totalDuration,
          onPlayPause: _toggleTransport,
        ),
        const SizedBox(height: SpacingScale.s8),
        Padding(
          padding: const EdgeInsets.only(bottom: SpacingScale.s8),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: kIsWeb ? 440 : double.infinity,
              ),
              child: _volumeSection(state),
            ),
          ),
        ),
        TrimWaveformPanel(
          waveformBars: _waveformBars,
          splitPoints: state.splitPoints,
          totalDuration: state.totalDuration,
          onSplitPointsChanged: _notifier.setSplitPoints,
          playingSegment: _playingSegment,
          excludedSegments: state.excludedSegments,
          excludedRanges: state.excludedRanges,
          excludeEditing: _excludeEditing,
          hasSplits: hasSplits,
          keptCount: state.keptCount,
          segmentCount: state.totalPartCount,
          totalDurationLabel: formatPositionCentis(state.totalDuration),
          totalDurationShortLabel: _fmtShort(state.totalDuration),
          playheadFraction: playheadFraction,
          onPlayheadSeek: _seekPlayheadTo,
          onSeekAndPlay: _seekAndPlay,
          onClearAll: () => _notifier.clearAllSplits(),
        ),
      ],
    );
  }
}
