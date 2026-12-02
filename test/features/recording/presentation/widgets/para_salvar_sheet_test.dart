import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/features/recording/data/services/recovery_coordinator.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/interrupted_sessions_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_player_notifier.dart';
import 'package:oral_collector/features/recording/presentation/widgets/para_salvar_sheet.dart';
import 'package:oral_collector/l10n/app_localizations.dart';

class _Player extends Mock implements AudioPlayer {}

class _Phone extends InterruptedSessionsNotifier {
  List<InterruptedSession> get _kept => ref.read(interruptedSessionsProvider);
  set _kept(List<InterruptedSession> kept) =>
      ref.read(interruptedSessionsProvider.notifier).state = kept;

  @override
  Future<List<String>> audioOf(String sessionId) async => const [];

  @override
  Future<void> discard(String sessionId) async =>
      _kept = [..._kept.where((s) => s.sessionId != sessionId)];
}

InterruptedSession _kept(String id, int seconds, DateTime startedAt) =>
    InterruptedSession(
      sessionId: id,
      genreId: 'g',
      subcategoryId: null,
      totalDuration: Duration(seconds: seconds),
      startedAt: startedAt,
      segmentCount: 1,
    );

Future<void> _open(WidgetTester tester) async {
  final player = _Player();
  when(() => player.playerStateStream).thenAnswer((_) => const Stream.empty());
  when(() => player.setAudioSource(any())).thenAnswer((_) async => null);
  when(player.dispose).thenAnswer((_) async {});
  final now = DateTime.now();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        audioPlayerFactoryProvider.overrideWithValue(() => player),
        interruptedSessionsNotifierProvider.overrideWith(_Phone.new),
        interruptedSessionsProvider.overrideWith(
          (_) => [
            _kept('today', 192, DateTime(now.year, now.month, now.day, 14, 32)),
            _kept(
              'yesterday',
              45,
              DateTime(now.year, now.month, now.day - 1, 9, 10),
            ),
          ],
        ),
      ],
      child: MaterialApp(
        locale: const Locale('pt'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => ParaSalvarSheet.show(context),
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('abrir'));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => registerFallbackValue(AudioSource.uri(Uri())));

  testWidgets('each row says when it was kept, the first the most recent', (
    tester,
  ) async {
    await _open(tester);

    expect(find.text('hoje, 14:32 · a mais recente'), findsOneWidget);
    expect(find.text('ontem, 09:10'), findsOneWidget);
  });

  testWidgets('«Descartar todas» asks first; «Cancelar» keeps both', (
    tester,
  ) async {
    await _open(tester);

    await tester.tap(find.text('Descartar todas'));
    await tester.pumpAndSettle();
    expect(find.text('Descartar as 2 gravações?'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.text('3:12'), findsOneWidget);
    expect(find.text('0:45'), findsOneWidget);

    await tester.tap(find.text('Descartar todas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Descartar todas').last);
    await tester.pumpAndSettle();
    expect(find.byType(ParaSalvarSheet), findsNothing);
  });

  testWidgets('on a short screen the title sits below the status bar', (
    tester,
  ) async {
    const statusBar = 47.0;
    tester.view
      ..physicalSize = const Size(390, 360)
      ..devicePixelRatio = 1
      ..padding = const FakeViewPadding(top: statusBar);
    addTearDown(tester.view.reset);

    await _open(tester);

    expect(
      tester.getTopLeft(find.text('Para salvar')).dy,
      greaterThanOrEqualTo(statusBar),
    );
  });
}
