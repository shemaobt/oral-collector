/// ENG-519 (fatia 1): no aparelho, toda gravação nasce com uma linha de sessão
/// e termina ancorada ao arquivo que produziu. No navegador não havia linha
/// nenhuma — os bytes iam para o armazenamento e o registro do que eles são
/// morria com a aba.
///
/// Estes testes dirigem a captura de produção do navegador do início ao fim
/// (o `isWebPlatformProvider` ligado, a fábrica do gravador substituída, e o
/// `http.runWithClient` para o passo que lê a blob) e depois olham o banco.
/// Nada aqui monta a linha à mão.
///
/// Na VM a fachada `file_ops` resolve para a nativa, então o `stop` escreve um
/// arquivo de verdade em vez de gravar no IndexedDB. É por isso que o áudio é
/// procurado pela mesma fachada que a produção usou para escrevê-lo: a
/// pergunta que interessa — "a âncora aponta para onde os bytes foram parar?"
/// — é a mesma nas duas plataformas.
library;

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:idb_shim/idb_client_memory.dart';
import 'package:logging/logging.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/database/database_provider.dart';
import 'package:oral_collector/core/observability/app_logger.dart';
import 'package:oral_collector/core/platform/file_ops.dart' as file_ops;
import 'package:oral_collector/core/platform/web_file_store.dart';
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/input_device_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_state.dart';
import 'package:record/record.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../support/reported_sessions.dart';
import '../../../../support/signed_in.dart';

class _MockAudioRecorder extends Mock implements AudioRecorder {}

class _FakeRecordConfig extends Fake implements RecordConfig {}

class _FullStore extends WebFileStore {
  _FullStore(super.factory);

  @override
  Future<void> write(String path, Uint8List bytes) async =>
      throw DatabaseError('QuotaExceededError');
}

class _ForgetfulStore extends WebFileStore {
  _ForgetfulStore(super.factory);

  @override
  Future<Uint8List> read(String path) async => Uint8List(0);
}

class _FakeInputDeviceNotifier extends InputDeviceNotifier {
  @override
  InputDeviceState build() => const InputDeviceState();

  @override
  Future<void> refresh() async {}
}

class _FakeStopwatch extends Fake implements Stopwatch {
  _FakeStopwatch(this.now);

  final Duration Function() now;
  Duration _banked = Duration.zero;
  Duration? _since;

  @override
  Duration get elapsed =>
      _banked + (_since == null ? Duration.zero : now() - _since!);

  @override
  void start() => _since ??= now();

