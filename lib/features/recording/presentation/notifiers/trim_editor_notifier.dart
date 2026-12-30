import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

import '../../../../core/auth/auth_notifier.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../shared/utils/recording_title.dart';
import '../../../sync/data/providers.dart';
import '../../../sync/presentation/notifiers/sync_notifier.dart';
import '../../data/providers.dart';
import '../../data/repositories/local_recording_repository.dart';
import '../../data/server_to_recording_entity.dart';
import '../../data/services/joined_audio_exporter.dart';
import '../../data/services/local_segment_exporter.dart';
import '../../data/services/recording_boost_persister.dart';
import '../../data/services/recording_save_as_new_persister.dart';
import '../../data/services/recording_split_persister.dart';
import '../../data/services/recording_trash.dart';
import '../../domain/audible_gain.dart';
import '../../domain/entities/local_recording_entity.dart';
import '../../domain/entities/split_segment_request.dart';
import '../../domain/entities/split_status.dart';
import '../../domain/repositories/recording_api_repository.dart';
import '../../domain/volume_step.dart';
import '../exclude_range_draft.dart';
import '../excluded_range.dart';
import '../trim_edit_decision.dart';
import '../trim_load_error.dart';
import 'trim_editor_state.dart';

/// What a [TrimEditorNotifier.saveSplit] resolved to. The notifier is headless
/// (no BuildContext), so it returns the data the widget needs to show the right
/// snackbar and navigate, instead of doing it itself.
sealed class TrimSaveOutcome {
  const TrimSaveOutcome();
}

class TrimSaveSucceeded extends TrimSaveOutcome {
  const TrimSaveSucceeded({
    required this.mode,
    required this.keptCount,
    required this.excludedCount,
    this.recordingIds = const [],
  });

  final TrimSaveMode mode;
  final int keptCount;
  final int excludedCount;
  final List<String> recordingIds;
}

class TrimSaveStillRunning extends TrimSaveOutcome {
  const TrimSaveStillRunning();
}

class TrimSaveAborted extends TrimSaveOutcome {
  const TrimSaveAborted();
}

class TrimSaveFailed extends TrimSaveOutcome {
  const TrimSaveFailed(this.error);
  final Object error;
}

final trimEditorProvider = NotifierProvider.autoDispose
    .family<TrimEditorNotifier, TrimEditorState, String>(
      TrimEditorNotifier.new,
    );

