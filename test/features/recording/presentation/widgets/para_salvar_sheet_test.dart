import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/features/recording/data/services/recovery_coordinator.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/interrupted_sessions_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_player_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/widgets/para_salvar_sheet.dart';
import 'package:oral_collector/l10n/app_localizations.dart';

import '../../../../support/text_scale.dart';

class _Player extends Mock implements AudioPlayer {}

class _Phone extends InterruptedSessionsNotifier {
  final _trash = <InterruptedSession>[];

  List<InterruptedSession> get _kept => ref.read(interruptedSessionsProvider);
  set _kept(List<InterruptedSession> kept) =>
      ref.read(interruptedSessionsProvider.notifier).state = kept;

  @override
  Future<List<String>> audioOf(String sessionId) async => const [];

  @override
  Future<void> putInTrash(String sessionId) async {
    _trash.addAll(_kept.where((s) => s.sessionId == sessionId));
    await discard(sessionId);
  }

  @override
  Future<bool> giveBack(String sessionId) async {
    _kept = [..._kept, ..._trash.where((s) => s.sessionId == sessionId)];
    return true;
  }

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

Future<void> _open(
  WidgetTester tester, {
  bool web = false,
  double scale = 1,
}) async {
  final player = _Player();
  when(() => player.playerStateStream).thenAnswer((_) => const Stream.empty());
  when(() => player.setAudioSource(any())).thenAnswer((_) async => null);
  when(player.dispose).thenAnswer((_) async {});
  final now = DateTime.now();
  tester.view.physicalSize =
      (scale > 1 ? const Size(320, 640) : kPhoneSize) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        audioPlayerFactoryProvider.overrideWithValue(() => player),
        interruptedSessionsNotifierProvider.overrideWith(_Phone.new),
        isWebPlatformProvider.overrideWithValue(web),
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
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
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

  testWidgets('«Descartar» asks nothing, and «Desfazer» brings the row '
      'back', (tester) async {
    await _open(tester);

    await tester.tap(find.text('Descartar').last);
    await tester.pumpAndSettle();
    expect(find.text('0:45').hitTestable(), findsNothing);
    expect(find.text('3:12').hitTestable(), findsOneWidget);

    await tester.tap(find.text('Desfazer'));
    await tester.pumpAndSettle();
    expect(find.text('0:45').hitTestable(), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('on the web a row\'s «Descartar» asks first', (tester) async {
    await _open(tester, web: true);

    await tester.tap(find.text('Descartar').last);
    await tester.pumpAndSettle();

    expect(find.text('0:45'), findsOneWidget);
    expect(find.text('Cancelar'), findsOneWidget);
  });

  testWidgets('at 320 dp and text scale 2.0 nothing overflows', (tester) async {
    await _open(tester, scale: 2);

    expectNoOverflow(tester);
    await tester.scrollUntilVisible(find.text('Descartar todas'), 100);
    expect(find.text('Descartar todas').hitTestable(), findsOneWidget);
  });
}
