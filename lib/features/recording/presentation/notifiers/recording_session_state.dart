enum StorageBannerSeverity { none, critical, forceStopped }

class StorageBand {
  const StorageBand(this.severity, [this.minutesLeft = 0]);

  final StorageBannerSeverity severity;
  final int minutesLeft;
}

enum FinalizationStage { idle, finalizing, combiningSegments, compressingAudio }

enum FinalizationErrorKind {
  /// On the device: the stop failed and «para salvar» does not list it.
  noSegments,

  /// Web-only: the MediaRecorder produced no blob URL.
  noAudio,

  /// Web-only: downloading the blob URL failed.
  downloadFailed,

  /// Web-only: the audio was read back fine, but browser storage refused to
  /// keep it (private browsing, storage blocked by policy, quota).
  storageUnavailable,

  /// Web-only: the browser ended capture before the person pressed stop, so
  /// there was never a blob to keep.
  captureInterrupted,

  /// On the device: the stop failed and «para salvar» lists the session.
  finalizationFailed,
}

enum RecordingStopErrorKind { finishProducedNoSegments, finalizationFailed }

class RecordingStopError {
  const RecordingStopError({
    required this.kind,
    required this.recoverable,
    this.technicalMessage,
  });

  final RecordingStopErrorKind kind;
  final bool recoverable;
  final String? technicalMessage;
}

class RecordingState {
  final bool isRecording;
  final bool isPaused;
  final Duration elapsed;
  final String? currentGenreId;
  final String? currentSubcategoryId;
  final Stream<double>? amplitudeStream;
  final String? sessionId;
  final Duration? lastCheckpointAt;
  final bool showCheckpointToast;
  final StorageBand storageBand;
  final RecordingResult? autoStoppedResult;
  final FinalizationStage finalizationStage;
  final FinalizationErrorKind? finalizationErrorKind;
  final bool finalizationDegraded;
  final bool isPendingResume;
  final bool wasResumedSession;
  final bool microphoneRefused;
  final String? currentGenreName;
  final String? currentSubcategoryName;
  final RecordingStopError? lastStopError;

  bool get isInProgress => isRecording || isPaused;

  const RecordingState({
    this.isRecording = false,
    this.isPaused = false,
    this.elapsed = Duration.zero,
    this.currentGenreId,
    this.currentSubcategoryId,
    this.amplitudeStream,
    this.sessionId,
    this.lastCheckpointAt,
    this.showCheckpointToast = false,
    this.storageBand = const StorageBand(StorageBannerSeverity.none),
    this.autoStoppedResult,
    this.finalizationStage = FinalizationStage.idle,
    this.finalizationErrorKind,
    this.finalizationDegraded = false,
    this.isPendingResume = false,
    this.wasResumedSession = false,
    this.microphoneRefused = false,
    this.currentGenreName,
    this.currentSubcategoryName,
    this.lastStopError,
  });

  bool get isFinalizing => finalizationStage != FinalizationStage.idle;
  bool get hasFinalizationError => finalizationErrorKind != null;

  RecordingState copyWith({
    bool? isRecording,
    bool? isPaused,
    Duration? elapsed,
    String? currentGenreId,
    String? currentSubcategoryId,
    Stream<double>? amplitudeStream,
    String? sessionId,
    Duration? lastCheckpointAt,
    bool? showCheckpointToast,
    StorageBand? storageBand,
    RecordingResult? autoStoppedResult,
    FinalizationStage? finalizationStage,
    FinalizationErrorKind? finalizationErrorKind,
    bool? finalizationDegraded,
    bool? isPendingResume,
    bool? wasResumedSession,
    bool? microphoneRefused,
    String? currentGenreName,
    String? currentSubcategoryName,
    RecordingStopError? lastStopError,
    bool clearGenreId = false,
    bool clearSubcategoryId = false,
    bool clearAmplitudeStream = false,
    bool clearSessionId = false,
    bool clearLastCheckpoint = false,
    bool clearAutoStoppedResult = false,
    bool clearFinalizationError = false,
    bool clearLastStopError = false,
  }) {
    return RecordingState(
      isRecording: isRecording ?? this.isRecording,
      isPaused: isPaused ?? this.isPaused,
      elapsed: elapsed ?? this.elapsed,
      currentGenreId: clearGenreId
          ? null
          : (currentGenreId ?? this.currentGenreId),
      currentSubcategoryId: clearSubcategoryId
          ? null
          : (currentSubcategoryId ?? this.currentSubcategoryId),
      amplitudeStream: clearAmplitudeStream
          ? null
          : (amplitudeStream ?? this.amplitudeStream),
      sessionId: clearSessionId ? null : (sessionId ?? this.sessionId),
      lastCheckpointAt: clearLastCheckpoint
          ? null
          : (lastCheckpointAt ?? this.lastCheckpointAt),
      showCheckpointToast: showCheckpointToast ?? this.showCheckpointToast,
      storageBand: storageBand ?? this.storageBand,
      autoStoppedResult: clearAutoStoppedResult
          ? null
          : (autoStoppedResult ?? this.autoStoppedResult),
      finalizationStage: finalizationStage ?? this.finalizationStage,
      finalizationErrorKind: clearFinalizationError
          ? null
          : (finalizationErrorKind ?? this.finalizationErrorKind),
      finalizationDegraded: finalizationDegraded ?? this.finalizationDegraded,
      isPendingResume: isPendingResume ?? this.isPendingResume,
      wasResumedSession: wasResumedSession ?? this.wasResumedSession,
      microphoneRefused: microphoneRefused ?? this.microphoneRefused,
      currentGenreName: clearGenreId
          ? null
          : (currentGenreName ?? this.currentGenreName),
      currentSubcategoryName: clearSubcategoryId
          ? null
          : (currentSubcategoryName ?? this.currentSubcategoryName),
      lastStopError: clearLastStopError
          ? null
          : (lastStopError ?? this.lastStopError),
    );
  }
}

class RecordingResult {
  final String filePath;
  final double durationSeconds;
  final String format;

  /// The recording session this audio came from, when there is one (ENG-518).
  ///
  /// It is the thread the confirmation form pulls to park a recording the
  /// person walks away from instead of deleting it. Since ENG-519 slice 1 the
  /// browser fills it too — its capture opens a session row and anchors it to
  /// the storage key. Null is still a real answer, not a missing value: a
  /// capture that produced no durable audio has nothing to park.
  final String? sessionId;

  final bool degraded;

  const RecordingResult({
    required this.filePath,
    required this.durationSeconds,
    this.format = 'm4a',
    this.sessionId,
    this.degraded = false,
  });
}

enum NoiseSensitivity { low, medium, high }
