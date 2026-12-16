import 'dart:async';
import 'dart:io' show File, FileSystemException, Platform;
import 'dart:math' as math;

import 'package:audio_session/audio_session.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:logging/logging.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/auth/auth_notifier.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/l10n/locale_provider.dart';
import '../../../../core/observability/error_reporter.dart';
import '../../../../core/platform/apple_browser.dart';
import '../../../../core/platform/disk_space.dart' as disk_space;
import '../../../../core/platform/file_ops.dart' as file_ops;
import '../../../../core/platform/recording_active_flag.dart';
import '../../../../core/web/leave_warning.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/format.dart' as fmt;
import '../../../project/presentation/notifiers/project_notifier.dart';
import '../../data/providers.dart';
import '../../data/repositories/recording_session_repository.dart'
    show isContinued;
import '../../data/services/audio_path_resolver.dart';
import '../../data/services/recording_concat_service.dart';
import '../../data/services/recording_finalization_service.dart';
import '../../data/services/recording_foreground_service.dart';
import '../../data/services/recording_live_activity.dart';
import '../../data/services/recording_notification.dart';
import '../../data/services/recording_trash.dart';
import '../../data/services/recovery_coordinator.dart';
import '../../data/services/segment_paths.dart';
import '../../data/services/segmented_recorder.dart';
import '../../data/services/session_audio.dart';
import '../../data/services/session_recovery.dart';
import '../../data/services/storage_guard.dart';
import '../../data/supported_audio_formats.dart';
import 'input_device_notifier.dart';
import 'recording_session_state.dart';
import 'single_flight_runner.dart';

const _kNoiseSensitivityKey = 'noise_sensitivity';

final noiseSensitivityProvider =
    AsyncNotifierProvider<NoiseSensitivityNotifier, NoiseSensitivity>(
      NoiseSensitivityNotifier.new,
    );

class NoiseSensitivityNotifier extends AsyncNotifier<NoiseSensitivity> {
  @override
  Future<NoiseSensitivity> build() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_kNoiseSensitivityKey);
      return NoiseSensitivity.values.firstWhere(
        (value) => value.name == saved,
        orElse: () => NoiseSensitivity.medium,
      );
    } on Exception {
      return NoiseSensitivity.medium;
    }
  }

  Future<void> choose(NoiseSensitivity value) async {
    state = AsyncData(value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kNoiseSensitivityKey, value.name);
  }
}

final storageGuardProvider = Provider<StorageGuard>((_) => StorageGuard());

final recordingConcatServiceProvider = Provider<RecordingConcatService>(
  (_) => RecordingConcatService(),
);

final recordingFinalizationServiceProvider =
    Provider<RecordingFinalizationService>((ref) {
      return RecordingFinalizationService(
        concat: ref.watch(recordingConcatServiceProvider),
        reporter: ref.watch(errorReporterProvider),
      );
    });

final recordingForegroundServiceProvider = Provider<RecordingForegroundService>(
  (_) => RecordingForegroundService(),
);

/// Injectable so the browser capture path can be driven in VM tests, where
/// `kIsWeb` is always false.
final isWebPlatformProvider = Provider<bool>((_) => kIsWeb);

final webStopwatchProvider = Provider<Stopwatch Function()>(
  (_) => Stopwatch.new,
);

final leaveWarningProvider = Provider<void Function(bool)>(
  (_) => setLeaveWarning,
);

final isAppleBrowserProvider = Provider<bool>((_) => isAppleBrowser());

/// Injectable web recorder, so a browser that ends capture on its own — the
/// microphone taken by another tab or app, the default device changing — can
/// be reproduced without a browser.
final webAudioRecorderFactoryProvider = Provider<AudioRecorder Function()>(
  (_) => AudioRecorder.new,
);

final webStorageProbeProvider = Provider<Future<bool> Function()>(
  (_) => file_ops.keepsTestFile,
);

final webFreeBytesProvider = Provider<Future<int?> Function()>(
  (_) => disk_space.getReportedFreeBytes,
);

final recordingSessionNotifierProvider =
    NotifierProvider<RecordingSessionNotifier, RecordingState>(
      RecordingSessionNotifier.new,
    );

final pendingRecordingDecisionProvider = StateProvider<RecordingResult?>(
  (_) => null,
);

final takeAskedProvider = StateProvider<bool>((_) => false);

typedef Discarded = ({String sessionId, bool newPart});

typedef GivenBack = ({RecordingResult? form, bool keptForLater});

class RecordingSessionNotifier extends Notifier<RecordingState> {
  static final _log = Logger('RecordingSessionNotifier');

  SegmentedRecorder? _segRecorder;
  AudioRecorder? _webRecorder;
  String? _webPendingKey;
  late String _webFormat;

  /// A linha de sessão aberta por [_startWeb], lida no stop para ancorá-la ao
  /// áudio. Fica fora do estado porque o stop limpa o estado antes de os bytes
  /// estarem escritos.
  String? _webSessionId;
  Timer? _elapsedTimer;
  Stopwatch? _webStopwatch;
  StreamController<double>? _webAmplitudeController;
  StreamSubscription<Amplitude>? _webAmplitudeSub;
  StreamSubscription<RecordState>? _webStateSub;
  bool _liveActivityActive = false;
  StreamSubscription<dynamic>? _liveActivityUrlSub;
  AppLocalizations? _cachedL10n;
  String? _pendingResumeSessionId;
  RecordingSession? _finishedBefore;
  List<String>? _pendingResumeSegmentPaths;
  Duration? _pendingResumeDuration;
  bool _isStopping = false;
  Future<bool>? _startInFlight;
  Future<void>? _resumeInFlight;
  bool _resumeWanted = false;
  final List<bool Function()> _startStillWanted = [];

  // Coalesce the 1 Hz platform updates so a slow channel call can't stack, and
  // surface their errors instead of dropping the fire-and-forget futures.
  late final ErrorReporter _platformReporter = ref.read(errorReporterProvider);
  late final SingleFlightRunner _fgUpdateRunner = SingleFlightRunner(
    _updateForegroundNotification,
    onError: (e, st) => _platformReporter.reportError(e, st),
  );
  late final SingleFlightRunner _liveActivityRunner = SingleFlightRunner(
    _updateLiveActivity,
    onError: (e, st) => _platformReporter.reportError(e, st),
  );

  @override
  RecordingState build() {
    ref.onDispose(_cleanup);
    final warnOnLeave = ref.read(leaveWarningProvider);
    listenSelf(
      (_, next) => warnOnLeave(next.isInProgress || next.isFinalizing),
    );
    return const RecordingState();
  }

  Future<StorageCheck<PreStartSeverity>> checkStorageBeforeStart() {
    return ref.read(storageGuardProvider).checkBeforeStart();
  }