class TrimEditorNotifier
    extends AutoDisposeFamilyNotifier<TrimEditorState, String> {
  static final _log = Logger('TrimEditorNotifier');
  bool _disposed = false;

  @override
  TrimEditorState build(String arg) {
    // Riverpod 2.6.1 has no ref.mounted; flag dispose so post-await writes bail
    // instead of mutating a disposed (autoDispose) notifier.
    ref.onDispose(() => _disposed = true);
    return const TrimEditorState();
  }

  LocalRecordingRepository get _localRepo =>
      ref.read(localRecordingRepositoryProvider);
  RecordingApiRepository get _apiRepo =>
      ref.read(recordingApiRepositoryProvider);
  LocalSegmentExporter get _exporter => ref.read(localSegmentExporterProvider);
  RecordingSplitPersisterFactory get _persisterFactory =>
      ref.read(recordingSplitPersisterProvider);
  RecordingBoostPersisterFactory get _boostPersisterFactory =>
      ref.read(recordingBoostPersisterProvider);
  JoinedAudioExporter get _joiner => ref.read(joinedAudioExporterProvider);

  /// Resolves the recording only. The widget owns the player, the file-
  /// availability check and the waveform/duration, finishing the load via
  /// [setUnavailable] or [completeLoad] (which is why a resolved recording
  /// keeps `isLoading` true here).
  Future<void> load({required bool isWeb}) async {
    state = state.copyWith(
      isLoading: true,
      clearUnavailable: true,
      clearLoadError: true,
    );

    LocalRecordingEntity? recording;
    if (isWeb) {
      try {
        final server = await _apiRepo.getRecording(arg);
        if (_disposed) return;
        recording = serverRecordingToEntity(server);
      } catch (e, st) {
        if (_disposed) return;
        if (_handleServerLoadError(e, st)) return;
      }
    } else {
      recording = await _localRepo.getRecordingEntityById(arg);
      if (_disposed) return;
      recording ??= await _localRepo.getRecordingEntityByServerId(arg);
      if (_disposed) return;
      if (recording == null) {
        try {
          final server = await _apiRepo.getRecording(arg);
          if (_disposed) return;
          recording = serverRecordingToEntity(server);
        } catch (e, st) {
          if (_disposed) return;
          if (_handleServerLoadError(e, st)) return;
        }
      }
    }

    if (recording == null) {
      state = state.copyWith(isLoading: false);
      return;
    }
    state = state.copyWith(recording: recording);
  }

  /// A caught load error is "not found" only for a genuine 404; everything else
  /// surfaces as a real error (ENG-140 F21). Returns true when the caller should
  /// stop (error stored); false for a 404 so it falls through to not-found.
  bool _handleServerLoadError(Object e, StackTrace st) {
    _log.warning('server lookup failed for $arg', e, st);
    if (isRecordingNotFound(e)) return false;
    state = state.copyWith(isLoading: false, loadError: e);
    return true;
  }

  /// The widget's player/availability check found the audio missing.
  void setUnavailable(TrimUnavailable why) {
    if (_disposed) return;
    state = state.copyWith(unavailable: why, isLoading: false);
  }

  /// The widget finished wiring the player and resolved the total duration.
  void completeLoad({
    required Duration totalDuration,
    List<double> bars = const [],
  }) {
    if (_disposed) return;
    state = state.copyWith(
      totalDuration: totalDuration,
      bars: bars,
      isLoading: false,
    );
  }

  /// Player/waveform setup threw after the row resolved; drop back to the
  /// not-found state, matching the screen's original outer-catch behaviour
  /// (the recording was only committed on a fully successful load).
  void loadFailed() {
    if (_disposed) return;
    state = state.copyWith(clearRecording: true, isLoading: false);
  }

  void setSplitPoints(List<double> points) {
    final previousBoundaries = state.boundaries;
    final newBoundaries = [
      0.0,
      ...[...points]..sort(),
      1.0,
    ];
    state = state.copyWith(
      splitPoints: points,
      excludedSegments: remapExcludedSegments(
        state.excludedSegments,
        previousBoundaries,
        newBoundaries,
      ),
      segGenreBySig: remapTaxonomyBySig(
        state.segGenreBySig,
        previousBoundaries,
        newBoundaries,
      ),
      segSubcatBySig: remapTaxonomyBySig(
        state.segSubcatBySig,
        previousBoundaries,
        newBoundaries,
      ),
      segRegisterBySig: remapTaxonomyBySig(
        state.segRegisterBySig,
        previousBoundaries,
        newBoundaries,
      ),
    );
  }

  void divideAt(Duration playhead) {
    if (!state.canDivideAt(playhead)) return;
    setSplitPoints([
      ...state.splitPoints,
      playhead.inMilliseconds / state.totalDuration.inMilliseconds,
    ]);
  }

  void undoLastDivision() {
    final counted = state.countedSplits;
    final last = state.splitPoints.lastIndexWhere(counted.contains);
    if (last < 0) return;
    setSplitPoints([...state.splitPoints]..removeAt(last));
  }

  /// Returns false when the "at least one segment" guard blocks the exclusion
  /// (the widget surfaces the snackbar); state is mutated only when it returns
  /// true.
  bool toggleExclude(int index) {
    final updated = Set<int>.from(state.excludedSegments);
    if (!updated.remove(index)) updated.add(index);
    return _applyIfSomethingStaysKept(
      state.copyWith(excludedSegments: updated),
    );
  }

  bool confirmExcludedRange({
    required double startFraction,
    required double endFraction,
  }) {
    final minGap = minSplitGapFraction(state.totalDuration);
    final points = [
      ...boundaryPointsOf(state.splitPoints, state.excludedRanges),
      state.startFraction,
      state.endFraction,
    ];
    final start = snapToBoundary(startFraction, points, minGap);
    final end = snapToBoundary(endFraction, points, minGap);
    if (end <= start) return true;
    return _applyIfSomethingStaysKept(
      state.copyWith(
        excludedRanges: [
          ...state.excludedRanges,
          ExcludedRange(startFraction: start, endFraction: end),
        ],
      ),
    );
  }

  void bringBack(ExcludedRange stretch) {
    state = state.copyWith(
      excludedRanges: [
        for (final r in state.excludedRanges)
          if (r.endFraction < stretch.startFraction ||
              r.startFraction > stretch.endFraction)
            r,
      ],
    );
  }

  void setStart(double fraction) {
    final latest = state.endFraction - minSplitGapFraction(state.totalDuration);
    _applyIfSomethingStaysKept(
      state.copyWith(
        startFraction: _snapToRangeEdge(
          fraction,
        ).clamp(0.0, math.max(0.0, latest)),
      ),
    );
  }

  void setEnd(double fraction) {
    final earliest =
        state.startFraction + minSplitGapFraction(state.totalDuration);
    _applyIfSomethingStaysKept(
      state.copyWith(
        endFraction: _snapToRangeEdge(
          fraction,
        ).clamp(math.min(1.0, earliest), 1.0),
      ),
    );
  }

  double _snapToRangeEdge(double fraction) => snapToBoundary(
    fraction,
    boundaryPointsOf(state.splitPoints, state.excludedRanges),
    minSplitGapFraction(state.totalDuration),
  );

  bool _applyIfSomethingStaysKept(TrimEditorState next) {
    if (next.divisionParts.every((p) => p.out)) return false;
    state = next;
    return true;
  }

  void setSegmentTaxonomy({
    required int index,
    required String? genreId,
    required String? subcategoryId,
    required String? registerId,
  }) {
    final sig = state.sigForSegment(index);
    state = state.copyWith(
      segGenreBySig: {...state.segGenreBySig, sig: genreId},
      segSubcatBySig: {...state.segSubcatBySig, sig: subcategoryId},
      segRegisterBySig: {...state.segRegisterBySig, sig: registerId},
    );
  }

  void copyFromPrevious(int index) {
    if (index <= 0) return;
    final previousSig = state.sigForSegment(index - 1);
    final currentSig = state.sigForSegment(index);

    final prevGenre = state.segGenreBySig.containsKey(previousSig)
        ? state.segGenreBySig[previousSig]
        : null;
    final prevSub = state.segSubcatBySig.containsKey(previousSig)
        ? state.segSubcatBySig[previousSig]
        : state.recording?.subcategoryId;
    final prevReg = state.segRegisterBySig.containsKey(previousSig)
        ? state.segRegisterBySig[previousSig]
        : state.recording?.registerId;

    state = state.copyWith(
      segGenreBySig: {...state.segGenreBySig, currentSig: prevGenre},
      segSubcatBySig: {...state.segSubcatBySig, currentSig: prevSub},
      segRegisterBySig: {...state.segRegisterBySig, currentSig: prevReg},
    );
  }

  void sameAsRecording(int index) {
    final sig = state.sigForSegment(index);
    state = state.copyWith(
      segGenreBySig: {...state.segGenreBySig}..remove(sig),
      segSubcatBySig: {...state.segSubcatBySig}..remove(sig),
      segRegisterBySig: {...state.segRegisterBySig}..remove(sig),
    );
  }

  void classifyAllLike(int index) {
    final source = state.sigForSegment(index);
    final sigs = [
      for (var i = 0; i < state.segmentCount; i++) state.sigForSegment(i),
    ];
    Map<String, String?> spread(Map<String, String?> bySig) => {
      if (bySig.containsKey(source))
        for (final sig in sigs) sig: bySig[source],
    };
    state = state.copyWith(
      segGenreBySig: spread(state.segGenreBySig),
      segSubcatBySig: spread(state.segSubcatBySig),
      segRegisterBySig: spread(state.segRegisterBySig),
    );
  }

  void setGain(VolumeStep step) {
    state = state.copyWith(gainDb: step.gainDb);
  }

  void joinAll() {
    state = state.copyWith(
      splitPoints: const [],
      excludedSegments: const {},
      excludedRanges: const [],
      segGenreBySig: const {},
      segSubcatBySig: const {},
      segRegisterBySig: const {},
    );
  }

  Future<TrimSaveOutcome> saveSplit({
    required bool isWeb,
    required String localeTag,
    TrimSaveMode? mode,
    bool withDivisions = true,
  }) async {
    final recording = state.recording;
    if (recording == null) return const TrimSaveAborted();
    final decision = withDivisions ? state.decision : state.cutDecision;
    if (!decision.canSave) return const TrimSaveAborted();

    final saveMode = isWeb
        ? decision.mode
        : decision.localModeFor(mode ?? decision.mode);
    final parts = decision.keptParts;
    final keptCount = parts.length;
    final excludedCount = withDivisions
        ? state.excludedStretchCount
        : mergedRanges(decision.removedRanges).length;

    final awaitSplit = _splitAwaiter(recording, saveMode, excludedCount);
    state = state.copyWith(isSaving: true);
    try {
      if (isWeb) {
        await _saveServerSide(recording);
        return await awaitSplit();
      }
      final recordingIds = await _saveLocally(
        recording,
        localeTag,
        saveMode,
        parts,
      );
      return TrimSaveSucceeded(
        mode: saveMode,
        keptCount: keptCount,
        excludedCount: excludedCount,
        recordingIds: recordingIds,
      );
    } on Object catch (e) {
      if (!_disposed) state = state.copyWith(isSaving: false);
      return TrimSaveFailed(e);
    }
  }

  Future<TrimSaveOutcome> saveParts({required String localeTag}) async {
    final recording = state.recording;
    final parts = state.divisionParts;
    final kept = [
      for (final part in parts)
        if (!part.out) _partSpec(part),
    ];
    if (recording == null || kept.isEmpty) return const TrimSaveAborted();

    state = state.copyWith(isSaving: true);
    try {
      final save = _localSave(recording, localeTag);
      final specs = await _exporter(
        _exportRequest(save, kept, boostOnly: false),
      );
      await save.splitInto(specs);
      return TrimSaveSucceeded(
        mode: TrimSaveMode.split,
        keptCount: kept.length,
        excludedCount: parts.length - kept.length,
      );
    } on Object catch (e) {
      if (!_disposed) state = state.copyWith(isSaving: false);
      return TrimSaveFailed(e);
    }
  }

  SegmentExportSpec _partSpec(DivisionPart part) {
    final pieces = part.kept;
    return _keptSpec(
      KeptPart(
        segmentIndex: pieces.first.segmentIndex,
        startFraction: pieces.first.startFraction,
        endFraction: pieces.last.endFraction,
      ),
      removed: [
        for (var i = 1; i < pieces.length; i++)
          KeptRange(
            startSeconds: _seconds(state.partEnd(pieces[i - 1])),
            endSeconds: _seconds(state.partStart(pieces[i])),
          ),
      ],
    );
  }

  SegmentExportSpec _keptSpec(
    KeptPart part, {
    List<KeptRange> removed = const [],
  }) => SegmentExportSpec(
    startSeconds: _seconds(state.partStart(part)),
    endSeconds: _seconds(state.partEnd(part)),
    genreOverride: state.effectiveGenre(part.segmentIndex),
    subcategoryOverride: state.effectiveSubcategory(part.segmentIndex),
    registerOverride: state.effectiveRegister(part.segmentIndex),
    removed: removed,
  );

  Future<TrimSaveOutcome?> resumeServerSave() async {
    final recording = state.recording;
    if (recording == null) return null;
    final awaitSplit = _splitAwaiter(
      recording,
      state.decision.mode,
      state.excludedStretchCount,
    );
    try {
      final status = await _apiRepo.splitStatus(
        recording.serverId ?? recording.id,
      );
      if (status.state case SplitState.failed || SplitState.notStarted) {
        return null;
      }
      if (!_disposed) state = state.copyWith(isSaving: true);
      return await awaitSplit();
    } on Object catch (e) {
      if (!_disposed) state = state.copyWith(isSaving: false);
      return TrimSaveFailed(e);
    }
  }

  Future<TrimSaveOutcome> Function() _splitAwaiter(
    LocalRecordingEntity recording,
    TrimSaveMode mode,
    int excludedCount,
  ) {
    final serverId = recording.serverId ?? recording.id;
    final read = _apiRepo.splitStatus;
    final wait = ref.read(splitWaitProvider);
    return () async {
      for (var asked = 0; asked < wait.asks; asked++) {
        await Future<void>.delayed(wait.every);
        if (_disposed) return const TrimSaveAborted();
        final SplitStatus status;
        try {
          status = await read(serverId);
        } on AppException catch (e, st) {
          if (!e.retryable) rethrow;
          _log.warning('split status of $serverId unread', e, st);
          continue;
        }
        switch (status.state) {
          case SplitState.done:
            return TrimSaveSucceeded(
              mode: mode,
              keptCount: status.partIds.length,
              excludedCount: excludedCount,
              recordingIds: status.partIds,
            );
          case SplitState.failed:
            if (!_disposed) state = state.copyWith(isSaving: false);
            return TrimSaveFailed(StateError('split of $serverId failed'));
          case SplitState.running || SplitState.notStarted:
            continue;
        }
      }
      return const TrimSaveStillRunning();
    };
  }

  Future<void> _saveServerSide(LocalRecordingEntity recording) async {
    final apiRepo = _apiRepo;
    final serverId = recording.serverId ?? recording.id;
    final kept = state.keptSegmentIndices;
    final hasGain = isAudibleGain(state.gainDb);

    final segments = kept.map((i) {
      final effGenre = state.effectiveGenre(i);
      final effSubcat = state.effectiveSubcategory(i);
      final effRegister = state.effectiveRegister(i);
      return SplitSegmentRequest(
        startSeconds: state.segmentStart(i).inMilliseconds / 1000.0,
        endSeconds: state.segmentEnd(i).inMilliseconds / 1000.0,
        genreId: effGenre.isNotEmpty ? effGenre : null,
        subcategoryId: (effSubcat != null && effSubcat.isNotEmpty)
            ? effSubcat
            : null,
        registerId: (effRegister != null && effRegister.isNotEmpty)
            ? effRegister
            : null,
        gainDb: hasGain ? state.gainDb : null,
      );
    }).toList();

    await apiRepo.splitRecording(serverId: serverId, segments: segments);
  }

  Future<List<String>> _saveLocally(
    LocalRecordingEntity recording,
    String localeTag,
    TrimSaveMode mode,
    List<KeptPart> parts,
  ) async {
    // Capture every dependency before the first await: the notifier is
    // autoDispose, so reading ref after a suspension could throw, yet the save
    // must still commit even if the user navigates away mid-export.
    final save = _localSave(recording, localeTag);
    final specs = [for (final part in parts) _keptSpec(part)];
    switch (mode) {
      case TrimSaveMode.removeStretch:
        final joined = await _joiner(_joinRequest(recording, parts));
        await save.replaceAudio(joined);
      case TrimSaveMode.saveAsNew:
        final joined = await _joiner(_joinRequest(recording, parts));
        return [await save.addAsNewRecording(joined)];
      case TrimSaveMode.boostOnly:
        final boosted = await _exporter(
          _exportRequest(save, specs, boostOnly: true),
        );
        await save.replaceAudio(
          EditedAudio(
            localFilePath: boosted.single.localFilePath,
            durationSeconds: boosted.single.durationSeconds,
            fileSizeBytes: boosted.single.fileSizeBytes,
          ),
        );
      case TrimSaveMode.split:
        final exported = await _exporter(
          _exportRequest(save, specs, boostOnly: false),
        );
        await save.splitInto(exported);
    }
    return const [];
  }

  _LocalSave _localSave(
    LocalRecordingEntity recording,
    String localeTag,
  ) => _LocalSave(
    recording: recording,
    originalTitle: recording.title ?? defaultRecordingTitle(locale: localeTag),
    localRepo: _localRepo,
    editedBy: ref.read(authNotifierProvider).currentUser?.id,
    triggerUpload: ref.read(syncNotifierProvider.notifier).processQueue,
    boostPersisterFactory: _boostPersisterFactory,
    saveAsNewPersisterFactory: ref.read(recordingSaveAsNewPersisterProvider),
    splitPersisterFactory: _persisterFactory,
    stopUpload: ref.read(syncEngineProvider).stopUpload,
  );

  JoinKeptRangesRequest _joinRequest(
    LocalRecordingEntity recording,
    List<KeptPart> parts,
  ) => JoinKeptRangesRequest(
    sourceFilePath: recording.localFilePath,
    keptRanges: [
      for (final part in parts)
        KeptRange(
          startSeconds: state.partStart(part).inMilliseconds / 1000.0,
          endSeconds: state.partEnd(part).inMilliseconds / 1000.0,
        ),
    ],
    gainDb: state.gainDb,
  );

  ExportLocalSegmentsRequest _exportRequest(
    _LocalSave save,
    List<SegmentExportSpec> segments, {
    required bool boostOnly,
  }) => ExportLocalSegmentsRequest(
    sourceFilePath: save.recording.localFilePath,
    segments: segments,
    gainDb: state.gainDb,
    boostOnly: boostOnly,
    originalTitle: save.originalTitle,
    parentGenreId: save.recording.genreId,
  );
}

