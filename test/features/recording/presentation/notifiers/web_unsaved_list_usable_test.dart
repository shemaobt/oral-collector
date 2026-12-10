/// ENG-519 (fatia 3): a lista de não salvas do navegador passa a funcionar.
///
/// A fatia 1 fez a captura no navegador registrar a sessão, a fatia 2 fez a
/// lista mostrá-la. Faltava abrir: `save()` — o método que a folha chama ao se
/// tocar numa gravação — começava com `if (kIsWeb) return null`, então a
/// gravação aparecia e não abria.
///
/// **Por que o formato é asserido aqui.** `kIsWeb` é constante de compilação e
/// vale `false` na VM, mesmo com `isWebPlatformProvider` sobrescrito: um caso
/// que só perguntasse "veio áudio?" percorreria o caminho do aparelho e ficaria
/// verde sem medir o navegador — foi assim que o caso equivalente da fatia 2
/// ficou verde afirmando algo falso. O caminho do aparelho deduz o formato da
/// extensão do arquivo e só conhece `wav` e `m4a`, então rotularia a gravação
/// do navegador como `m4a`. O formato é a impressão digital de qual ramo
/// respondeu — e não é detalhe interno: ele vira o MIME do upload.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/database/database_provider.dart';
import 'package:oral_collector/core/platform/file_ops.dart' as file_ops;
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/data/repositories/recording_session_repository.dart';
import 'package:oral_collector/features/recording/data/services/recording_concat_service.dart';
import 'package:oral_collector/features/recording/data/services/recording_finalization_service.dart';
import 'package:oral_collector/features/recording/data/services/recovery_coordinator.dart';
import 'package:oral_collector/features/recording/data/services/recovery_disk.dart';
import 'package:oral_collector/features/recording/data/services/segment_paths.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/input_device_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/interrupted_sessions_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_player_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/widgets/para_salvar_row.dart';
import 'package:oral_collector/features/recording/presentation/widgets/para_salvar_sheet.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/app_word_button.dart';
import 'package:oral_collector/shared/widgets/round_button.dart';
import 'package:record/record.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../support/signed_in.dart';

class _MockAudioRecorder extends Mock implements AudioRecorder {}

class _FakeRecordConfig extends Fake implements RecordConfig {}

final _playedUrls = <String>[];

class _SilentPlayer extends Fake implements AudioPlayer {
  @override
  Future<Duration?> setUrl(
    String url, {
    Map<String, String>? headers,
    Duration? initialPosition,
    bool preload = true,
    dynamic tag,
  }) async {
    _playedUrls.add(url);
    return null;
  }

  @override
  PlayerState get playerState => PlayerState(false, ProcessingState.idle);

  @override
  Stream<PlayerState> get playerStateStream => const Stream.empty();

  @override
  Future<void> pause() async {}

  @override
  Future<void> dispose() async {}
}

class _FlakyStore extends RecordingSessionRepository {
  _FlakyStore(super.db);

  String? refusing;

  @override
  Future<RecordingSession?> getById(String id) =>
      id == refusing ? throw StateError('store refused') : super.getById(id);
}

class _FakeInputDeviceNotifier extends InputDeviceNotifier {
  @override
  InputDeviceState build() => const InputDeviceState();

  @override
  Future<void> refresh() async {}
}