  void acknowledgeAutoStop() {
    if (state.autoStoppedResult != null) {
      state = state.copyWith(clearAutoStoppedResult: true);
    }
  }

  Future<void> reactivateAudioSession() async {
    if (!state.isRecording || kIsWeb) return;
    try {
      final session = await AudioSession.instance;
      await session.setActive(true);
      _log.info('audio session re-activated on resume');
    } on Exception catch (e) {
      _log.warning('re-activate failed', e);
    }
  }

  Future<bool> loadInterruptedSession(String sessionId) async {
    if (kIsWeb) return false;
    if (state.isRecording) return false;

    final sessionRepo = ref.read(recordingSessionRepositoryProvider);
    final stored = await sessionRepo.getById(sessionId);
    if (stored == null) return false;
    final session = await ref
        .read(recoveryCoordinatorProvider)
        .attachUnlistedSegments(stored);

    // Resolvidos, não conferidos literalmente: o contêiner muda de lugar numa
    // reinstalação ou num restore, e um caminho absoluto guardado numa execução
    // anterior declararia ausente o áudio que está ali (ENG-529).
    final finished = isContinued(session)
        ? null
        : await resolveRecordingPath(session.finalizedAudioPath ?? '');
    final validPaths = finished != null
        ? [finished]
        : await resolveSegmentPaths(sessionRepo.decodeSegmentPaths(session));
    if (validPaths.isEmpty) {
      // Same invariant as the save path: a row that still holds audio nobody
      // saved never goes to a status no sweep queries, or the recording is out
      // of reach for good. There is nothing to resume from, but the offer has
      // to survive (ENG-521).
      if (!await sessionHoldsReachableAudio(session, validPaths)) {
        await sessionRepo.markDiscarded(session.id);
      }
      await ref.read(recoveryCoordinatorProvider).refresh();
      return false;
    }

    // Os resolvidos, não os declarados (ENG-529 sobre ENG-531): um declarado
    // que não resolve não existe nem no caminho guardado nem sob o nome no
    // diretório atual — que é o único que esta varredura enumera —, então não
    // há arquivo dele para poupar. O conjunto poupado é exatamente o que a
    // retomada vai usar.
    await _cleanupOrphanedSegments(
      session.id,
      validPaths.map(p.basename).toSet(),
    );

    _pendingResumeSessionId = session.id;
    _pendingResumeSegmentPaths = validPaths;
    final seconds = finished != null
        ? session.finalizedDurationSeconds ?? session.totalDurationSeconds
        : session.totalDurationSeconds;
    _pendingResumeDuration = Duration(milliseconds: (seconds * 1000).round());

    state = RecordingState(
      isRecording: true,
      isPaused: true,
      elapsed: _pendingResumeDuration!,
      currentGenreId: session.genreId,
      currentSubcategoryId: session.subcategoryId,
      sessionId: session.id,
      isPendingResume: true,
      wasResumedSession: true,
    );
    await ref.read(recoveryCoordinatorProvider).refresh();
    return true;
  }

  Future<void> cancelPendingResume() async {
    if (kIsWeb) return;
    await _abandonResumeInFlight();
    await _dropPendingResume();
  }

  Future<void> _dropPendingResume() async {
    final pendingSessionId = _pendingResumeSessionId;

    if (pendingSessionId != null && _segRecorder == null) {
      _pendingResumeSessionId = null;
      _pendingResumeSegmentPaths = null;
      _pendingResumeDuration = null;
      await const RecordingActiveFlag().markInactive();
      state = const RecordingState();
      await ref.read(recoveryCoordinatorProvider).refresh();
      return;
    }

    final activeSessionId = state.sessionId;
    final recorder = _segRecorder;
    if (recorder == null || activeSessionId == null) {
      return;
    }

    _elapsedTimer?.cancel();
    await recorder.finish();
    _segRecorder = null;

    final sessionRepo = ref.read(recordingSessionRepositoryProvider);
    await sessionRepo.markCrashed(activeSessionId);

    await const RecordingActiveFlag().markInactive();
    state = const RecordingState();
    await RecordingNotification.instance.clear();
    await _stopLiveActivityIfIOS();
    await _stopForegroundServiceIfAndroid();
    await ref.read(recoveryCoordinatorProvider).refresh();
  }

  /// Deletes this session's leftover segment files, sparing every name in
  /// [keepFileNames].
  ///
  /// **The criterion is the session's declared list, never the index in the
  /// file name** (ENG-531). The old rule — delete everything above
  /// `lastSegmentIndex` — assumed the recorded counter and the names move
  /// together, and they did not: before ENG-3382 `_repairInFlightSegments`
  /// attached the orphans it found by *incrementing* the counter rather than
  /// reading the name's index, so a single unrepairable file in the middle
  /// left every later name above the counter. The segment the repair had just accepted then
  /// landed in the deletion range and was erased by the same flow that
  /// accepted it. The declared list is the truth about what belongs to the
  /// session; the index was a guess.
  ///
  /// Names, not paths: the sweep lists the *current* documents directory,
  /// while the declared paths were written by an earlier run and may still
  /// name a container that has since moved. Comparing whole paths would fail
  /// to recognise a declared file and delete it — the same defect through
  /// another door. The basename is stable because it is derived from the
  /// session id and the index.
  ///
  /// An empty [keepFileNames] means "erase everything", which is what the
  /// discard paths ask for: applying the spare-the-declared rule there would
  /// preserve the very files the person asked to be rid of.
  Future<void> _cleanupOrphanedSegments(
    String sessionId,
    Set<String> keepFileNames,
  ) async {
    if (kIsWeb) return;
    try {
      final dir = await getApplicationDocumentsDirectory();
      final prefix = SegmentPaths.prefixFor(dir.path, sessionId);
      final entries = await dir.list().toList();
      for (final entry in entries) {
        if (entry is! File) continue;
        if (SegmentPaths.parseIndex(entry.path, prefix) == null) continue;
        if (keepFileNames.contains(p.basename(entry.path))) continue;
        try {
          await entry.delete();
        } catch (_) {}
      }
    } catch (_) {}
  }

  void forgetMicrophoneRefusal() {
    if (state.microphoneRefused) state = const RecordingState();
  }

  bool _microphoneBlocked = false;

  bool isMicrophoneBlocked() => _microphoneBlocked;

  Future<bool> startRecording(
    String genreId,
    String subcategoryId, {
    String? projectId,
    String? genreName,
    String? subcategoryName,
    bool Function()? stillWanted,
  }) {
    if (state.isRecording) return Future.value(true);
    _microphoneBlocked = false;
    _startStillWanted.add(stillWanted ?? () => true);
    return _startInFlight ??=
        _keepIfStillWanted(
          _start(
            genreId,
            subcategoryId,
            projectId: projectId,
            genreName: genreName,
            subcategoryName: subcategoryName,
          ),
        ).whenComplete(() {
          _startInFlight = null;
          _startStillWanted.clear();
        });
  }

