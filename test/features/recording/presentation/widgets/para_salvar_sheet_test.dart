import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/features/recording/data/services/recovery_coordinator.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/interrupted_sessions_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_player_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/widgets/para_salvar_row.dart';
import 'package:oral_collector/features/recording/presentation/widgets/para_salvar_sheet.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/app_button.dart';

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

InterruptedSession _kept(
  String id,
  int seconds,
  DateTime startedAt, {
  bool finished = false,
}) => InterruptedSession(
  sessionId: id,
  genreId: 'g',
  subcategoryId: null,
  totalDuration: Duration(seconds: seconds),
  startedAt: startedAt,
  segmentCount: 1,
  finished: finished,
);

Future<void> _open(
  WidgetTester tester, {
  bool web = false,
  bool onlyOne = false,
}) async {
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
        isWebPlatformProvider.overrideWithValue(web),
        interruptedSessionsProvider.overrideWith(
          (_) => [
            _kept('today', 192, DateTime(now.year, now.month, now.day, 14, 32)),
            if (!onlyOne)
              _kept(
                'yesterday',
                45,
                DateTime(now.year, now.month, now.day - 1, 9, 10),
                finished: true,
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

  testWidgets('«Continuar gravando» shows only on the interrupted 3:12, '
      'not on the finished 0:45', (tester) async {
    await _open(tester);

    final link = find.text('Continuar gravando');
    expect(link, findsOneWidget);
    final row = find.ancestor(of: link, matching: find.byType(ParaSalvarRow));
    expect(tester.widget<ParaSalvarRow>(row).session.sessionId, 'today');
  });

  testWidgets('on the web no row offers «Continuar gravando»', (tester) async {
    await _open(tester, web: true);

    expect(find.text('Continuar gravando'), findsNothing);
    expect(find.text('Salvar'), findsNWidgets(2));
  });

  testWidgets('«Descartar todas» with one recording asks in the singular', (
    tester,
  ) async {
    await _open(tester, onlyOne: true);

    await tester.tap(find.text('Descartar todas'));
    await tester.pumpAndSettle();

    expect(find.text('Descartar a gravação?'), findsOneWidget);
    expect(find.text('Descartar todas'), findsOneWidget);
    expect(find.widgetWithText(AppButton, 'Descartar'), findsOneWidget);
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
