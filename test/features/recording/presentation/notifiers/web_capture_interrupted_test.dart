import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/database/database_provider.dart';
import 'package:oral_collector/core/platform/file_ops.dart' as file_ops;
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/input_device_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_state.dart';
import 'package:record/record.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../support/signed_in.dart';

class _MockAudioRecorder extends Mock implements AudioRecorder {}

class _FakeRecordConfig extends Fake implements RecordConfig {}

class _FakeInputDeviceNotifier extends InputDeviceNotifier {
  @override
  InputDeviceState build() => const InputDeviceState();

  @override
  Future<void> refresh() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    registerFallbackValue(_FakeRecordConfig());
    registerFallbackValue(Duration.zero);
  });

  late _MockAudioRecorder recorder;
  late StreamController<RecordState> recorderState;
  late ProviderContainer container;
  // Desde o ENG-519 a captura no navegador abre uma linha de sessão, então
  // estes casos passam pelo banco. Em memória, como os do aparelho.
  late AppDatabase db;
  late bool appleBrowser;
  late bool leaveAsks;

  setUp(() {
    appleBrowser = false;
    leaveAsks = false;
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    recorder = _MockAudioRecorder();
    recorderState = StreamController<RecordState>.broadcast();

    when(() => recorder.hasPermission()).thenAnswer((_) async => true);
    when(
      () => recorder.start(any(), path: any(named: 'path')),
    ).thenAnswer((_) async {});
    when(
      () => recorder.onAmplitudeChanged(any()),
    ).thenAnswer((_) => const Stream<Amplitude>.empty());
    when(
      () => recorder.onStateChanged(),
    ).thenAnswer((_) => recorderState.stream);
    when(() => recorder.stop()).thenAnswer((_) async => null);
    when(() => recorder.dispose()).thenAnswer((_) async {});
    when(
      () => recorder.isEncoderSupported(AudioEncoder.opus),
    ).thenAnswer((_) async => true);
    when(
      () => recorder.isEncoderSupported(AudioEncoder.aacLc),
    ).thenAnswer((_) async => true);

    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        signedInAs('user-a'),
        isWebPlatformProvider.overrideWithValue(true),
        isAppleBrowserProvider.overrideWith((_) => appleBrowser),
        webAudioRecorderFactoryProvider.overrideWithValue(() => recorder),
        inputDeviceNotifierProvider.overrideWith(_FakeInputDeviceNotifier.new),
        leaveWarningProvider.overrideWithValue((on) => leaveAsks = on),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await recorderState.close();
    await db.close();
  });

  RecordingState state() => container.read(recordingSessionNotifierProvider);

  Future<void> startRecording() async {
    final ok = await container
        .read(recordingSessionNotifierProvider.notifier)
        .startRecording('genre-1', 'sub-1');
    expect(ok, isTrue);
    expect(state().isRecording, isTrue);
  }

  test('ENG-408: when the browser ends capture on its own, the person is told '
      'right away instead of at stop', () async {
    await startRecording();

    // Something took the microphone: the MediaRecorder leaves the recording
    // state without anyone pressing stop.
    recorderState.add(RecordState.stop);
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(
      state().isRecording,
      isFalse,
      reason: 'the session is over whether the app noticed it or not',
    );
    expect(
      state().finalizationErrorKind,
      FinalizationErrorKind.captureInterrupted,
      reason: 'the person must learn this now, not 18 minutes later',
    );
  });

  test(
    'ENG-408: the elapsed counter stops counting once capture is gone',
    () async {
      await startRecording();
      await Future<void>.delayed(const Duration(milliseconds: 1100));
      expect(
        state().elapsed,
        greaterThan(Duration.zero),
        reason: 'the counter runs while capture is live',
      );

      recorderState.add(RecordState.stop);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final frozenAt = state().elapsed;

      await Future<void>.delayed(const Duration(milliseconds: 1200));

      expect(
        state().elapsed,
        frozenAt,
        reason:
            'a counter that keeps climbing over a dead microphone is the '
            'reason someone recorded 18 minutes of nothing',
      );
    },
  );

  test('a recorder that pauses or resumes is not an interruption', () async {
    await startRecording();

    recorderState
      ..add(RecordState.pause)
      ..add(RecordState.record);
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(state().isRecording, isTrue);
    expect(state().finalizationErrorKind, isNull);
  });

  test(
    'the stop the user asked for is not reported as an interruption',
    () async {
      await startRecording();

      final stopping = container
          .read(recordingSessionNotifierProvider.notifier)
          .stopRecording();
      // record emits the same stop event for a solicited stop.
      recorderState.add(RecordState.stop);
      await stopping;
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(
        state().finalizationErrorKind,
        FinalizationErrorKind.noAudio,
        reason:
            'this recorder produced no blob; that is the honest kind, and the '
            'interruption watcher must not overwrite it',
      );
    },
  );

  test('a refused microphone starts no session and reads refused, and trying '
      'again asks the browser again', () async {
    var allowed = false;
    var asked = 0;
    when(() => recorder.hasPermission()).thenAnswer((_) async {
      asked++;
      return allowed;
    });
    final notifier = container.read(recordingSessionNotifierProvider.notifier);

    expect(await notifier.startRecording('genre-1', 'sub-1'), isFalse);

    expect(state().microphoneRefused, isTrue);
    expect(state().isRecording, isFalse);
    expect(await db.select(db.recordingSessions).get(), isEmpty);

    allowed = true;
    await startRecording();

    expect(asked, 2);
    expect(state().microphoneRefused, isFalse);
  });

  group('«Descartar» keeps the audio in the browser until its notice '
      'closes', () {
    final audio = Uint8List.fromList([0x1a, 0x45, 0xdf, 0xa3, 0x01]);

    setUp(() {
      when(
        () => recorder.stop(),
      ).thenAnswer((_) async => 'https://recorder.invalid/captured-blob');
    });

    RecordingSessionNotifier notifier() =>
        container.read(recordingSessionNotifierProvider.notifier);

    Future<({String sessionId, String key})> discard() async {
      await startRecording();
      final discarded = await http.runWithClient(
        notifier().discardRecording,
        () => MockClient((_) async => http.Response.bytes(audio, 200)),
      );
      final key = (await db.select(db.recordingSessions).getSingle())
          .finalizedAudioPath;
      expect(key, isNotNull, reason: 'the discarded row still names its audio');
      addTearDown(() {
        final leftover = File(key!);
        if (leftover.existsSync()) leftover.deleteSync();
      });
      expect(await file_ops.readFileBytes(key!), equals(audio));
      return (sessionId: discarded!.sessionId, key: key);
    }

    test('«Desfazer» gives the recording back to its form', () async {
      final (:sessionId, :key) = await discard();

      final (:form, :keptForLater) = await notifier().giveBackDiscarded(
        sessionId,
      );
      final back = form;
      await notifier().forgetDiscarded(sessionId);

      expect(keptForLater, isFalse);
      expect(back?.filePath, key);
      expect(back?.sessionId, sessionId);
      expect(container.read(pendingRecordingDecisionProvider), back);
      expect(
        await file_ops.readFileBytes(key),
        equals(audio),
        reason:
            'the notice still closes after «Desfazer»; that must not '
            'take the audio the form now plays',
      );
    });

    test('«Desfazer» gives a Safari recording back as m4a', () async {
      appleBrowser = true;
      final (:sessionId, :key) = await discard();

      final back = (await notifier().giveBackDiscarded(sessionId)).form;

      expect(back?.filePath, key);
      expect(key, endsWith('.m4a'));
      expect(back?.format, 'm4a');
    });

    test('with no «Desfazer», the audio leaves the browser once the notice '
        'closes', () async {
      final (:sessionId, :key) = await discard();

      await notifier().forgetDiscarded(sessionId);

      expect(await file_ops.fileExists(key), isFalse);
      expect((await notifier().giveBackDiscarded(sessionId)).form, isNull);
    });

    Future<RecordingSession> row(String id) => container
        .read(recordingSessionRepositoryProvider)
        .getById(id)
        .then((row) => row!);

    test('«Desfazer» while a second recording goes keeps the first in «Para '
        'salvar» and opens no form', () async {
      final (sessionId: first, :key) = await discard();
      await startRecording();
      final second = state().sessionId;

      final back = await notifier().giveBackDiscarded(first);

      expect(back.form, isNull);
      expect(back.keptForLater, isTrue);
      expect(container.read(pendingRecordingDecisionProvider), isNull);
      final toSave = await container
          .read(recordingSessionRepositoryProvider)
          .findCrashedSessions('user-a');
      expect(toSave.map((s) => s.id), [first]);
      expect(await file_ops.readFileBytes(key), equals(audio));
      expect(state().isRecording, isTrue);
      expect(state().sessionId, second);
      expect((await row(second!)).status, 'active');
    });

    test('the notice closing with no «Desfazer» while a second recording '
        'goes discards only the first', () async {
      final (sessionId: first, :key) = await discard();
      await startRecording();
      final second = state().sessionId;

      await notifier().forgetDiscarded(first);

      expect(await file_ops.fileExists(key), isFalse);
      expect((await row(first)).status, 'discarded');
      expect(state().isRecording, isTrue);
      expect(state().sessionId, second);
      expect((await row(second!)).status, 'active');
    });

    void leaveNoAudioBehind() => addTearDown(() async {
      for (final row in await db.select(db.recordingSessions).get()) {
        final leftover = File(row.finalizedAudioPath ?? '');
        if (leftover.existsSync()) leftover.deleteSync();
      }
    });

    test('while «Descartar» is storing the audio, record starts no second '
        'recording', () async {
      leaveNoAudioBehind();
      await startRecording();
      final held = Completer<http.Response>();
      final discarding = http.runWithClient(
        notifier().discardRecording,
        () => MockClient((_) => held.future),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));

      await notifier().startRecording('genre-1', 'sub-1');
      held.complete(http.Response.bytes(audio, 200));
      await discarding;

      expect(await db.select(db.recordingSessions).get(), hasLength(1));
      expect(state().isRecording, isFalse);
    });

    test(
      'a start nobody wants any more leaves no audio in the browser',
      () async {
        leaveNoAudioBehind();
        await http.runWithClient(
          () => notifier().startRecording(
            'genre-1',
            'sub-1',
            stillWanted: () => false,
          ),
          () => MockClient((_) async => http.Response.bytes(audio, 200)),
        );

        final key = (await db.select(db.recordingSessions).getSingle())
            .finalizedAudioPath;
        expect(key == null || !await file_ops.fileExists(key), isTrue);
      },
    );
  });

  group('leaving the page asks first (ENG-2816)', () {
    RecordingSessionNotifier notifier() =>
        container.read(recordingSessionNotifierProvider.notifier);

    Future<void> askedUntilStored(Future<Object?> Function() end) async {
      when(
        () => recorder.stop(),
      ).thenAnswer((_) async => 'https://b.invalid/a');
      addTearDown(() async {
        for (final row in await db.select(db.recordingSessions).get()) {
          final leftover = File(row.finalizedAudioPath ?? '');
          if (leftover.existsSync()) leftover.deleteSync();
        }
      });
      final held = Completer<http.Response>();
      final ending = http.runWithClient(
        end,
        () => MockClient((_) => held.future),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(leaveAsks, isTrue, reason: 'the audio is not stored yet');

      held.complete(http.Response.bytes(const [1], 200));
      await ending;

      expect(leaveAsks, isFalse);
    }

    test('from the start of a take, through a pause, until the stopped audio '
        'is stored', () async {
      notifier();
      expect(leaveAsks, isFalse);

      await startRecording();
      expect(leaveAsks, isTrue);
      await notifier().pauseRecording();
      expect(leaveAsks, isTrue);
      await notifier().resumeRecording();
      expect(leaveAsks, isTrue);
      await notifier().pauseRecording();

      await askedUntilStored(notifier().stopRecording);
    });

    test('until a discarded take is stored', () async {
      await startRecording();

      await askedUntilStored(notifier().discardRecording);
    });

    test('not after the browser ends the capture on its own', () async {
      await startRecording();

      recorderState.add(RecordState.stop);
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(leaveAsks, isFalse);
    });

    test('not after a stop that left no audio', () async {
      await startRecording();

      await notifier().stopRecording();

      expect(leaveAsks, isFalse);
    });
  });
}