  Future<bool> _keepIfStillWanted(Future<bool> start) async {
    if (!await start) return false;
    if (_startStillWanted.any((wanted) => wanted())) return true;
    final dropped = await discardRecording();
    if (dropped != null) await forgetDiscarded(dropped.sessionId);
    return false;
  }

  Future<NoiseSensitivity> _sensitivity() async =>
      ref.read(noiseSensitivityProvider).value ??
      await ref.read(noiseSensitivityProvider.future);

  Future<bool> _start(
    String genreId,
    String subcategoryId, {
    String? projectId,
    String? genreName,
    String? subcategoryName,
  }) async {
    final mapper = _amplitudeMapperFor(await _sensitivity());

    if (ref.read(isWebPlatformProvider)) {
      return _startWeb(genreId, subcategoryId, projectId, mapper);
    }

    final resolvedProjectId =
        projectId ?? ref.read(projectNotifierProvider).activeProject?.id ?? '';
    return _startNative(
      genreId,
      subcategoryId,
      resolvedProjectId,
      mapper,
      genreName: genreName,
      subcategoryName: subcategoryName,
    );
  }

  Future<bool> _startNative(
    String genreId,
    String subcategoryId,
    String projectId,
    AmplitudeMapper mapper, {
    String? genreName,
    String? subcategoryName,
  }) async {
    final sessionRepo = ref.read(recordingSessionRepositoryProvider);
    final storageGuard = ref.read(storageGuardProvider);

    final sessionId = _newSessionId();
    ref.read(recoveryCoordinatorProvider).spareFromStartupScan(sessionId);
    await sessionRepo.insertSession(
      RecordingSessionsCompanion.insert(
        id: sessionId,
        userId: Value(ref.read(authNotifierProvider).currentUser?.id),
        projectId: projectId,
        genreId: genreId,
        subcategoryId: subcategoryId.isEmpty
            ? const Value.absent()
            : Value(subcategoryId),
        startedAt: DateTime.now(),
      ),
    );

    await _segRecorder?.dispose();
    final recorder = SegmentedRecorder(
      sessionRepo: sessionRepo,
      storageGuard: storageGuard,
    );
    _segRecorder = recorder;
    _attachRecorderCallbacks(recorder);

    final ok = await recorder.startSession(
      sessionId: sessionId,
      amplitudeMapper: mapper,
      inputDevice: ref.read(inputDeviceNotifierProvider).selectedDevice,
    );
    if (!ok) {
      await sessionRepo.markDiscarded(sessionId);
      _segRecorder = null;
      _microphoneBlocked = true;
      return false;
    }

    await const RecordingActiveFlag().markActive();

    state = RecordingState(
      isRecording: true,
      isPaused: false,
      elapsed: Duration.zero,
      currentGenreId: genreId,
      currentSubcategoryId: subcategoryId,
      currentGenreName: genreName,
      currentSubcategoryName: subcategoryName,
      amplitudeStream: recorder.amplitudeStream,
      sessionId: sessionId,
    );

    _startElapsedTimer();
    final liveActivityStarted = await _startLiveActivityIfIOS(sessionId);
    if (!liveActivityStarted) {
      await _showRecordingNotification();
    }
    await _startForegroundServiceIfAndroid();
    return true;
  }

  Future<bool> _browserCanKeepAudio() async {
    try {
      if (!await ref.read(webStorageProbeProvider)()) return false;
    } catch (e, st) {
      _log.warning('[startWeb] browser storage refused the test file', e, st);
      return false;
    }
    final free = await ref.read(webFreeBytesProvider)();
    return free == null || free >= StorageGuard.kRefuseThresholdBytes;
  }

  Future<bool> askBeforeStart() async {
    _microphoneBlocked = false;
    if (ref.read(isWebPlatformProvider)) return _askWeb();
    final recorder = AudioRecorder();
    try {
      _microphoneBlocked = !await recorder.hasPermission();
    } finally {
      await recorder.dispose();
    }
    return !_microphoneBlocked;
  }

  Future<bool> _askWeb() async {
    if (!await _browserCanKeepAudio()) {
      state = const RecordingState(browserCannotKeepAudio: true);
      return false;
    }
    await _disposeWebRecorder();
    final recorder = ref.read(webAudioRecorderFactoryProvider)();
    if (!await recorder.hasPermission()) {
      await recorder.dispose();
      state = const RecordingState(microphoneRefused: true);
      return false;
    }
    _webRecorder = recorder;
    if (state.microphoneRefused) state = const RecordingState();
    return true;
  }

  Future<bool> _startWeb(
    String genreId,
    String subcategoryId,
    String? projectId,
    AmplitudeMapper mapper,
  ) async {
    if (_webRecorder == null && !await _askWeb()) return false;
    final recorder = _webRecorder!;

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    _webPendingKey = 'web_record_$timestamp';

    // A mesma ordem do aparelho: a linha existe antes de haver áudio, para
    // que nenhuma captura chegue ao fim sem ter onde ser registrada (ENG-519).
    final sessionId = _newSessionId();
    _webSessionId = sessionId;
    await ref
        .read(recordingSessionRepositoryProvider)
        .insertSession(
          RecordingSessionsCompanion.insert(
            id: sessionId,
            userId: Value(ref.read(authNotifierProvider).currentUser?.id),
            projectId:
                projectId ??
                ref.read(projectNotifierProvider).activeProject?.id ??
                '',
            genreId: genreId,
            subcategoryId: subcategoryId.isEmpty
                ? const Value.absent()
                : Value(subcategoryId),
            startedAt: DateTime.now(),
          ),
        );

    final device = ref.read(inputDeviceNotifierProvider).selectedDevice;
    final (:encoder, :format) = await _webAudioFormat(recorder);
    _webFormat = format;
    await recorder.start(
      RecordConfig(encoder: encoder, device: device),
      path: '',
    );

    // The elapsed time is a stopwatch and the waveform is fed by the
    // microphone stream, not by the recorder — both keep looking healthy long
    // after capture has ended. Watching the recorder itself is the only way to
    // tell the person now instead of at stop, when there is nothing left.
    _webStateSub = recorder.onStateChanged().listen((recordState) {
      if (recordState != RecordState.stop) return;
      unawaited(_handleCaptureLost());
    });

    final ctrl = StreamController<double>.broadcast();
    _webAmplitudeController = ctrl;
    _webAmplitudeSub = recorder
        .onAmplitudeChanged(const Duration(milliseconds: 100))
        .listen((amp) {
          if (ctrl.isClosed) return;
          ctrl.add(mapper(amp.current));
        });

    state = RecordingState(
      isRecording: true,
      isPaused: false,
      elapsed: Duration.zero,
      currentGenreId: genreId,
      currentSubcategoryId: subcategoryId,
      amplitudeStream: ctrl.stream,
      sessionId: sessionId,
    );

    _webStopwatch = ref.read(webStopwatchProvider)()..start();
    _startElapsedTimer();
    return true;
  }

