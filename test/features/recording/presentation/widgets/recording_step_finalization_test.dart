import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/database/database_provider.dart';
import 'package:oral_collector/core/theme/app_colors.dart';
import 'package:oral_collector/features/recording/data/services/recording_concat_service.dart';
import 'package:oral_collector/features/recording/data/services/recording_finalization_service.dart';
import 'package:oral_collector/features/recording/data/services/storage_guard.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/input_device_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/interrupted_sessions_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_player_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_state.dart';
import 'package:oral_collector/features/recording/presentation/widgets/finalizing_overlay.dart';
import 'package:oral_collector/features/recording/presentation/widgets/para_salvar_row.dart';
import 'package:oral_collector/features/recording/presentation/widgets/recording_step.dart';
import 'package:oral_collector/features/recording/presentation/widgets/scrolling_waveform.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/app_disc.dart';
import 'package:oral_collector/shared/widgets/brush_number.dart';
import 'package:oral_collector/shared/widgets/recording_clock.dart';
import 'package:record/record.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../support/signed_in.dart';

class _MutableRecordingSessionNotifier extends RecordingSessionNotifier {
  _MutableRecordingSessionNotifier(this._initial);
  final RecordingState _initial;

  @override
  RecordingState build() => _initial;

  void setStateForTest(RecordingState newState) {
    state = newState;
  }
}

class _RestartableNotifier extends _MutableRecordingSessionNotifier {
  _RestartableNotifier(super.initial);

  @override
  Future<StorageCheck<PreStartSeverity>> checkStorageBeforeStart() async =>
      const StorageCheck(
        severity: PreStartSeverity.ok,
        freeBytes: 1 << 40,
        estimatedSeconds: 1 << 20,
      );

  @override
  Future<bool> askBeforeStart() async => true;

  @override
  Future<bool> startRecording(
    String genreId,
    String subcategoryId, {
    String? projectId,
    String? genreName,
    String? subcategoryName,
    bool Function()? stillWanted,
  }) async {
    state = const RecordingState(isRecording: true);
    return true;
  }
}

class _RefusingNotifier extends _RestartableNotifier {
  _RefusingNotifier(this._allowed) : super(const RecordingState());

  final bool Function() _allowed;

  @override
  Future<bool> askBeforeStart() async {
    if (_allowed()) return true;
    state = const RecordingState(microphoneRefused: true);
    return false;
  }
}

class _DegradedStopNotifier extends _MutableRecordingSessionNotifier {
  _DegradedStopNotifier(super.initial);

  @override
  Future<RecordingResult?> stopRecording() async => const RecordingResult(
    filePath: '/tmp/stopped.wav',
    durationSeconds: 12,
    degraded: true,
  );
}

class _FakeInputDeviceNotifier extends InputDeviceNotifier {
  @override
  InputDeviceState build() => const InputDeviceState();

  @override
  Future<void> refresh() async {}
}

class _SilentPlayer extends Fake implements AudioPlayer {
  @override
  PlayerState get playerState => PlayerState(false, ProcessingState.idle);

  @override
  Stream<PlayerState> get playerStateStream => const Stream.empty();

  @override
  Future<void> dispose() async {}
}

class _NoPreview extends InterruptedSessionsNotifier {
  @override
  Future<List<String>> audioOf(String sessionId) async => const [];
}

class _DyingMicrophone implements RecordPlatform {
  @override
  Future<void> create(String recorderId) async {}

  @override
  Future<bool> hasPermission(String recorderId, {bool request = true}) async =>
      true;

  @override
  Future<Stream<Uint8List>> startStream(
    String recorderId,
    RecordConfig config,
  ) async => const Stream.empty();

  @override
  Stream<RecordState> onStateChanged(String recorderId) => const Stream.empty();

  @override
  Future<Amplitude> getAmplitude(String recorderId) async =>
      Amplitude(current: -30, max: -30);

  @override
  Future<String?> stop(String recorderId) async => null;