  @override
  void stop() {
    _banked = elapsed;
    _since = null;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    registerFallbackValue(_FakeRecordConfig());
    registerFallbackValue(Duration.zero);
    registerFallbackValue(AudioEncoder.opus);
  });

  late AppDatabase db;
  late _MockAudioRecorder recorder;
  late StreamController<RecordState> recorderState;
  late ProviderContainer container;
  late WebFileStore storage;
  int? freeBytes;
  var recordersBuilt = 0;
  var time = Duration.zero;
  var appleBrowser = false;
  var canRecord = {AudioEncoder.aacLc, AudioEncoder.opus};

  Uint8List audioBytes() => Uint8List.fromList([0x1a, 0x45, 0xdf, 0xa3, 0x01]);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    recorder = _MockAudioRecorder();
    recorderState = StreamController<RecordState>.broadcast();
    storage = WebFileStore(newIdbFactoryMemory());
    freeBytes = null;
    recordersBuilt = 0;
    time = Duration.zero;
    appleBrowser = false;
    canRecord = {AudioEncoder.aacLc, AudioEncoder.opus};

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
    when(
      () => recorder.stop(),
    ).thenAnswer((_) async => 'https://recorder.invalid/captured-blob');
    when(() => recorder.dispose()).thenAnswer((_) async {});
    when(() => recorder.isEncoderSupported(any())).thenAnswer(
      (call) async => canRecord.contains(call.positionalArguments[0]),
    );

    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        signedInAs('user-a'),
        isWebPlatformProvider.overrideWithValue(true),
        webStopwatchProvider.overrideWithValue(
          () => _FakeStopwatch(() => time),
        ),
        isAppleBrowserProvider.overrideWith((_) => appleBrowser),
        webAudioRecorderFactoryProvider.overrideWithValue(() {
          recordersBuilt++;
          return recorder;
        }),
        webStorageProbeProvider.overrideWithValue(
          () => storage.keepsTestFile(),
        ),
        webFreeBytesProvider.overrideWithValue(() async => freeBytes),
        inputDeviceNotifierProvider.overrideWith(_FakeInputDeviceNotifier.new),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await recorderState.close();
    await db.close();
  });

  Future<void> startWebRecording({
    String genreId = 'genre-1',
    String subcategoryId = 'sub-1',
  }) async {
    final started = await container
        .read(recordingSessionNotifierProvider.notifier)
        .startRecording(genreId, subcategoryId, projectId: 'project-1');
    expect(started, isTrue);
  }

  Future<RecordingResult> stopWebRecording() async {
    final result = await http.runWithClient(
      container.read(recordingSessionNotifierProvider.notifier).stopRecording,
      () => MockClient((_) async => http.Response.bytes(audioBytes(), 200)),
    );
    expect(result, isNotNull);
    // A gravação escreveu um arquivo de verdade ao lado do teste, porque na VM
    // a fachada é a nativa. Some com ele ao fim do caso.
    addTearDown(() {
      final leftover = File(result!.filePath);
      if (leftover.existsSync()) leftover.deleteSync();
    });
    return result!;
  }

  Future<void> expectRefusedStart() async {
    final started = await container
        .read(recordingSessionNotifierProvider.notifier)
        .startRecording('genre-1', 'sub-1', projectId: 'project-1');

    expect(started, isFalse);
    final state = container.read(recordingSessionNotifierProvider);
    expect(state.browserCannotKeepAudio, isTrue);
    expect(state.isRecording, isFalse);
    expect(recordersBuilt, 0);
    expect(await db.select(db.recordingSessions).get(), isEmpty);
  }

  group('the duration is the time really recorded', () {
    RecordingSessionNotifier notifier() =>
        container.read(recordingSessionNotifierProvider.notifier);
    Duration shown() =>
        container.read(recordingSessionNotifierProvider).elapsed;
    void pass(int seconds) => time += Duration(seconds: seconds);

    test('a take whose page froze for 50 s keeps its real length', () async {
      await startWebRecording();
      pass(50);

      final result = await stopWebRecording();

      expect(result.durationSeconds, 50);
      final row = await db.select(db.recordingSessions).getSingle();
      expect(row.finalizedDurationSeconds, 50);
    });

    test('neither of two pauses counts', () async {
      await startWebRecording();
      pass(10);
      await notifier().pauseRecording();
      expect(shown(), const Duration(seconds: 10));
      pass(100);
      await notifier().resumeRecording();
      pass(20);
      await notifier().pauseRecording();
      pass(100);
      await notifier().resumeRecording();
      pass(5);

      final result = await stopWebRecording();

      expect(result.durationSeconds, 35);
    });

    test('the clock on screen catches up when the page returns', () async {
      await startWebRecording();
      pass(50);
      await Future<void>.delayed(const Duration(milliseconds: 1100));

      expect(shown(), const Duration(seconds: 50));
    });

    test('a discarded take keeps its real length', () async {
      await startWebRecording();
      pass(50);

      await http.runWithClient(
        notifier().discardRecording,
        () => MockClient((_) async => http.Response.bytes(audioBytes(), 200)),
      );

      final row = await db.select(db.recordingSessions).getSingle();
      addTearDown(() {
        final leftover = File(row.finalizedAudioPath!);
        if (leftover.existsSync()) leftover.deleteSync();
      });
      expect(row.finalizedDurationSeconds, 50);
    });
  });

  group('asking before the start', () {
    Future<bool> ask() => container
        .read(recordingSessionNotifierProvider.notifier)
        .askBeforeStart();

    test(
      'leaves no session, and the start does not ask the browser again',
      () async {
        expect(await ask(), isTrue);
        expect(await db.select(db.recordingSessions).get(), isEmpty);

        await startWebRecording();

        expect(recordersBuilt, 1);
        verify(() => recorder.hasPermission()).called(1);
      },
    );

    test(
      'a refused microphone is answered before anything is created',
      () async {
        when(() => recorder.hasPermission()).thenAnswer((_) async => false);

        expect(await ask(), isFalse);

        expect(
          container.read(recordingSessionNotifierProvider).microphoneRefused,
          isTrue,
        );
        expect(await db.select(db.recordingSessions).get(), isEmpty);
      },
    );

    test('allowing the microphone after a refusal clears the notice', () async {
      when(() => recorder.hasPermission()).thenAnswer((_) async => false);
      expect(await ask(), isFalse);

      when(() => recorder.hasPermission()).thenAnswer((_) async => true);
      expect(await ask(), isTrue);

      expect(
        container.read(recordingSessionNotifierProvider).microphoneRefused,
        isFalse,
      );
    });

    test(
      'a browser that cannot keep the audio is answered before the count',
      () async {
        freeBytes = 50 * 1024 * 1024 - 1;

        expect(await ask(), isFalse);

        expect(
          container
              .read(recordingSessionNotifierProvider)
              .browserCannotKeepAudio,
          isTrue,
        );
        expect(recordersBuilt, 0);
      },
    );
  });

  test('a storage that refuses the test file starts nothing and is not '
      'reported as a fault', () async {
    final reporter = ReportedSessions();
    installLogging(reporter: reporter);
    addTearDown(Logger.root.clearListeners);
    storage = _FullStore(newIdbFactoryMemory());

    await expectRefusedStart();

    expect(reporter.errors, isEmpty);
  });

  test('a storage that does not give the test file back starts nothing and '
      'keeps nothing', () async {
    storage = _ForgetfulStore(newIdbFactoryMemory());

    await expectRefusedStart();

    expect(await storage.listKeys(), isEmpty);
  });

  test('less than 50 MB free starts nothing', () async {
    freeBytes = 50 * 1024 * 1024 - 1;

    await expectRefusedStart();
  });

  for (final (name, reported) in const [
    ('50 MB free', 50 * 1024 * 1024),
    ('no figure for the free space', null),
  ]) {
    test('with $name the recording starts and the test file is gone', () async {
      freeBytes = reported;

      await startWebRecording();

      expect(recordersBuilt, 1);
      expect(
        container.read(recordingSessionNotifierProvider).isRecording,
        isTrue,
      );
      expect(await storage.listKeys(), isEmpty);
    });
  }

  test(
    'a gravação no navegador deixa uma sessão apontando para o áudio',
    () async {
      await startWebRecording();
      final producedKey = (await stopWebRecording()).filePath;

      final sessions = await container
          .read(recordingSessionRepositoryProvider)
          .findFinishedSessions();

      expect(
        sessions,
        hasLength(1),
        reason: 'a captura no navegador tem de deixar uma sessão concluída',
      );
      final session = sessions.single;
      expect(
        session.finalizedAudioPath,
        producedKey,
        reason:
            'a âncora tem de nomear o endereço onde os bytes foram escritos',
      );
      expect(
        await file_ops.readFileBytes(session.finalizedAudioPath!),
        equals(audioBytes()),
        reason:
            'o áudio tem de ser encontrável a partir do que a sessão registrou',
      );
    },
  );

  test('o resultado da captura no navegador carrega o id da sessão', () async {
    await startWebRecording();

    final result = await http.runWithClient(
      container.read(recordingSessionNotifierProvider.notifier).stopRecording,
      () => MockClient((_) async => http.Response.bytes(audioBytes(), 200)),
    );
    addTearDown(() {
      final leftover = File(result!.filePath);
      if (leftover.existsSync()) leftover.deleteSync();
    });

    final sessions = await container
        .read(recordingSessionRepositoryProvider)
        .findFinishedSessions();

    expect(result!.sessionId, isNotNull);
    expect(result.sessionId, sessions.single.id);
  });

  test('a sessão do navegador nasce com a categoria da gravação', () async {
    await startWebRecording(
      genreId: 'gen_narrative',
      subcategoryId: 'sub_genealogy',
    );

    final active = await container
        .read(recordingSessionRepositoryProvider)
        .findActiveSessions();

    expect(active, hasLength(1));
    expect(active.single.genreId, 'gen_narrative');
    expect(active.single.subcategoryId, 'sub_genealogy');
    expect(active.single.userId, 'user-a', reason: 'quem gravou');

    // Esta cena é também a da aba fechada no meio da gravação: a linha fica
    // aberta e sem âncora, porque a âncora só é escrita no stop. Sem âncora
    // ela não protege byte nenhum da faxina — e não há byte a proteger, já
    // que no navegador os bytes também só chegam ao armazenamento no stop.
    expect(active.single.finalizedAudioPath, isNull);
    expect(
      await container
          .read(recordingSessionRepositoryProvider)
          .getLiveAudioAnchors(),
      isEmpty,
      reason: 'uma sessão sem áudio não pode desligar a faxina para sempre',
    );
  });

  test(
    'duas gravações seguidas no navegador não colidem de sessão nem de áudio',
    () async {
      await startWebRecording();
      final firstKey = (await stopWebRecording()).filePath;

      // Uma segunda aba grava com o mesmo código; o que separa as duas é a
      // chave, montada a partir do relógio. Duas capturas no mesmo milissegundo
      // se sobreporiam — o que este caso pede é que o id da sessão e a âncora
      // andem juntos, cada sessão apontando para o seu próprio áudio.
      await startWebRecording();
      final secondKey = (await stopWebRecording()).filePath;

      final sessions = await container
          .read(recordingSessionRepositoryProvider)
          .findFinishedSessions();

      expect(sessions, hasLength(2));
      expect(sessions.map((s) => s.id).toSet(), hasLength(2));
      expect(sessions.map((s) => s.finalizedAudioPath).toSet(), {
        firstKey,
        secondKey,
      });
    },
  );

  for (final (browser, apple, possible, asked, kept) in [
    (
      'Safari',
      true,
      {AudioEncoder.aacLc, AudioEncoder.opus},
      AudioEncoder.aacLc,
      'm4a',
    ),
    (
      'another browser',
      false,
      {AudioEncoder.aacLc, AudioEncoder.opus},
      AudioEncoder.opus,
      'webm',
    ),
    (
      'Safari that cannot record AAC',
      true,
      {AudioEncoder.opus},
      AudioEncoder.opus,
      'webm',
    ),
    (
      'another browser that cannot record Opus',
      false,
      {AudioEncoder.aacLc},
      AudioEncoder.aacLc,
      'm4a',
    ),
  ]) {
    test('in $browser the recorder is asked for ${asked.name} and the audio '
        'is kept as $kept', () async {
      appleBrowser = apple;
      canRecord = possible;

      await startWebRecording();
      final result = await stopWebRecording();

      final config =
          verify(
                () => recorder.start(captureAny(), path: any(named: 'path')),
              ).captured.single
              as RecordConfig;
      expect(config.encoder, asked);
      expect(result.format, kept);
      expect(result.filePath, endsWith('.$kept'));
      final session =
          (await container
                  .read(recordingSessionRepositoryProvider)
                  .findFinishedSessions())
              .single;
      expect(session.finalizedAudioPath, result.filePath);
    });
  }

  test('uma captura que não produz áudio não deixa sessão concluída', () async {
    when(() => recorder.stop()).thenAnswer((_) async => null);

    await startWebRecording();
    final result = await container
        .read(recordingSessionNotifierProvider.notifier)
        .stopRecording();

    expect(result, isNull);
    final repo = container.read(recordingSessionRepositoryProvider);
    expect(
      await repo.findFinishedSessions(),
      isEmpty,
      reason: 'sem áudio não há o que a fatia 2 possa oferecer',
    );
    expect(
      await repo.findActiveSessions(),
      isEmpty,
      reason: 'uma sessão que ficasse ativa apareceria como gravação em curso',
    );
  });
}