  Future<({AudioEncoder encoder, String format})> _webAudioFormat(
    AudioRecorder recorder,
  ) async {
    const aac = (encoder: AudioEncoder.aacLc, format: 'm4a');
    const opus = (encoder: AudioEncoder.opus, format: 'webm');
    final (preferred, other) = ref.read(isAppleBrowserProvider)
        ? (aac, opus)
        : (opus, aac);
    if (await recorder.isEncoderSupported(preferred.encoder)) return preferred;
    return await recorder.isEncoderSupported(other.encoder) ? other : preferred;
  }

  Future<void> pauseRecording() async {
    if (!state.isRecording || state.isPaused) return;

    if (kIsWeb) {
      await _webRecorder?.pause();
    } else {
      await _segRecorder?.pause();
    }
    _elapsedTimer?.cancel();
    _webStopwatch?.stop();
    state = state.copyWith(isPaused: true, elapsed: _webStopwatch?.elapsed);
    _pushPlatformUpdate();
  }

  Future<void> resumeRecording() =>
      _resumeInFlight ??= _resume().whenComplete(() => _resumeInFlight = null);

  Future<void> _abandonResumeInFlight() async {
    _resumeWanted = false;
    await _resumeInFlight?.then((_) {}, onError: (Object _) {});
  }

  Future<void> _resume() async {
    if (!state.isRecording || !state.isPaused) return;
    _microphoneBlocked = false;

    if (!kIsWeb && _segRecorder == null && _pendingResumeSessionId != null) {
      _resumeWanted = true;
      final ok = await _startRecorderForResume();
      if (!ok) {
        if (_resumeWanted) await _dropPendingResume();
        return;
      }
      state = state.copyWith(isPaused: false);
      _pushPlatformUpdate();
      return;
    }

    if (kIsWeb) {
      await _webRecorder?.resume();
    } else {
      await _segRecorder?.resume();
    }
    _webStopwatch?.start();
    _startElapsedTimer();
    state = state.copyWith(isPaused: false);
    _pushPlatformUpdate();
  }

  Future<bool> _startRecorderForResume() async {
    final sessionId = _pendingResumeSessionId;
    final segmentPaths = _pendingResumeSegmentPaths;
    final duration = _pendingResumeDuration;
    if (sessionId == null || segmentPaths == null || duration == null) {
      return false;
    }

    final sessionRepo = ref.read(recordingSessionRepositoryProvider);
    final storageGuard = ref.read(storageGuardProvider);

    ref.read(recoveryCoordinatorProvider).spareFromStartupScan(sessionId);
    final kept = await sessionRepo.getById(sessionId);
    _finishedBefore = kept?.finalizedAudioPath != null ? kept : null;
    if (kept?.finalizedAudioPath != null && !isContinued(kept!)) {
      await sessionRepo.continueFrom(
        sessionId,
        segmentPaths,
        duration.inMilliseconds / 1000,
      );
    }
    await sessionRepo.markActive(sessionId);
    var wanted = false;
    try {
      await ref.read(recoveryCoordinatorProvider).refresh();
      wanted = _resumeWanted;
    } finally {
      if (!wanted && kept != null) await sessionRepo.restore(kept);
    }
    if (!wanted) return false;

    await _segRecorder?.dispose();
    final recorder = SegmentedRecorder(
      sessionRepo: sessionRepo,
      storageGuard: storageGuard,
    );
    _segRecorder = recorder;
    _attachRecorderCallbacks(recorder);

    final mapper = _amplitudeMapperFor(await _sensitivity());
    final ok = await recorder.startSession(
      sessionId: sessionId,
      amplitudeMapper: mapper,
      inputDevice: ref.read(inputDeviceNotifierProvider).selectedDevice,
      resumeFromPaths: segmentPaths,
      resumeFromDuration: duration,
    );
    if (!ok) {
      _segRecorder = null;
      _microphoneBlocked = true;
      if (kept != null) await sessionRepo.restore(kept);
      return false;
    }

    await const RecordingActiveFlag().markActive();

    state = state.copyWith(
      amplitudeStream: recorder.amplitudeStream,
      sessionId: sessionId,
      isPendingResume: false,
      wasResumedSession: true,
    );

    _pendingResumeSessionId = null;
    _pendingResumeSegmentPaths = null;
    _pendingResumeDuration = null;

    _startElapsedTimer();
    final liveActivityStarted = await _startLiveActivityIfIOS(sessionId);
    if (!liveActivityStarted) {
      await _showRecordingNotification();
    }
    await _startForegroundServiceIfAndroid();
    return true;
  }

  void _attachRecorderCallbacks(SegmentedRecorder recorder) {
    recorder.onCheckpoint = (totalSaved) {
      state = state.copyWith(lastCheckpointAt: totalSaved);
    };

    recorder.onAudioWritten = (audioWritten) {
      if (!state.isRecording) return;
      if (audioWritten.inSeconds == state.elapsed.inSeconds) return;
      state = state.copyWith(elapsed: audioWritten);
    };

    recorder.onStorageCritical = (secondsLeft) {
      if (state.storageBand.severity != StorageBannerSeverity.forceStopped) {
        state = state.copyWith(
          storageBand: StorageBand(
            StorageBannerSeverity.critical,
            secondsLeft ~/ 60,
          ),
        );
      }
    };

    recorder.onStorageForceStop = () {
      state = state.copyWith(
        storageBand: const StorageBand(StorageBannerSeverity.forceStopped),
      );
      scheduleMicrotask(() async {
        final result = await stopRecording();
        if (result != null) {
          state = state.copyWith(autoStoppedResult: result);
        }
      });
    };
  }

  Future<RecordingResult?> stopRecording() async {
    // Synchronous reentrancy guard: a user stop and a background stop (FGS
    // action / Live Activity deep-link) can fire near-simultaneously. Set the
    // flag before any await so the second entrant bails regardless of how far
    // the state machine has advanced.
    if (_isStopping || !state.isRecording || state.isFinalizing) return null;
    _isStopping = true;
    try {
      await _abandonResumeInFlight();
      _elapsedTimer?.cancel();
      final elapsed = state.elapsed;

      if (ref.read(isWebPlatformProvider)) {
        return await _stopWeb();
      }
      return await _stopNative(elapsed);
    } finally {
      _isStopping = false;
    }
  }