  @override
  Future<void> dispose(String recorderId) async =>
      throw StateError('the recorder died');

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void _failedSaves() {
  const paths = MethodChannel('plugins.flutter.io/path_provider');
  const notices = MethodChannel('dexterous.com/flutter/local_notifications');
  late Directory docs;
  late AppDatabase db;
  late ProviderContainer container;
  late RecordPlatform realPlatform;
  var documentsReadable = true;

  setUp(() {
    docs = Directory.systemTemp.createTempSync('eng3133_');
    documentsReadable = true;
    realPlatform = RecordPlatform.instance;
    RecordPlatform.instance = _DyingMicrophone();
    TestWidgetsFlutterBinding.instance.defaultBinaryMessenger
      ..setMockMethodCallHandler(
        paths,
        (_) async => documentsReadable
            ? docs.path
            : throw PlatformException(code: 'no_documents'),
      )
      ..setMockMethodCallHandler(notices, (_) async => true);
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        isWebPlatformProvider.overrideWithValue(false),
        signedInAs('u1'),
        inputDeviceNotifierProvider.overrideWith(_FakeInputDeviceNotifier.new),
        interruptedSessionsNotifierProvider.overrideWith(_NoPreview.new),
        audioPlayerFactoryProvider.overrideWithValue(_SilentPlayer.new),
        storageGuardProvider.overrideWithValue(
          StorageGuard(freeBytes: () async => 1 << 30),
        ),
        recordingFinalizationServiceProvider.overrideWithValue(
          RecordingFinalizationService(
            concat: RecordingConcatService(),
            documentsDirFn: () async => throw const FileSystemException('full'),
          ),
        ),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
    RecordPlatform.instance = realPlatform;
    docs.deleteSync(recursive: true);
  });

  Future<void> failToSave(
    WidgetTester tester, {
    required bool finished,
    String owner = 'u1',
    Future<void> Function(RecordingSessionNotifier recording)? beforeStop,
  }) async {
    await tester.runAsync(() async {
      final audio = '${docs.path}/kept_s1.m4a';
      File(audio).writeAsStringSync('AUDIO');
      await db
          .into(db.recordingSessions)
          .insert(
            RecordingSessionsCompanion.insert(
              id: 's1',
              projectId: 'p1',
              genreId: 'g1',
              startedAt: DateTime(2026, 12, 2),
              userId: Value(owner),
              status: const Value('crashed'),
              totalDurationSeconds: const Value(192),
              segmentPathsJson: Value(jsonEncode(finished ? [] : [audio])),
              finalizedAudioPath: Value(finished ? audio : null),
            ),
          );
      final recording = container.read(
        recordingSessionNotifierProvider.notifier,
      );
      await recording.loadInterruptedSession('s1');
      await beforeStop?.call(recording);
      await recording.stopRecording();
    });
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: RecordingStep(
              genreId: 'g1',
              subcategoryId: 's1',
              onRecordingComplete: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> expectListedBehindTheButton(WidgetTester tester) async {
    expect(find.text("Couldn't save"), findsOneWidget);
    expect(
      find.text('The audio was kept in «To save». You can save it from there.'),
      findsOneWidget,
    );
    expect(find.text('Back'), findsNothing);

    await tester.tap(find.text('See To save'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(ParaSalvarRow), findsOneWidget);
    expect(find.text('3:12'), findsOneWidget);
    expect(find.text("Couldn't save"), findsNothing);
    await tester.pumpWidget(const SizedBox());
  }

  testWidgets(
    'a save that fails with the audio kept leads to it in «To save»',
    (tester) async {
      await failToSave(tester, finished: false);

      await expectListedBehindTheButton(tester);
    },
  );

  testWidgets('a continued recording whose new part produced nothing still '
      'leads to the earlier audio', (tester) async {
    await failToSave(
      tester,
      finished: true,
      beforeStop: (recording) async {
        await recording.resumeRecording();
        documentsReadable = false;
      },
    );

    await expectListedBehindTheButton(tester);
  });

  testWidgets('a save that fails on a recording «To save» does not list says '
      'no audio was kept and offers to record again', (tester) async {
    await failToSave(tester, finished: false, owner: 'u2');

    expect(find.text('No audio was kept.'), findsOneWidget);
    expect(find.textContaining('To save'), findsNothing);

    await tester.tap(find.text('Record again'));
    await tester.pump();

    expect(find.text('No audio was kept.'), findsNothing);
    expect(find.text('Tap to Record'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}

const _dontClose = "Don't close the app. The form opens next.";

const _cannotKeepTitle = "This browser can't keep the recording";
const _cannotKeepBody =
    'Leave the private window, free up space on the device or use another '
    'browser.';

void _refusedStarts() {
  var recordersBuilt = 0;

  Future<void> pumpStep(
    WidgetTester tester,
    RecordingState state, {
    String language = 'en',
  }) async {
    recordersBuilt = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          recordingSessionNotifierProvider.overrideWith(
            () => _MutableRecordingSessionNotifier(state),
          ),
          isWebPlatformProvider.overrideWithValue(true),
          inputDeviceNotifierProvider.overrideWith(
            _FakeInputDeviceNotifier.new,
          ),
          storageGuardProvider.overrideWithValue(
            StorageGuard(freeBytes: () async => 1 << 31),
          ),
          webStorageProbeProvider.overrideWithValue(() async => false),
          webAudioRecorderFactoryProvider.overrideWithValue(() {
            recordersBuilt++;
            throw StateError('no recorder expected');
          }),
        ],
        child: MaterialApp(
          locale: Locale(language),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: RecordingStep(
              genreId: 'g1',
              subcategoryId: 's1',
              onRecordingComplete: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> expectNoticeThenReady(WidgetTester tester) async {
    expect(find.text(_cannotKeepTitle), findsOneWidget);
    expect(find.text(_cannotKeepBody), findsOneWidget);

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    expect(find.text(_cannotKeepTitle), findsNothing);
    expect(find.text('Tap to Record'), findsOneWidget);
    expect(find.bySemanticsLabel('0:00'), findsOneWidget);
    expect(find.text('Pause'), findsNothing);
    expect(recordersBuilt, 0);
    await tester.pumpWidget(const SizedBox());
  }

  testWidgets('in the browser says why and stays ready', (tester) async {
    await pumpStep(tester, const RecordingState());

    await tester.tap(find.bySemanticsLabel('Start recording'));
    await tester.pumpAndSettle();

    await expectNoticeThenReady(tester);
  });

  testWidgets('says why in Portuguese', (tester) async {
    await pumpStep(tester, const RecordingState(), language: 'pt');

    await tester.tap(find.bySemanticsLabel('Iniciar gravação'));
    await tester.pumpAndSettle();

    expect(
      find.text('Este navegador não consegue guardar a gravação'),
      findsOneWidget,
    );
    expect(
      find.text(
        'Saia da janela anônima, libere espaço no aparelho ou use outro '
        'navegador.',
      ),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('«Record again» says why and records nothing', (tester) async {
    await pumpStep(
      tester,
      const RecordingState(
        finalizationErrorKind: FinalizationErrorKind.storageUnavailable,
      ),
    );

    await tester.tap(find.text('Record again'));
    await tester.pumpAndSettle();

    expect(find.text('No audio was kept.'), findsNothing);
    await expectNoticeThenReady(tester);
  });
}

final _popScope = find.byType(PopScope<Object?>);

Widget _wrap({
  required RecordingState state,
  _MutableRecordingSessionNotifier? notifier,
  ValueChanged<RecordingResult>? onComplete,
  bool onWeb = false,
  bool startsAtOnce = false,
}) {
  final notif = notifier ?? _MutableRecordingSessionNotifier(state);
  return ProviderScope(
    overrides: [
      recordingSessionNotifierProvider.overrideWith(() => notif),
      isWebPlatformProvider.overrideWithValue(onWeb),
      inputDeviceNotifierProvider.overrideWith(_FakeInputDeviceNotifier.new),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Scaffold(
        body: RecordingStep(
          genreId: 'g1',
          subcategoryId: 's1',
          onRecordingComplete: onComplete ?? (_) {},
          startsAtOnce: startsAtOnce,
        ),
      ),
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('a save that fails', _failedSaves);
  group('a refused start', _refusedStarts);

  testWidgets('in the browser «Record again» starts recording', (tester) async {
    const failed = RecordingState(
      finalizationErrorKind: FinalizationErrorKind.captureInterrupted,
    );
    await tester.pumpWidget(
      _wrap(state: failed, notifier: _RestartableNotifier(failed), onWeb: true),
    );

    await tester.tap(find.text('Record again'));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Pause'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a refused microphone says where to allow it, and «Retry» '
      'records once allowed', (tester) async {
    var allowed = false;
    final notifier = _RefusingNotifier(() => allowed);
    await tester.pumpWidget(
      _wrap(state: const RecordingState(), notifier: notifier, onWeb: true),
    );
    notifier.setStateForTest(const RecordingState(microphoneRefused: true));
    await tester.pump();

    expect(
      find.text("The browser didn't let us use the microphone."),
      findsOne,
    );
    expect(
      find.text('Allow the microphone in the padlock next to the address.'),
      findsOne,
    );
    expect(find.text('Tap to Record'), findsNothing);
    expect(find.text('Minimize'), findsNothing);
    expect(find.byType(RecordingClock), findsNothing);
    expect(find.bySemanticsLabel('Close'), findsOneWidget);
    expect(
      tester.getSemantics(
        find.text("The browser didn't let us use the microphone."),
      ),
      isSemantics(
        isLiveRegion: true,
        label:
            "The browser didn't let us use the microphone.\n"
            'Allow the microphone in the padlock next to the address.',
      ),
    );

    allowed = true;
    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Pause'), findsOne);
    await tester.pumpWidget(const SizedBox());
  });

  for (final (name, shown) in const [
    ('refused', RecordingState(microphoneRefused: true)),
    (
      'nothing kept',
      RecordingState(
        finalizationErrorKind: FinalizationErrorKind.captureInterrupted,
      ),
    ),
  ]) {
    testWidgets('on a narrow web window «Close» leaves the $name card', (
      tester,
    ) async {
      final notifier = _MutableRecordingSessionNotifier(const RecordingState());
      final router = GoRouter(
        initialLocation: '/record',
        routes: [
          GoRoute(
            path: '/record',
            builder: (_, _) => Scaffold(
              body: RecordingStep(
                genreId: 'g1',
                subcategoryId: 's1',
                onRecordingComplete: (_) {},
              ),
            ),
          ),
          GoRoute(path: '/home', builder: (_, _) => const Text('home page')),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            recordingSessionNotifierProvider.overrideWith(() => notifier),
            isWebPlatformProvider.overrideWithValue(true),
            inputDeviceNotifierProvider.overrideWith(
              _FakeInputDeviceNotifier.new,
            ),
          ],
          child: MaterialApp.router(
            routerConfig: router,
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
          ),
        ),
      );
      await tester.pump();
      notifier.setStateForTest(shown);
      await tester.pump();

      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.pumpAndSettle();

      expect(find.text('home page'), findsOneWidget);
      expect(notifier.state.microphoneRefused, isFalse);
      expect(notifier.state.hasFinalizationError, isFalse);
    });

    testWidgets('on a wide web window the $name card has only the menu as its '
        'way out', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final notifier = _MutableRecordingSessionNotifier(const RecordingState());
      await tester.pumpWidget(
        _wrap(state: const RecordingState(), notifier: notifier, onWeb: true),
      );
      await tester.pump();
      notifier.setStateForTest(shown);
      await tester.pump();

      expect(find.bySemanticsLabel('Close'), findsNothing);
      expect(find.byType(RecordingClock), findsNothing);
    });
  }

  testWidgets('arriving to record shows a capture lost elsewhere before '
      'starting another', (tester) async {
    const lost = RecordingState(
      finalizationErrorKind: FinalizationErrorKind.captureInterrupted,
    );
    await tester.pumpWidget(
      _wrap(
        state: lost,
        notifier: _RestartableNotifier(lost),
        onWeb: true,
        startsAtOnce: true,
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('No audio was kept.'), findsOneWidget);
    expect(find.text('Pause'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a new visit to the screen does not show an old refusal', (
    tester,
  ) async {
    const refused = RecordingState(microphoneRefused: true);
    await tester.pumpWidget(_wrap(state: refused, onWeb: true));
    await tester.pump();

    expect(find.text('Retry'), findsNothing);
    expect(find.text('Tap to Record'), findsOne);
  });

  testWidgets('a tablet 1280 wide keeps the phone recording screen with '
      '«Minimize»', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _wrap(state: const RecordingState(isRecording: true)),
    );
    await tester.pump();

    expect(find.text('Minimize'), findsOneWidget);
    expect(
      find.text(
        'You can use the menu while you record. The recording goes on.',
      ),
      findsNothing,
    );
  });

  testWidgets('does not show finalization UI in idle state', (tester) async {
    await tester.pumpWidget(_wrap(state: const RecordingState()));
    await tester.pump();
    expect(find.text(_dontClose), findsNothing);
    expect(find.byType(FinalizingOverlay), findsNothing);
  });

  testWidgets(
    'while saving the screen says Saving and offers nothing to press',
    (tester) async {
      await tester.pumpWidget(
        _wrap(
          state: const RecordingState(
            isRecording: true,
            finalizationStage: FinalizationStage.compressingAudio,
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Saving'), findsNWidgets(2));
      expect(find.text(_dontClose), findsOneWidget);
      expect(
        tester.widget<AppDisc>(find.byType(AppDisc)),
        isA<AppDisc>()
            .having((d) => d.tone, 'tone', DiscTone.working)
            .having((d) => d.pressable, 'pressable', isFalse),
      );
      for (final gone in ['Minimize', 'Pause', 'Stop and save', 'Discard']) {
        expect(find.text(gone), findsNothing, reason: gone);
      }
      expect(tester.hasRunningAnimations, isFalse);
    },
  );

  testWidgets('saving keeps the wave and mutes it and the clock', (
    tester,
  ) async {
    final amplitudes = StreamController<double>.broadcast();
    addTearDown(amplitudes.close);
    final live = RecordingState(
      isRecording: true,
      amplitudeStream: amplitudes.stream,
    );
    final notifier = _MutableRecordingSessionNotifier(live);
    await tester.pumpWidget(_wrap(state: live, notifier: notifier));
    await tester.pump();
    amplitudes.add(0.8);
    await tester.pump();

    notifier.setStateForTest(
      const RecordingState(finalizationStage: FinalizationStage.finalizing),
    );
    await tester.pump();

    final muted = AppColors.light.secondary;
    expect(
      find.byType(ScrollingWaveform),
      paints..rrect(color: muted.withValues(alpha: 0.35)),
    );
    expect(tester.widget<BrushNumber>(find.byType(BrushNumber)).color, muted);
  });

  testWidgets('shows error overlay when finalizationError is set', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        state: const RecordingState(
          finalizationErrorKind: FinalizationErrorKind.noSegments,
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(FinalizingOverlay), findsOneWidget);
    expect(find.text('No audio was kept.'), findsOneWidget);
    // Inline finalization widgets should NOT render in error state.
    expect(find.text(_dontClose), findsNothing);
  });

  testWidgets('«Record again» starts the clock from zero', (tester) async {
    const failed = RecordingState(
      elapsed: Duration(seconds: 192),
      finalizationErrorKind: FinalizationErrorKind.noSegments,
    );
    await tester.pumpWidget(_wrap(state: failed));
    await tester.pump();

    await tester.tap(find.text('Record again'));
    await tester.pump();

    expect(find.bySemanticsLabel('0:00'), findsOneWidget);
    expect(find.bySemanticsLabel('3:12'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('inline UI appears when state transitions idle → finalizing', (
    tester,
  ) async {
    final notifier = _MutableRecordingSessionNotifier(const RecordingState());
    await tester.pumpWidget(
      _wrap(state: const RecordingState(), notifier: notifier),
    );
    await tester.pump();
    expect(find.text(_dontClose), findsNothing);

    notifier.setStateForTest(
      const RecordingState(finalizationStage: FinalizationStage.finalizing),
    );
    await tester.pump();
    expect(find.text(_dontClose), findsOneWidget);
  });

  testWidgets('inline UI dismisses when state transitions finalizing → idle', (
    tester,
  ) async {
    final notifier = _MutableRecordingSessionNotifier(
      const RecordingState(finalizationStage: FinalizationStage.finalizing),
    );
    await tester.pumpWidget(
      _wrap(
        state: const RecordingState(
          finalizationStage: FinalizationStage.finalizing,
        ),
        notifier: notifier,
      ),
    );
    await tester.pump();
    expect(find.text(_dontClose), findsOneWidget);

    notifier.setStateForTest(const RecordingState());
    await tester.pump();
    expect(find.text(_dontClose), findsNothing);
  });

  testWidgets('blocks back navigation while finalizing', (tester) async {
    await tester.pumpWidget(
      _wrap(
        state: const RecordingState(
          finalizationStage: FinalizationStage.compressingAudio,
        ),
      ),
    );
    await tester.pump();

    final popScope = tester.widget<PopScope>(_popScope.first);
    expect(popScope.canPop, isFalse);
  });

  testWidgets('blocks back navigation while error overlay is up', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        state: const RecordingState(
          finalizationErrorKind: FinalizationErrorKind.noSegments,
        ),
      ),
    );
    await tester.pump();
    final popScope = tester.widget<PopScope>(_popScope.first);
    expect(popScope.canPop, isFalse);
  });

  testWidgets('idle, nothing beneath, holds back for Home', (tester) async {
    await tester.pumpWidget(_wrap(state: const RecordingState()));
    await tester.pump();
    final popScope = tester.widget<PopScope>(_popScope.first);
    expect(popScope.canPop, isFalse);
  });

  testWidgets('an auto-stopped result fires onRecordingComplete', (
    tester,
  ) async {
    final notifier = _MutableRecordingSessionNotifier(const RecordingState());
    RecordingResult? completed;
    await tester.pumpWidget(
      _wrap(
        state: const RecordingState(),
        notifier: notifier,
        onComplete: (result) => completed = result,
      ),
    );
    await tester.pump();

    notifier.setStateForTest(
      const RecordingState(
        autoStoppedResult: RecordingResult(
          filePath: '/tmp/auto.m4a',
          durationSeconds: 12,
        ),
      ),
    );
    await tester.pump(); // ref.listen fires, schedules the post-frame callback
    await tester.pump(); // post-frame callback runs

    expect(completed, isNotNull);
    expect(completed!.filePath, '/tmp/auto.m4a');
  });

  testWidgets('a stop that lost quality says so as the form opens', (
    tester,
  ) async {
    final notifier = _MutableRecordingSessionNotifier(const RecordingState());
    await tester.pumpWidget(
      _wrap(state: const RecordingState(), notifier: notifier),
    );
    await tester.pump();

    notifier.setStateForTest(
      const RecordingState(
        autoStoppedResult: RecordingResult(
          filePath: '/tmp/auto.m4a',
          durationSeconds: 12,
          degraded: true,
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 750));

    expect(
      find.text('Saved. The sound may have lost quality.'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('«Stop» that ends with lost quality says so', (tester) async {
    await tester.pumpWidget(
      _wrap(
        state: const RecordingState(isRecording: true),
        notifier: _DegradedStopNotifier(
          const RecordingState(isRecording: true),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.bySemanticsLabel('Stop and save'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 750));

    expect(
      find.text('Saved. The sound may have lost quality.'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
  });
}