/// ffmpeg não roda na VM; a concatenação é emulada copiando os bytes.
class _ByteCopyConcat implements RecordingConcatService {
  @override
  Future<String?> concatSegments({
    required List<String> segmentPaths,
    required String outputPath,
  }) async {
    final out = File(outputPath).openSync(mode: FileMode.write);
    try {
      for (final path in segmentPaths) {
        out.writeFromSync(await File(path).readAsBytes());
      }
    } finally {
      out.closeSync();
    }
    return outputPath;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    registerFallbackValue(_FakeRecordConfig());
    registerFallbackValue(Duration.zero);
    registerFallbackValue(AudioEncoder.opus);
  });

  late Directory docs;
  late AppDatabase db;
  late _FlakyStore sessions;
  late _MockAudioRecorder recorder;
  late StreamController<RecordState> recorderState;
  late List<(Uint8List, String)> playable;

  Uint8List audioBytes() => Uint8List.fromList([0x1a, 0x45, 0xdf, 0xa3, 0x07]);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    docs = await Directory.systemTemp.createTemp('eng519c_');

    const channel = MethodChannel('plugins.flutter.io/path_provider');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (_) async => docs.path);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    db = AppDatabase.forTesting(NativeDatabase.memory());
    sessions = _FlakyStore(db);
    playable = [];
    _playedUrls.clear();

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
    when(
      () => recorder.stop(),
    ).thenAnswer((_) async => 'https://recorder.invalid/captured-blob');
    when(() => recorder.dispose()).thenAnswer((_) async {});
    when(
      () => recorder.isEncoderSupported(any()),
    ).thenAnswer((_) async => true);
  });

  tearDown(() async {
    await recorderState.close();
    await db.close();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (docs.existsSync()) docs.deleteSync(recursive: true);
  });

  ProviderContainer makeContainer({
    required bool isWeb,
    bool appleBrowser = false,
  }) {
    final container = ProviderContainer(
      overrides: [
        signedInAs('user-a'),
        appDatabaseProvider.overrideWithValue(db),
        recordingSessionRepositoryProvider.overrideWithValue(sessions),
        audioPlayerFactoryProvider.overrideWithValue(_SilentPlayer.new),
        readFileBytesProvider.overrideWithValue(
          (key) async => File(key).existsSync()
              ? File(key).readAsBytesSync()
              : Uint8List(0),
        ),
        playableUrlProvider.overrideWithValue((bytes, type) {
          playable.add((bytes, type));
          return 'blob:${playable.length}';
        }),
        isWebPlatformProvider.overrideWithValue(isWeb),
        isAppleBrowserProvider.overrideWithValue(appleBrowser),
        webAudioRecorderFactoryProvider.overrideWithValue(() => recorder),
        inputDeviceNotifierProvider.overrideWith(_FakeInputDeviceNotifier.new),
        recoveryCoordinatorProvider.overrideWith(
          (ref) => RecoveryCoordinator(
            ref,
            disk: RecoveryDisk(documentsPath: () async => docs.path),
          ),
        ),
        recordingFinalizationServiceProvider.overrideWithValue(
          RecordingFinalizationService(
            concat: _ByteCopyConcat(),
            documentsDirFn: () async => docs,
            compressFn: (src, dst) async {
              if (await File(src).length() < 44) return false;
              await File(dst).writeAsBytes(await File(src).readAsBytes());
              return true;
            },
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  /// Uma gravação feita no navegador e abandonada: a captura de produção, do
  /// início ao fim, sem ninguém salvar depois.
  Future<String> captureAndAbandon(ProviderContainer container) async {
    final started = await container
        .read(recordingSessionNotifierProvider.notifier)
        .startRecording('gen_narrative', 'sub_genealogy', projectId: 'proj-1');
    expect(started, isTrue);

    final result = await http.runWithClient(
      container.read(recordingSessionNotifierProvider.notifier).stopRecording,
      () => MockClient((_) async => http.Response.bytes(audioBytes(), 200)),
    );
    expect(result, isNotNull);
    addTearDown(() {
      final leftover = File(result!.filePath);
      if (leftover.existsSync()) leftover.deleteSync();
    });
    return result!.filePath;
  }

  /// A próxima vez que a pessoa abre o aplicativo.
  Future<List<InterruptedSession>> nextLaunch(
    ProviderContainer container,
  ) async {
    await container.read(recoveryCoordinatorProvider).scanOnStartup();
    return container.read(interruptedSessionsProvider);
  }

  group(
    'ENG-519 fatia 3: abrir a gravação que a lista do navegador oferece',
    () {
      test('vem o áudio dela, identificado como o que é', () async {
        final container = makeContainer(isWeb: true);
        final producedKey = await captureAndAbandon(container);

        final offered = await nextLaunch(container);
        expect(offered, hasLength(1));

        final result = await container
            .read(interruptedSessionsNotifierProvider.notifier)
            .save(offered.single.sessionId);

        expect(result, isNotNull, reason: 'aparecer sem abrir não é oferecer');
        expect(result!.filePath, producedKey);
        expect(await file_ops.readFileBytes(result.filePath), audioBytes());
        expect(
          result.format,
          'webm',
          reason: 'o formato diz qual ramo respondeu, e vira o MIME do upload',
        );
        expect(result.sessionId, offered.single.sessionId);
      });

      test('one recorded in Safari is opened as m4a', () async {
        final container = makeContainer(isWeb: true, appleBrowser: true);
        final producedKey = await captureAndAbandon(container);

        final offered = await nextLaunch(container);
        final result = await container
            .read(interruptedSessionsNotifierProvider.notifier)
            .save(offered.single.sessionId);

        expect(result!.filePath, producedKey);
        expect(result.filePath, endsWith('.m4a'));
        expect(result.format, 'm4a');
      });

      test(
        'uma gravação cujos bytes sumiram sai da lista em vez de não abrir',
        () async {
          // O risco de abrir por âncora: a faxina do ENG-426 pode ter levado os
          // bytes. A folha não faz nada com um nulo — a pessoa toca e nada
          // acontece, para sempre. Sair da lista é a resposta honesta.
          final container = makeContainer(isWeb: true);
          final producedKey = await captureAndAbandon(container);
          final offered = await nextLaunch(container);
          expect(offered, hasLength(1));

          await file_ops.deleteFile(producedKey);

          final result = await container
              .read(interruptedSessionsNotifierProvider.notifier)
              .save(offered.single.sessionId);

          expect(result, isNull);
          expect(
            await nextLaunch(container),
            isEmpty,
            reason: 'não pode continuar oferecendo o que não abre',
          );
        },
      );

      test(
        'no aparelho, abrir continua re-finalizando a partir dos segmentos',
        () async {
          final container = makeContainer(isWeb: false);
          const sessionId = 'sess-native';
          final segmentPaths = <String>[];
          for (var i = 0; i < 2; i++) {
            final path = SegmentPaths.forSegment(docs.path, sessionId, i);
            await File(path).writeAsBytes(
              Uint8List.fromList([
                ...'RIFF'.codeUnits,
                ...List<int>.filled(40, 0),
                ...'SEG$i'.codeUnits,
                ...List<int>.filled(64, i + 1),
              ]),
            );
            segmentPaths.add(path);
          }
          await sessions.insertSession(
            RecordingSessionsCompanion.insert(
              id: sessionId,
              userId: const Value('user-a'),
              projectId: 'proj-1',
              genreId: 'genre-1',
              startedAt: DateTime(2026, 8, 12),
              segmentPathsJson: Value(jsonEncode(segmentPaths)),
              totalDurationSeconds: const Value(2.0),
              lastSegmentIndex: const Value(1),
            ),
          );
          await sessions.markCrashed(sessionId);

          final result = await container
              .read(interruptedSessionsNotifierProvider.notifier)
              .save(sessionId);

          expect(
            result,
            isNotNull,
            reason: 'sem âncora, re-deriva dos segmentos',
          );
          final produced = String.fromCharCodes(
            await File(result!.filePath).readAsBytes(),
          );
          expect(produced, contains('SEG0'));
          expect(produced, contains('SEG1'));
        },
      );
    },
  );

  test('on the web a kept recording plays from its storage key, which is no '
      'file on disk', () async {
    final container = makeContainer(isWeb: true);
    await sessions.insertSession(
      RecordingSessionsCompanion.insert(
        id: 'kept',
        userId: const Value('user-a'),
        projectId: 'proj-1',
        genreId: 'genre-1',
        startedAt: DateTime(2026, 12, 6),
        finalizedAudioPath: const Value('web_record_1.m4a'),
      ),
    );
    await sessions.markCrashed('kept');

    final audio = await container
        .read(interruptedSessionsNotifierProvider.notifier)
        .audioOf('kept');

    expect(audio, ['web_record_1.m4a']);
  });

  group('ENG-3142: descartar no navegador, com «Desfazer»', () {
    late ProviderContainer container;
    late InterruptedSessionsNotifier unsaved;
    late Map<String, String> keyOf;

    setUp(() async {
      container = makeContainer(isWeb: true);
      unsaved = container.read(interruptedSessionsNotifierProvider.notifier);
      final keys = [await captureAndAbandon(container)];
      await Future<void>.delayed(const Duration(milliseconds: 5));
      keys.add(await captureAndAbandon(container));
      final offered = await nextLaunch(container);
      expect(offered, hasLength(2));
      keyOf = {
        for (final s in offered)
          s.sessionId: (await sessions.getById(
            s.sessionId,
          ))!.finalizedAudioPath!,
      };
      expect(keyOf.values, unorderedEquals(keys));
    });

    List<String> listed() => [
      for (final s in container.read(interruptedSessionsProvider)) s.sessionId,
    ];

    test('«Desfazer» de uma cujo áudio sumiu não a traz de volta', () async {
      final [one, other] = keyOf.keys.toList();
      await unsaved.putInTrash(one);
      await file_ops.deleteFile(keyOf[one]!);

      expect(await unsaved.giveBack(one), isFalse);
      expect(listed(), [other]);
    });

    test(
      '«Desfazer» depois de recarregar a página ainda a traz de volta',
      () async {
        final [one, _] = keyOf.keys.toList();
        await unsaved.putInTrash(one);

        final reloaded = makeContainer(isWeb: true);
        final given = await reloaded
            .read(interruptedSessionsNotifierProvider.notifier)
            .giveBack(one);

        expect(given, isTrue);
        expect(await nextLaunch(reloaded), hasLength(2));
      },
    );

    test('o aviso que fecha não apaga a gravação que outra aba trouxe de '
        'volta', () async {
      final [one, _] = keyOf.keys.toList();
      await unsaved.putInTrash(one);
      await sessions.markCrashed(one);

      await unsaved.letGo([one]);

      expect(await file_ops.readFileBytes(keyOf[one]!), audioBytes());
      expect((await sessions.getById(one))!.status, 'crashed');
    });

    test('uma que falha ao sair do navegador não segura a outra', () async {
      final [one, other] = keyOf.keys.toList();
      await unsaved.putInTrash(one);
      await unsaved.putInTrash(other);
      sessions.refusing = one;

      await expectLater(unsaved.letGo([one, other]), throwsStateError);

      expect(await file_ops.fileExists(keyOf[other]!), isFalse);
    });
  });

  group('ENG-3142: a janela «Para salvar» no navegador', () {
    late ProviderContainer container;

    Future<void> settle(WidgetTester tester) async {
      await tester.pumpAndSettle();
      for (var i = 0; i < 40; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
      }
      await tester.pumpAndSettle();
    }

    Future<void> open(WidgetTester tester, {bool oneLost = false}) async {
      await tester.runAsync(() async {
        container = makeContainer(isWeb: true);
        final first = await captureAndAbandon(container);
        await Future<void>.delayed(const Duration(milliseconds: 5));
        await captureAndAbandon(container);
        expect(await nextLaunch(container), hasLength(2));
        if (oneLost) await file_ops.deleteFile(first);
      });
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () => ParaSalvarSheet.show(context),
                  child: const Text('abrir'),
                ),
              ),
            ),
          ),
          GoRoute(
            path: '/recovery-confirm',
            builder: (_, _) => const Text('formulário'),
          ),
        ],
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            routerConfig: router,
            locale: const Locale('pt'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
          ),
        ),
      );
      await tester.tap(find.text('abrir'));
      await settle(tester);
    }

    Finder row(int at) => find.byType(ParaSalvarRow).at(at);

    Future<String> keyOf(WidgetTester tester, int at) async {
      final id = tester.widget<ParaSalvarRow>(row(at)).session.sessionId;
      return (await tester.runAsync(
        () => sessions.getById(id),
      ))!.finalizedAudioPath!;
    }

    Future<bool> stored(WidgetTester tester, String key) async =>
        (await tester.runAsync(() => file_ops.fileExists(key)))!;

    Future<void> discard(WidgetTester tester, int at) async {
      await tester.tap(
        find.descendant(of: row(at), matching: find.text('Descartar')),
      );
      await settle(tester);
    }

    Future<void> noticeLeaves(WidgetTester tester) async {
      await tester.pump(const Duration(seconds: 10));
      await settle(tester);
    }

    testWidgets('each row plays its audio from the browser storage', (
      tester,
    ) async {
      await open(tester);

      expect(playable.map((made) => made.$2), ['audio/webm', 'audio/webm']);
      expect(playable.map((made) => made.$1), everyElement(audioBytes()));
      expect(_playedUrls, unorderedEquals(['blob:1', 'blob:2']));
    });

    testWidgets('a row whose audio is gone says so, with no play disc', (
      tester,
    ) async {
      await open(tester, oneLost: true);

      final lost = find.ancestor(
        of: find.text('Arquivo de áudio não encontrado'),
        matching: find.byType(ParaSalvarRow),
      );
      expect(lost, findsOneWidget);
      expect(
        find.descendant(of: lost, matching: find.byType(RoundButton)),
        findsNothing,
      );
    });

    testWidgets('«Descartar» e «Desfazer» dentro de 6 s: ela volta, com o '
        'áudio', (tester) async {
      await open(tester);
      final key = await keyOf(tester, 0);

      await discard(tester, 0);
      expect(find.text('Cancelar'), findsNothing);
      await tester.tap(find.text('Desfazer'));
      await settle(tester);
      await noticeLeaves(tester);

      expect(find.byType(ParaSalvarRow).hitTestable(), findsNWidgets(2));
      expect(await stored(tester, key), isTrue);
    });

    testWidgets('sem «Desfazer», o áudio sai do navegador quando o aviso '
        'fecha, e a outra fica', (tester) async {
      await open(tester);
      final key = await keyOf(tester, 0);
      final other = await keyOf(tester, 1);

      await discard(tester, 0);
      expect(await stored(tester, key), isTrue);
      await noticeLeaves(tester);

      expect(await stored(tester, key), isFalse);
      expect(await stored(tester, other), isTrue);
    });

    testWidgets('duas descartadas no mesmo aviso só saem do navegador quando '
        'ele fecha', (tester) async {
      await open(tester);
      final keys = [await keyOf(tester, 0), await keyOf(tester, 1)];

      await discard(tester, 1);
      await discard(tester, 0);
      expect(find.text('2 gravações descartadas'), findsOneWidget);
      expect(await stored(tester, keys.last), isTrue);
      await noticeLeaves(tester);

      for (final key in keys) {
        expect(await stored(tester, key), isFalse);
      }
    });

    testWidgets(
      'a que sai não deixa espaço a mais antes de «Descartar todas»',
      (tester) async {
        await open(tester);

        await discard(tester, 1);

        final kept = tester.getRect(row(0));
        final foot = tester.getRect(
          find.widgetWithText(AppWordButton, 'Descartar todas'),
        );
        expect(foot.top - kept.bottom, 14);
        await noticeLeaves(tester);
      },
    );

    testWidgets('«Descartar todas» pergunta e, confirmado, leva as duas do '
        'navegador', (tester) async {
      await open(tester);
      final keys = [await keyOf(tester, 0), await keyOf(tester, 1)];

      await tester.tap(find.text('Descartar todas'));
      await settle(tester);
      expect(find.text('Descartar as 2 gravações?'), findsOneWidget);
      await tester.tap(find.text('Descartar todas').last);
      await settle(tester);

      for (final key in keys) {
        expect(await stored(tester, key), isFalse);
      }
    });

    testWidgets('«Descartar todas» logo depois de «Descartar» pergunta só pela '
        'que ficou', (tester) async {
      await open(tester);

      await tester.tap(
        find.descendant(of: row(0), matching: find.text('Descartar')),
      );
      await tester.pump();
      await tester.tap(find.text('Descartar todas'));
      await tester.pumpAndSettle();

      expect(find.text('Descartar a gravação?'), findsOneWidget);
      await tester.tap(find.text('Cancelar'));
      await noticeLeaves(tester);
    });

    testWidgets('«Salvar» numa abre o formulário com ela', (tester) async {
      await open(tester);
      final key = await keyOf(tester, 1);

      await tester.tap(
        find.descendant(of: row(1), matching: find.text('Salvar')),
      );
      await settle(tester);

      expect(find.text('formulário'), findsOneWidget);
      expect(container.read(pendingRecoveryProvider)!.result.filePath, key);
    });
  });
}