  Future<RecordingResult?> _stopNative(Duration fallbackElapsed) async {
    final recorder = _segRecorder;
    final sessionId = state.sessionId;
    final sessionRepo = ref.read(recordingSessionRepositoryProvider);

    if (recorder == null) {
      final pendingSessionId = _pendingResumeSessionId;
      final pendingPaths = _pendingResumeSegmentPaths;
      final pendingDuration = _pendingResumeDuration;
      if (pendingSessionId != null &&
          pendingPaths != null &&
          pendingPaths.isNotEmpty) {
        _pendingResumeSessionId = null;
        _pendingResumeSegmentPaths = null;
        _pendingResumeDuration = null;
        await const RecordingActiveFlag().markInactive();
        state = const RecordingState(
          finalizationStage: FinalizationStage.finalizing,
        );
        await RecordingNotification.instance.clear();
        await _stopLiveActivityIfIOS();
        await _stopForegroundServiceIfAndroid();

        final head = await _finishedHeadOf(pendingSessionId);
        final result = await _finalizeOrCrash(
          sessionId: pendingSessionId,
          segmentPaths: pendingPaths,
          totalDuration: pendingDuration ?? fallbackElapsed,
          finishedHead: head,
        );
        if (result != null) {
          // Same reason as the normal stop path (ENG-420): this produced real
          // finalized audio, so the row has to point at it before the status
          // says the session is done with, and before any source goes.
          await sessionRepo.recoverWithFinalizedAudio(
            pendingSessionId,
            filePath: result.filePath,
            durationSeconds: result.durationSeconds,
          );
          await _cleanupOrphanedSegments(pendingSessionId, {
            p.basename(result.filePath),
          });
          if (head != null && head != result.filePath) {
            await _deleteFileSafe(head);
          }
          await ref.read(recoveryCoordinatorProvider).refresh();
          state = const RecordingState();
        }
        return result;
      }

      await const RecordingActiveFlag().markInactive();
      state = const RecordingState();
      await RecordingNotification.instance.clear();
      await _stopLiveActivityIfIOS();
      await _stopForegroundServiceIfAndroid();
      return null;
    }

    state = state.copyWith(finalizationStage: FinalizationStage.finalizing);

    // Capture session id up-front: SegmentedRecorder.finish() clears its
    // internal sessionId, and if finish() throws we still need to mark the
    // session crashed so the unsaved-recordings banner can rescue it.
    final activeSessionId = recorder.sessionId;

    SegmentedRecordingResult? sessionResult;
    Object? finishError;
    var degraded = false;
    try {
      sessionResult = await recorder.finish();
    } catch (e, st) {
      finishError = e;
      _log.severe('[stopNative] recorder.finish failed', e, st);
      sessionResult = await _recoverFromDisk(sessionId);
      if (sessionResult != null) degraded = true;
    }
    _segRecorder = null;

    await const RecordingActiveFlag().markInactive();
    state = state.copyWith(
      isRecording: false,
      isPaused: false,
      clearAmplitudeStream: true,
      clearSessionId: true,
      clearLastCheckpoint: true,
      finalizationDegraded: degraded,
    );
    await RecordingNotification.instance.clear();
    await _stopLiveActivityIfIOS();
    await _stopForegroundServiceIfAndroid();

    final hasUsableResult =
        sessionResult != null && sessionResult.segmentPaths.isNotEmpty;
    if (!hasUsableResult) {
      final sessionIdForRecovery = sessionResult?.sessionId ?? activeSessionId;
      var recoverable = false;
      if (sessionIdForRecovery != null) {
        await sessionRepo.markCrashed(sessionIdForRecovery);
        await ref.read(recoveryCoordinatorProvider).refresh();
        recoverable = ref
            .read(interruptedSessionsProvider)
            .any((s) => s.sessionId == sessionIdForRecovery);
      }
      state = state.copyWith(
        finalizationStage: FinalizationStage.idle,
        finalizationErrorKind: _failureOf(recoverable),
        lastStopError: RecordingStopError(
          kind: RecordingStopErrorKind.finishProducedNoSegments,
          recoverable: recoverable,
          technicalMessage: finishError?.toString(),
        ),
      );
      return null;
    }

    final totalDuration = sessionResult.totalDuration > Duration.zero
        ? sessionResult.totalDuration
        : fallbackElapsed;

    if (degraded) {
      state = state.copyWith(finalizationDegraded: true);
    }

    final head = await _finishedHeadOf(sessionResult.sessionId);
    final result = await _finalizeOrCrash(
      sessionId: sessionResult.sessionId,
      segmentPaths: sessionResult.segmentPaths,
      totalDuration: totalDuration,
      finishedHead: head,
    );
    if (result != null) {
      // The file exists as soon as _finalizeOrCrash returns, and until the row
      // points at it nothing does (ENG-420).
      await sessionRepo.completeWithFinalizedAudio(
        sessionResult.sessionId,
        filePath: result.filePath,
        durationSeconds: result.durationSeconds,
        joined: sessionResult.segmentPaths,
      );
      if (head != null) {
        await _dropSourcesOf(result, [head, ...sessionResult.segmentPaths]);
      }
      state = const RecordingState();
    }
    return result;
  }

  Future<void> _dropSourcesOf(
    RecordingResult result,
    List<String> sources,
  ) async {
    for (final source in {...sources}..remove(result.filePath)) {
      await _deleteFileSafe(source);
    }
  }

  Future<String?> _finishedHeadOf(String sessionId) async {
    final session = await ref
        .read(recordingSessionRepositoryProvider)
        .getById(sessionId);
    final anchor = session?.finalizedAudioPath;
    return anchor == null ? null : resolveRecordingPath(anchor);
  }

  Future<RecordingResult?> _finalizeOrCrash({
    required String sessionId,
    required List<String> segmentPaths,
    required Duration totalDuration,
    String? finishedHead,
  }) async {
    final sessionRepo = ref.read(recordingSessionRepositoryProvider);
    final finalizer = ref.read(recordingFinalizationServiceProvider);

    FinalizationOutcome? outcome;
    Object? error;
    try {
      outcome = await finalizer.finalize(
        sessionId: sessionId,
        segmentPaths: segmentPaths,
        totalDuration: totalDuration,
        finishedHead: finishedHead,
        onStage: (stage) {
          state = state.copyWith(finalizationStage: stage);
        },
      );
    } catch (e, st) {
      error = e;
      _log.severe('finalize failed for $sessionId', e, st);
    }

    if (outcome != null) {
      final result = outcome.result;
      if (!outcome.degraded && !state.finalizationDegraded) return result;
      state = state.copyWith(finalizationDegraded: true);
      return RecordingResult(
        filePath: result.filePath,
        durationSeconds: result.durationSeconds,
        format: result.format,
        sessionId: result.sessionId,
        degraded: true,
      );
    }

    await sessionRepo.markCrashed(sessionId);
    await ref.read(recoveryCoordinatorProvider).refresh();
    final recoverable = ref
        .read(interruptedSessionsProvider)
        .any((s) => s.sessionId == sessionId);
    state = state.copyWith(
      finalizationStage: FinalizationStage.idle,
      finalizationErrorKind: _failureOf(recoverable),
      lastStopError: RecordingStopError(
        kind: RecordingStopErrorKind.finalizationFailed,
        recoverable: recoverable,
        technicalMessage: error?.toString(),
      ),
    );
    return null;
  }