double _seconds(Duration d) => d.inMilliseconds / 1000.0;

class _LocalSave {
  const _LocalSave({
    required this.recording,
    required this.originalTitle,
    required this.localRepo,
    required this.editedBy,
    required this.triggerUpload,
    required this.boostPersisterFactory,
    required this.saveAsNewPersisterFactory,
    required this.splitPersisterFactory,
    required this.stopUpload,
  });

  final LocalRecordingEntity recording;
  final String originalTitle;
  final LocalRecordingRepository localRepo;
  final String? editedBy;
  final Future<void> Function() triggerUpload;
  final RecordingBoostPersisterFactory boostPersisterFactory;
  final RecordingSaveAsNewPersisterFactory saveAsNewPersisterFactory;
  final RecordingSplitPersisterFactory splitPersisterFactory;
  final void Function(String recordingId) stopUpload;

  // The recording keeps its identity and only its audio changes (ENG-402): its
  // own persister, never the split's, so no remote delete can reach a
  // recording that was never replaced.
  Future<void> replaceAudio(EditedAudio audio) =>
      boostPersisterFactory(
        localRepo: localRepo,
        triggerUpload: triggerUpload,
        trashPrevious: (r) => RecordingTrash.putInTrash(
          sourcePath: r.localFilePath,
          metadata: _trashMetadata(r, replacedBy: audio.localFilePath),
        ),
      ).persist(
        recording: recording,
        newFilePath: audio.localFilePath,
        newDurationSeconds: audio.durationSeconds,
        newFileSizeBytes: audio.fileSizeBytes,
        newFormat: audio.format,
        editedBy: editedBy,
      );

