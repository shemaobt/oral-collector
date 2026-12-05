import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/data/repositories/local_recording_repository.dart';
import 'package:oral_collector/features/recording/data/services/local_segment_exporter.dart';
import 'package:oral_collector/features/recording/data/services/waveform_loader.dart';
import 'package:oral_collector/features/recording/presentation/divide_screen.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_detail_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_detail_state.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_player_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/storyteller_names_provider.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/trim_editor_notifier.dart';
import 'package:oral_collector/features/recording/presentation/parts_screen.dart';
import 'package:oral_collector/features/recording/presentation/trim_editor_screen.dart';
import 'package:oral_collector/features/recording/presentation/widgets/cut_wave_card.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/app_button.dart';

import '../../../support/router_app.dart' show FakeAuthNotifier, OnlineSync;

const _recordingId = 'rec-1';
const _total = Duration(minutes: 3);

class _MockPlayer extends Mock implements AudioPlayer {}

class _PlainDetail extends RecordingDetailNotifier {
  @override
  RecordingDetailState build(String arg) => const RecordingDetailState();
}

void main() {
  late AppDatabase db;
  late _MockPlayer player;
  late int playersMade;
  late Duration position;

  setUp(() async {
    playersMade = 0;
    position = Duration.zero;
    player = _MockPlayer();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await LocalRecordingRepository(db).insertRecording(
      LocalRecordingsCompanion(
        id: const Value(_recordingId),
        projectId: const Value('proj'),
        genreId: const Value('g0'),
        durationSeconds: Value(_total.inSeconds.toDouble()),
        fileSizeBytes: const Value(1000),
        format: const Value('m4a'),
        localFilePath: const Value('/audio/story.m4a'),
        uploadStatus: const Value('local'),
        cleaningStatus: const Value('cleaned'),
        recordedAt: Value(DateTime.utc(2026, 5, 1)),
      ),
    );
    when(() => player.dispose()).thenAnswer((_) async {});
    when(() => player.pause()).thenAnswer((_) async {});
    when(() => player.seek(any())).thenAnswer((invocation) async {
      position = invocation.positionalArguments.first as Duration;
    });
    when(() => player.setFilePath(any())).thenAnswer((_) async => _total);
    when(() => player.duration).thenReturn(_total);
    when(() => player.position).thenAnswer((_) => position);
    when(() => player.playing).thenReturn(false);
    when(
      () => player.positionStream,
    ).thenAnswer((_) => const Stream<Duration>.empty());
    when(
      () => player.playerStateStream,
    ).thenAnswer((_) => const Stream<PlayerState>.empty());
  });

  tearDown(() => db.close());

  Future<void> openCut(
    WidgetTester tester, {
    List<Override> overrides = const [],
  }) async {
    tester.view.physicalSize = const Size(400, 1600) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Text('the list')),
        GoRoute(
          path: '/recordings',
          builder: (_, _) => const Text('Gravações'),
        ),
        GoRoute(
          path: '/recording/:id',
          builder: (_, _) => const Text('the recording'),
        ),
        GoRoute(
          path: '/recording/:id/trim',
          builder: (_, state) =>
              TrimEditorScreen(recordingId: state.pathParameters['id']!),
          routes: [
            GoRoute(
              path: 'divide',
              builder: (_, state) =>
                  DivideScreen(recordingId: state.pathParameters['id']!),
              routes: [
                GoRoute(
                  path: 'parts',
                  builder: (_, state) =>
                      PartsScreen(recordingId: state.pathParameters['id']!),
                ),
              ],
            ),
          ],
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          audioPlayerFactoryProvider.overrideWithValue(() {
            playersMade++;
            return player;
          }),
          storytellerNamesProvider.overrideWith((ref) => const {}),
          recordingDetailProvider.overrideWith(_PlainDetail.new),
          localRecordingRepositoryProvider.overrideWithValue(
            LocalRecordingRepository(db),
          ),
          fileExistsProvider.overrideWithValue((_) async => true),
          waveformLoaderProvider.overrideWithValue(
            (path, {required int targetCount}) async =>
                List<double>.filled(targetCount, 0.5),
          ),
          ...overrides,
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('pt'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
        ),
      ),
    );
    await tester.pumpAndSettle();
    unawaited(router.push('/recording/$_recordingId'));
    await tester.pumpAndSettle();
    unawaited(router.push('/recording/$_recordingId/trim'));
    await tester.pumpAndSettle();
  }

  VoidCallback? saveOnCut(WidgetTester tester) => tester
      .widget<AppButton>(find.widgetWithText(AppButton, 'Salvar').first)
      .onPressed;

  Future<void> tapWaveAt(WidgetTester tester, Duration at) async {
    final wave = tester.getRect(
      find
          .descendant(
            of: find.byType(CutWaveCard),
            matching: find.byType(SingleChildScrollView),
          )
          .last,
    );
    await tester.tapAt(
      Offset(
        wave.left + wave.width * at.inMilliseconds / _total.inMilliseconds,
        wave.center.dy,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets('from where «Cortar» listened, «Dividir aqui» divides and '
      '«Desfazer a última» takes it back; back on «Cortar» a division stays; '
      'one player plays, and leaving the editor frees it', (tester) async {
    await openCut(tester);
    await tapWaveAt(tester, const Duration(minutes: 1));
    await tapText(tester, 'Dividir em partes');

    await tapText(tester, 'Dividir aqui · 1:00');
    expect(find.bySemanticsLabel('Divisão em 1:00'), findsOneWidget);
    await tapText(tester, 'Desfazer a última');
    expect(find.text('Nenhuma divisão'), findsOneWidget);

    await tapText(tester, 'Dividir aqui · 1:00');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tapText(tester, 'Dividir em partes');
    expect(find.text('1 divisão · 2 partes'), findsOneWidget);
    expect(playersMade, 1);

    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Fechar').last);
    await tester.pumpAndSettle();
    expect(find.text('the recording'), findsOneWidget);
    verify(() => player.dispose()).called(1);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('the list'), findsOneWidget);
  });

  testWidgets('a division leaves «Salvar» off on «Cortar», and with a stretch '
      'out «Dividir em partes» stays there', (tester) async {
    await openCut(tester);
    await tapWaveAt(tester, const Duration(minutes: 1));
    await tapText(tester, 'Dividir em partes');
    await tapText(tester, 'Dividir aqui · 1:00');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(saveOnCut(tester), isNull);

    ProviderScope.containerOf(tester.element(find.byType(TrimEditorScreen)))
        .read(trimEditorProvider(_recordingId).notifier)
        .confirmExcludedRange(startFraction: 0.1, endFraction: 0.2);
    await tester.pumpAndSettle();

    expect(saveOnCut(tester), isNotNull);
    await tapText(tester, 'Dividir em partes');
    expect(find.text('1 divisão · 2 partes'), findsOneWidget);
    expect(find.text('Parte 2'), findsOneWidget);
    expect(find.text('Parte 3'), findsNothing);
  });

  testWidgets('while «Dividir» saves, back leaves nothing; once saved, '
      'Gravações shows', (tester) async {
    final exported = Completer<List<SplitSegmentSpec>>();
    await openCut(
      tester,
      overrides: [
        authNotifierProvider.overrideWith(FakeAuthNotifier.new),
        syncNotifierProvider.overrideWith(OnlineSync.new),
        localSegmentExporterProvider.overrideWithValue((_) => exported.future),
      ],
    );
    await tapWaveAt(tester, const Duration(minutes: 1));
    await tapText(tester, 'Dividir em partes');
    await tapText(tester, 'Dividir aqui · 1:00');
    await tapText(tester, 'Continuar');
    await tapText(tester, 'Salvar 2 partes');
    await tapText(tester, 'Dividir');

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Voltar para as divisões'));
    await tester.pumpAndSettle();
    expect(find.text('As partes'), findsOneWidget);

    exported.complete(const [
      SplitSegmentSpec(
        id: 'c0',
        title: 'Story',
        localFilePath: '/out/0.m4a',
        durationSeconds: 60,
        fileSizeBytes: 10,
      ),
    ]);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Gravações'), findsOneWidget);
    expect(find.text('Dividida em 2 gravações'), findsOneWidget);
  });
}