  FinalizationErrorKind _failureOf(bool keptInParaSalvar) => keptInParaSalvar
      ? FinalizationErrorKind.finalizationFailed
      : FinalizationErrorKind.noSegments;

  Future<SegmentedRecordingResult?> _recoverFromDisk(String? sessionId) async {
    if (sessionId == null) return null;
    try {
      final repo = ref.read(recordingSessionRepositoryProvider);
      final dir = await getApplicationDocumentsDirectory();
      return await recoverSessionFromDisk(
        repo: repo,
        sessionId: sessionId,
        documentsDir: dir,
      );
    } catch (e, st) {
      _log.severe('[stopNative] recoverFromDisk failed', e, st);
      return null;
    }
  }

  void dismissFinalizationError() {
    state = state.copyWith(
      clearFinalizationError: true,
      elapsed: Duration.zero,
      finalizationStage: FinalizationStage.idle,
      finalizationDegraded: false,
    );
  }

  Future<RecordingResult?> _stopWeb({bool discarding = false}) async {
    final elapsed = _webStopwatch?.elapsed ?? Duration.zero;
    final recorder = _webRecorder;
    final pendingKey = _webPendingKey;
    final sessionId = _webSessionId;
    if (recorder == null || pendingKey == null) {
      // Sem gravador não há captura a encerrar; uma linha aberta aqui não
      // chegaria a lugar nenhum.
      await _abandonWebSession(sessionId);
      await const RecordingActiveFlag().markInactive();
      state = const RecordingState();
      return null;
    }

    if (!discarding) {
      state = state.copyWith(finalizationStage: FinalizationStage.finalizing);
    }

    String? url;
    try {
      url = await recorder.stop();
    } catch (e, st) {
      _log.severe('[stopWeb] recorder.stop failed', e, st);
      url = null;
    }
    await _disposeWebRecorder();

    await const RecordingActiveFlag().markInactive();
    if (!discarding) {
      state = state.copyWith(
        isRecording: false,
        isPaused: false,
        clearAmplitudeStream: true,
        clearSessionId: true,
        clearLastCheckpoint: true,
      );
    }

    if (url == null || url.isEmpty) {
      await _abandonWebSession(sessionId);
      state = state.copyWith(
        finalizationStage: FinalizationStage.idle,
        finalizationErrorKind: FinalizationErrorKind.noAudio,
      );
      return null;
    }

    final Uint8List bytes;
    try {
      bytes = await http.readBytes(Uri.parse(url));
    } catch (e, st) {
      _log.severe('[stopWeb] download failed', e, st);
      await _abandonWebSession(sessionId);
      state = state.copyWith(
        finalizationStage: FinalizationStage.idle,
        finalizationErrorKind: FinalizationErrorKind.downloadFailed,
      );
      return null;
    }

    final format = _webFormat;
    final fullKey = '$pendingKey.$format';
    // Kept out of the download's catch: browser storage can refuse the write
    // (private browsing, storage blocked, quota) and reporting that as a
    // failed read sends the person looking in the wrong place (ENG-421).
    try {
      await file_ops.writeFileBytes(fullKey, bytes);
    } catch (e, st) {
      _log.severe('[stopWeb] browser storage refused the audio', e, st);
      await _abandonWebSession(sessionId);
      state = state.copyWith(
        finalizationStage: FinalizationStage.idle,
        finalizationErrorKind: FinalizationErrorKind.storageUnavailable,
      );
      return null;
    }

    final durationSeconds = elapsed.inMilliseconds / 1000.0;
    if (sessionId != null) {
      // Os bytes já estão no armazenamento; só agora a linha aponta para eles,
      // na mesma ordem que o aparelho segue (ENG-420). No navegador a âncora é
      // a chave do armazenamento, não um caminho de arquivo.
      await ref
          .read(recordingSessionRepositoryProvider)
          .completeWithFinalizedAudio(
            sessionId,
            filePath: fullKey,
            durationSeconds: durationSeconds,
          );
    }
    _webSessionId = null;

    state = const RecordingState();
    return RecordingResult(
      filePath: fullKey,
      durationSeconds: durationSeconds,
      format: format,
      sessionId: sessionId,
    );
  }

  /// Fecha a linha de uma captura no navegador que não deixou áudio em lugar
  /// nenhum: sem gravação, sem leitura da blob, ou com o armazenamento
  /// recusando a escrita. Nenhuma delas tem endereço durável para oferecer
  /// depois, e uma linha que ficasse de pé apareceria como gravação por
  /// terminar.
  Future<void> _abandonWebSession(String? sessionId) async {
    _webSessionId = null;
    if (sessionId == null) return;
    await ref.read(recordingSessionRepositoryProvider).markDiscarded(sessionId);
  }

  Future<GivenBack> giveBackDiscarded(String sessionId) async =>
      state.isInProgress
      ? (form: null, keptForLater: await _keepDiscardedForLater(sessionId))
      : (form: await _giveBackToForm(sessionId), keptForLater: false);

  Future<bool> _keepDiscardedForLater(String sessionId) async {
    final key = await discardedWebAudio(sessionId);
    final back = ref.read(isWebPlatformProvider)
        ? key != null && await ref.read(fileExistsProvider)(key)
        : await RecordingTrash.giveBackRecording(
            ref.read(recordingSessionRepositoryProvider),
            sessionId,
          );
    if (back) await _keepUnsaved(sessionId);
    return back;
  }