  Future<void> splitInto(List<SplitSegmentSpec> segments) =>
      splitPersisterFactory(
        localRepo: localRepo,
        stopUpload: stopUpload,
        triggerUpload: triggerUpload,
        trashParent: (parent) => RecordingTrash.putInTrash(
          sourcePath: parent.localFilePath,
          metadata: _trashMetadata(parent),
        ),
      ).persist(parent: recording, segments: segments, maker: editedBy);

  Future<String> addAsNewRecording(EditedAudio audio) =>
      saveAsNewPersisterFactory(
        localRepo: localRepo,
        triggerUpload: triggerUpload,
      ).persist(
        original: recording,
        originalTitle: originalTitle,
        audio: audio,
      );
}

Map<String, dynamic> _trashMetadata(
  LocalRecordingEntity r, {
  String? replacedBy,
}) => {
  'id': r.id,
  'title': r.title,
  'description': r.description,
  'projectId': r.projectId,
  'genreId': r.genreId,
  'subcategoryId': r.subcategoryId,
  'registerId': r.registerId,
  'secondaryGenreId': r.secondaryGenreId,
  'secondarySubcategoryId': r.secondarySubcategoryId,
  'secondaryRegisterId': r.secondaryRegisterId,
  'storytellerId': r.storytellerId,
  'userId': r.userId,
  'durationSeconds': r.durationSeconds,
  'fileSizeBytes': r.fileSizeBytes,
  'format': r.format,
  'serverId': r.serverId,
  'gcsUrl': r.gcsUrl,
  'recordedAt': r.recordedAt.toIso8601String(),
  'replacedBy': ?replacedBy,
};