  Future<RecordingResult?> _giveBackToForm(String sessionId) async {
    final sessions = ref.read(recordingSessionRepositoryProvider);
    if (ref.read(isWebPlatformProvider)) return _giveBackWeb(sessionId);
    if (!await RecordingTrash.giveBackRecording(sessions, sessionId)) {
      return null;
    }
    final session = await sessions.getById(sessionId);
    if (session == null) return null;
    final head = isContinued(session)
        ? await resolveRecordingPath(session.finalizedAudioPath!)
        : null;
    final sources = await resolveSegmentPaths(
      sessions.decodeSegmentPaths(session),
    );
    FinalizationOutcome? outcome;
    try {
      outcome = await ref
          .read(recordingFinalizationServiceProvider)
          .finalize(
            sessionId: sessionId,
            segmentPaths: sources,
            totalDuration: Duration(
              milliseconds: (session.totalDurationSeconds * 1000).round(),
            ),
            finishedHead: head,
          );
    } on FileSystemException catch (e, st) {
      _platformReporter.reportError(e, st);
    } on JoinFailed catch (e, st) {
      _platformReporter.reportError(e, st);
    }
    if (outcome == null) {
      await _keepUnsaved(sessionId);
      return null;
    }
    final result = outcome.result;
    await sessions.completeWithFinalizedAudio(
      sessionId,
      filePath: result.filePath,
      durationSeconds: result.durationSeconds,
    );
    if (head != null) await _dropSourcesOf(result, [head, ...sources]);
    ref.read(pendingRecordingDecisionProvider.notifier).state = result;
    return result;
  }

  Future<RecordingResult?> _giveBackWeb(String sessionId) async {
    final sessions = ref.read(recordingSessionRepositoryProvider);
    final key = await discardedWebAudio(sessionId);
    if (key == null || !await ref.read(fileExistsProvider)(key)) return null;
    await sessions.restoreStatus(sessionId, 'completed');
    final session = await sessions.getById(sessionId);
    final result = RecordingResult(
      filePath: key,
      durationSeconds: session?.finalizedDurationSeconds ?? 0,
      format: audioFormatOfKey(key),
      sessionId: sessionId,
    );
    ref.read(pendingRecordingDecisionProvider.notifier).state = result;
    return result;
  }

  Future<void> forgetDiscarded(String sessionId) async {
    if (!ref.read(isWebPlatformProvider)) return;
    final key = await discardedWebAudio(sessionId);
    if (key != null) await _deleteFileSafe(key);
  }

  Future<String?> discardedWebAudio(String sessionId) async {
    final session = await ref
        .read(recordingSessionRepositoryProvider)
        .getById(sessionId);
    return session?.status == 'discarded' ? session?.finalizedAudioPath : null;
  }

  Future<Discarded?> _putNewPartInTrash(
    RecordingSession before,
    SegmentedRecordingResult finished,
  ) async {
    final sessions = ref.read(recordingSessionRepositoryProvider);
    final older = isContinued(before)
        ? sessions.decodeSegmentPaths(before)
        : [before.finalizedAudioPath!];
    final kept = {for (final path in older) p.basename(path)};
    final pieces = [
      for (final path in finished.segmentPaths)
        if (!kept.contains(p.basename(path))) path,
    ];
    try {
      await RecordingTrash.putNewPartInTrash(
        sessions,
        before,
        pieces: pieces,
        segments: [...older, ...pieces],
        seconds: finished.totalDuration.inMilliseconds / 1000,
      );
    } on FileSystemException catch (e, st) {
      _platformReporter.reportError(e, st);
      await _keepUnsaved(before.id);
      return null;
    }
    await ref.read(recoveryCoordinatorProvider).refresh();
    return (sessionId: before.id, newPart: true);
  }

  Future<bool> giveBackNewPart(String sessionId) async {
    final given = await RecordingTrash.giveBackNewPart(
      ref.read(recordingSessionRepositoryProvider),
      sessionId,
    );
    await ref.read(recoveryCoordinatorProvider).refresh();
    return given;
  }

  Future<Discarded?> _putInTrash(String sessionId) async {
    try {
      await RecordingTrash.putRecordingInTrash(
        ref.read(recordingSessionRepositoryProvider),
        sessionId,
      );
    } on FileSystemException catch (e, st) {
      _platformReporter.reportError(e, st);
      await _keepUnsaved(sessionId);
      return null;
    }
    return (sessionId: sessionId, newPart: false);
  }

  Future<void> _keepUnsaved(String sessionId) async {
    await ref.read(recordingSessionRepositoryProvider).markCrashed(sessionId);
    await ref.read(recoveryCoordinatorProvider).refresh();
  }

  Future<Discarded?> discardRecording() async {
    if (_isStopping || !state.isInProgress) return null;
    _isStopping = true;
    try {
      return await _discard();
    } finally {
      _isStopping = false;
    }
  }

  Future<Discarded?> _discard() async {
    await _abandonResumeInFlight();
    _elapsedTimer?.cancel();
    Discarded? trashed;

    if (ref.read(isWebPlatformProvider)) {
      final kept = await _stopWeb(discarding: true);
      if (kept?.sessionId case final sessionId?) {
        await ref
            .read(recordingSessionRepositoryProvider)
            .markDiscarded(sessionId);
        trashed = (sessionId: sessionId, newPart: false);
      }
    } else {
      final pendingSessionId = _pendingResumeSessionId;
      if (pendingSessionId != null && _segRecorder == null) {
        final paths = _pendingResumeSegmentPaths ?? const <String>[];
        final sessionRepo = ref.read(recordingSessionRepositoryProvider);
        final kept = await sessionRepo.getById(pendingSessionId);
        final anchor = kept?.finalizedAudioPath;
        for (final p in anchor == null ? paths : const []) {
          await _deleteFileSafe(p);
        }
        await _cleanupOrphanedSegments(pendingSessionId, {
          if (anchor != null) p.basename(anchor),
        });
        // Walking away from a resumed session is not a request to delete it,
        // and the finalized audio it may be anchored to was never touched
        // here. The terminal status is written only once nothing is left to
        // come back to — which also means a delete that failed above keeps the
        // session reachable instead of stranding its file (ENG-521).
        final session = await sessionRepo.getById(pendingSessionId);
        final stillHasAudio =
            session != null && await sessionHoldsReachableAudio(session, paths);
        if (!stillHasAudio) {
          await sessionRepo.markDiscarded(pendingSessionId);
        }
        _pendingResumeSessionId = null;
        _pendingResumeSegmentPaths = null;
        _pendingResumeDuration = null;
        await ref.read(recoveryCoordinatorProvider).refresh();
      } else {
        final finished = await _segRecorder?.finish();
        _segRecorder = null;
        final before = _finishedBefore;
        _finishedBefore = null;
        await RecordingNotification.instance.clear();
        await _stopLiveActivityIfIOS();
        await _stopForegroundServiceIfAndroid();
        if (finished != null) {
          trashed = before?.id == finished.sessionId
              ? await _putNewPartInTrash(before!, finished)
              : await _putInTrash(finished.sessionId);
        }
      }
    }

    await const RecordingActiveFlag().markInactive();
    state = const RecordingState();
    return trashed;
  }

  Future<void> _showRecordingNotification() async {
    if (kIsWeb) return;
    final l10n = await _resolveLocalizations();
    await RecordingNotification.instance.showActive(
      title: l10n.recording_inProgressNotificationTitle,
      body: l10n.recording_inProgressNotificationBody,
    );
  }

  Future<AppLocalizations> _resolveLocalizations() async {
    final selected = ref.read(localeProvider);
    final locale =
        selected ?? WidgetsBinding.instance.platformDispatcher.locale;
    return AppLocalizations.delegate.load(locale);
  }

  void _startElapsedTimer() {
    _elapsedTimer?.cancel();
    _elapsedTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final stopwatch = _webStopwatch;
      if (stopwatch != null) {
        state = state.copyWith(elapsed: stopwatch.elapsed);
      }
      _pushPlatformUpdate();
    });
  }

  void _pushPlatformUpdate() {
    _fgUpdateRunner.run();
    _liveActivityRunner.run();
  }

  Future<bool> _startLiveActivityIfIOS(String sessionId) async {
    if (kIsWeb || !Platform.isIOS) return false;
    final supported = await RecordingLiveActivity.instance.isSupported();
    if (!supported) return false;
    final l10n = await _resolveLocalizations();
    final started = await RecordingLiveActivity.instance.start(
      activityId: sessionId,
      localizedRecordingStatus: l10n.liveActivity_recordingStatus,
      localizedRecordingPausedStatus: l10n.recording_paused,
      localizedStopAction: l10n.recording_serviceNotificationStopAction,
    );
    if (!started) return false;
    _liveActivityActive = true;
    unawaited(_liveActivityUrlSub?.cancel());
    _liveActivityUrlSub = RecordingLiveActivity.instance.urlSchemeStream.listen(
      (event) {
        final host = event.host;
        final path = event.path;
        if (host == 'stop-recording' || path == '/stop-recording') {
          scheduleMicrotask(_handleBackgroundStop);
        }
      },
    );
    return true;
  }

  Future<void> _stopLiveActivityIfIOS() async {
    if (kIsWeb || !Platform.isIOS) return;
    await _liveActivityUrlSub?.cancel();
    _liveActivityUrlSub = null;
    if (!_liveActivityActive) return;
    await RecordingLiveActivity.instance.stop();
    _liveActivityActive = false;
  }

  Future<void> _updateLiveActivity() async {
    if (kIsWeb || !Platform.isIOS || !_liveActivityActive) return;
    await RecordingLiveActivity.instance.update(
      elapsedLabel: fmt.formatClock(state.elapsed),
      isPaused: state.isPaused,
    );
  }

  Future<void> _startForegroundServiceIfAndroid() async {
    if (kIsWeb || !Platform.isAndroid) return;
    final l10n = await _resolveLocalizations();
    _cachedL10n = l10n;
    final service = ref.read(recordingForegroundServiceProvider);
    await service.start(
      content: RecordingForegroundServiceContent(
        channelName: l10n.liveActivity_recordingStatus,
        title: _formatNotificationTitle(l10n),
        body: '',
        stopActionLabel: l10n.recording_serviceNotificationStopAction,
      ),
      onStopRequested: () => scheduleMicrotask(_handleBackgroundStop),
    );
  }

  Future<void> _stopForegroundServiceIfAndroid() async {
    if (kIsWeb || !Platform.isAndroid) return;
    await ref.read(recordingForegroundServiceProvider).stop();
    _cachedL10n = null;
  }

  Future<void> _updateForegroundNotification() async {
    if (kIsWeb || !Platform.isAndroid) return;
    final l10n = _cachedL10n;
    if (l10n == null) return;
    await ref
        .read(recordingForegroundServiceProvider)
        .update(title: _formatNotificationTitle(l10n), body: '');
  }

  Future<void> _handleBackgroundStop() async {
    if (!state.isRecording) return;
    final result = await stopRecording();
    if (result != null) {
      state = state.copyWith(autoStoppedResult: result);
    }
  }

  String _formatNotificationTitle(AppLocalizations l10n) {
    final status = state.isPaused
        ? l10n.recording_paused
        : l10n.liveActivity_recordingStatus;
    return '$status · ${fmt.formatClock(state.elapsed)}';
  }

  /// Capture ended without anyone asking. Whatever the browser had is gone by
  /// the time this fires, so the only thing left worth doing is saying so
  /// immediately rather than letting the counter run to eighteen minutes.
  Future<void> _handleCaptureLost() async {
    if (_isStopping || !state.isRecording) return;

    _elapsedTimer?.cancel();
    state = state.copyWith(
      isRecording: false,
      isPaused: false,
      clearAmplitudeStream: true,
      clearSessionId: true,
      finalizationStage: FinalizationStage.idle,
      finalizationErrorKind: FinalizationErrorKind.captureInterrupted,
    );

    await _abandonWebSession(_webSessionId);
    await _disposeWebRecorder();
    await const RecordingActiveFlag().markInactive();
  }

  Future<void> _disposeWebRecorder() async {
    await _webStateSub?.cancel();
    _webStateSub = null;
    await _webAmplitudeSub?.cancel();
    _webAmplitudeSub = null;
    await _webAmplitudeController?.close();
    _webAmplitudeController = null;
    await _webRecorder?.dispose();
    _webRecorder = null;
    _webPendingKey = null;
  }

  Future<void> _deleteFileSafe(String path) async {
    // Best-effort delete stays non-throwing, but surface a genuine failure
    // (file_ops.deleteFile no-ops on a missing file) instead of swallowing it —
    // mirrors RecordingFinalizationService._deleteFileSafe.
    try {
      await ref.read(deleteFileProvider)(path);
    } catch (e, st) {
      _platformReporter.reportError(e, st);
    }
  }

  String _newSessionId() {
    final millis = DateTime.now().millisecondsSinceEpoch;
    final rand = math.Random.secure().nextInt(0xFFFFFF).toRadixString(16);
    return 'sess_${millis}_$rand';
  }

  void _cleanup() {
    _elapsedTimer?.cancel();
    _segRecorder?.dispose();
    _segRecorder = null;
    unawaited(_disposeWebRecorder());
    unawaited(_stopLiveActivityIfIOS());
    unawaited(_stopForegroundServiceIfAndroid());
  }
}

AmplitudeMapper _amplitudeMapperFor(NoiseSensitivity sensitivity) {
  final threshold = switch (sensitivity) {
    NoiseSensitivity.low => -40.0,
    NoiseSensitivity.medium => -60.0,
    NoiseSensitivity.high => -80.0,
  };
  return (double dB) {
    if (dB <= threshold) return 0.0;
    return ((dB - threshold) / -threshold).clamp(0.0, 1.0);
  };
}
