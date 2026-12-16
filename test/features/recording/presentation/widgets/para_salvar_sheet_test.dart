import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/observability/error_reporter.dart';
import 'package:oral_collector/core/providers/active_project_provider.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_notifier.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_state.dart';
import 'package:oral_collector/features/recording/data/services/recovery_coordinator.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/interrupted_sessions_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_player_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_state.dart';
import 'package:oral_collector/features/recording/presentation/widgets/para_salvar_row.dart';
import 'package:oral_collector/features/recording/presentation/widgets/para_salvar_sheet.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/app_button.dart';

import '../../../../support/reported_sessions.dart';
import '../../../../support/text_scale.dart';

class _Player extends Fake implements AudioPlayer {
  bool _playing = false;

  @override
  PlayerState get playerState => PlayerState(_playing, ProcessingState.ready);

  @override
  Stream<PlayerState> get playerStateStream => const Stream.empty();

  @override
  Future<Duration?> setAudioSource(
    AudioSource source, {
    bool preload = true,
    int? initialIndex,
    Duration? initialPosition,
  }) async => null;

  @override
  Future<void> play() async => _playing = true;

  @override
  Future<void> pause() async => _playing = false;

  @override
  Future<void> dispose() async {}
}

const _inA = Project(id: 'a', name: 'Kwanga', languageId: 'l');
const _inB = Project(id: 'b', name: 'Tupi', languageId: 'l');

class _TwoProjects extends ProjectNotifier {
  @override
  ProjectState build() =>
      const ProjectState(activeProject: _inB, projects: [_inA, _inB]);

  @override
  Future<void> setActiveProject(Project project) async =>
      state = state.copyWith(activeProject: project);
}

final _saving = Completer<void>();

class _Listing extends Fake implements RecoveryCoordinator {
  @override
  Future<void> refresh() async {}
}

class _Phone extends InterruptedSessionsNotifier {
  final _trash = <InterruptedSession>[];
  final _refusing = <String>{};
  var _throwsOnceBack = false;
  SaveFailed? failing;
  Future<void> joining = Future.value();

  @override
  Future<RecordingResult?> save(String sessionId) async {
    if (failing case final failed?) {
      await joining;
      throw failed;
    }
    await _saving.future;
    return RecordingResult(filePath: sessionId, durationSeconds: 1);
  }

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
    if (_refusing.remove(sessionId)) return false;
    _kept = [..._kept, ..._trash.where((s) => s.sessionId == sessionId)];
    if (_throwsOnceBack) throw const FileSystemException('note stuck');
    return true;
  }

  @override
  Future<void> discard(String sessionId) async =>
      _kept = [..._kept.where((s) => s.sessionId != sessionId)];
}

InterruptedSession _kept(
  String id,
  int seconds,
  DateTime startedAt, {
  bool finished = false,
  String projectId = '',
}) => InterruptedSession(
  sessionId: id,
  projectId: projectId,
  genreId: 'g',
  subcategoryId: null,
  totalDuration: Duration(seconds: seconds),
  startedAt: startedAt,
  segmentCount: 1,
  finished: finished,
);

Future<_Player> _open(
  WidgetTester tester, {
  bool web = false,
  double scale = 1,
  bool onlyOne = false,
  String madeIn = '',
  Size? screen,
  ErrorReporter reporter = const NoopErrorReporter(),
}) async {
  final player = _Player();
  final now = DateTime.now();
  tester.view.physicalSize =
      (screen ?? (scale > 1 ? const Size(320, 640) : kPhoneSize)) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        audioPlayerFactoryProvider.overrideWithValue(() => player),
        interruptedSessionsNotifierProvider.overrideWith(_Phone.new),
        isWebPlatformProvider.overrideWithValue(web),
        projectNotifierProvider.overrideWith(_TwoProjects.new),
        errorReporterProvider.overrideWithValue(reporter),
        recoveryCoordinatorProvider.overrideWith((_) => _Listing()),
        interruptedSessionsProvider.overrideWith(
          (_) => [
            _kept(
              'today',
              192,
              DateTime(now.year, now.month, now.day, 14, 32),
              projectId: madeIn,
            ),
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
  return player;
}

ProviderContainer _app(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.text('abrir')));

Future<void> _discard(WidgetTester tester, String length) async {
  final row = find.ancestor(
    of: find.text(length),
    matching: find.byType(ParaSalvarRow),
  );
  await tester.tap(
    find.descendant(of: row.first, matching: find.text('Descartar')),
  );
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

  testWidgets('a second «Descartar» within 6 s joins the notice, and '
      '«Desfazer» brings both back', (tester) async {
    await _open(tester);

    await _discard(tester, '0:45');
    await _discard(tester, '3:12');
    expect(find.text('2 gravações descartadas'), findsOneWidget);
    await tester.tap(find.text('Desfazer'));
    await tester.pumpAndSettle();

    expect([
      for (final s in _app(tester).read(interruptedSessionsProvider))
        s.sessionId,
    ], unorderedEquals(['today', 'yesterday']));
  });

  testWidgets('a «Desfazer» that gives one of two back nothing says so, and '
      '«Tentar de novo» asks for it again', (tester) async {
    final reported = ReportedSessions();
    await _open(tester, reporter: reported);
    final phone =
        _app(tester).read(interruptedSessionsNotifierProvider.notifier)
            as _Phone;
    phone._refusing.add('yesterday');
    List<String> kept() => [
      for (final s in _app(tester).read(interruptedSessionsProvider))
        s.sessionId,
    ];
    await _discard(tester, '0:45');
    await _discard(tester, '3:12');

    await tester.tap(find.text('Desfazer'));
    await tester.pumpAndSettle();

    expect(find.text('Não deu para desfazer.'), findsOneWidget);
    expect(kept(), ['today']);
    expect(reported.ids, ['yesterday']);

    await tester.tap(find.text('Tentar de novo'));
    await tester.pumpAndSettle();

    expect(kept(), ['today', 'yesterday']);
    expect(reported.ids, ['yesterday']);
  });

  testWidgets('a «Desfazer» that throws after the recording is back says it '
      'is in «para salvar», with no «Tentar de novo»', (tester) async {
    final reported = ReportedSessions();
    await _open(tester, reporter: reported);
    (_app(tester).read(interruptedSessionsNotifierProvider.notifier) as _Phone)
            ._throwsOnceBack =
        true;
    await _discard(tester, '0:45');

    await tester.tap(find.text('Desfazer'));
    await tester.pumpAndSettle();

    expect(
      find.text('A gravação voltou. Está em «para salvar».'),
      findsOneWidget,
    );
    expect(find.text('0:45').hitTestable(), findsOneWidget);
    expect(find.text('Tentar de novo'), findsNothing);
    expect(reported.errors, [isA<FileSystemException>()]);
  });

  testWidgets('a «Descartar» after closing and reopening the sheet within 6 s '
      'joins the same notice', (tester) async {
    await _open(tester);

    await _discard(tester, '0:45');
    await tester.tap(find.bySemanticsLabel('Fechar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    await _discard(tester, '3:12');

    expect(find.text('2 gravações descartadas'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('a «Descartar» while the undone notice is still leaving counts '
      'only itself', (tester) async {
    await _open(tester);

    await _discard(tester, '0:45');
    await tester.tap(find.text('Desfazer'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(
      find.descendant(
        of: find.ancestor(
          of: find.text('3:12'),
          matching: find.byType(ParaSalvarRow),
        ),
        matching: find.text('Descartar'),
      ),
    );
    await tester.pump();

    expect(find.text('Gravação descartada'), findsOneWidget);
    expect(find.text('2 gravações descartadas'), findsNothing);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('after the notice leaves, the count starts again at one', (
    tester,
  ) async {
    await _open(tester);

    await _discard(tester, '0:45');
    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();
    await _discard(tester, '3:12');

    expect(find.text('Gravação descartada'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('a discarded row stops playing', (tester) async {
    final player = await _open(tester);
    await tester.tap(find.bySemanticsLabel('Reproduzir áudio').last);
    await tester.pump();
    expect(player.playerState.playing, isTrue);

    await _discard(tester, '0:45');

    expect(player.playerState.playing, isFalse);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('a recording discarded while «Salvar» works does not open the '
      'form', (tester) async {
    await _open(tester);

    await tester.tap(find.text('Salvar').last);
    await tester.pump();
    await _discard(tester, '0:45');
    _saving.complete();
    await tester.pumpAndSettle();

    expect(_app(tester).read(pendingRecoveryProvider), isNull);
    await tester.pump(const Duration(seconds: 10));
  });

  for (final (noSpace, notice) in [
    (true, 'Sem espaço no aparelho. Libere espaço e tente de novo.'),
    (false, 'Não deu para salvar. Tente de novo.'),
  ]) {
    testWidgets(
      'a «Salvar» that fails ${noSpace ? 'for lack of space' : 'for '
                'another reason'} says «$notice» and keeps the row',
      (tester) async {
        await _open(tester);
        (_app(tester).read(interruptedSessionsNotifierProvider.notifier)
                as _Phone)
            .failing = SaveFailed(
          noSpace: noSpace,
        );

        await tester.tap(find.text('Salvar').first);
        await tester.pumpAndSettle();

        expect(find.text(notice), findsOneWidget);
        expect(find.text('3:12'), findsOneWidget);
        expect(_app(tester).read(pendingRecoveryProvider), isNull);
        await tester.pump(const Duration(seconds: 10));
      },
    );
  }

  testWidgets('a «Salvar» that fails after the sheet was closed still says '
      'so', (tester) async {
    await _open(tester);
    final join = Completer<void>();
    (_app(tester).read(interruptedSessionsNotifierProvider.notifier) as _Phone)
      ..failing = const SaveFailed(noSpace: true)
      ..joining = join.future;

    await tester.tap(find.text('Salvar').first);
    await tester.pump();
    Navigator.of(tester.element(find.text('3:12'))).pop();
    await tester.pumpAndSettle();
    join.complete();
    await tester.pumpAndSettle();

    expect(
      find.text('Sem espaço no aparelho. Libere espaço e tente de novo.'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 10));
  });

  for (final (name, made, row) in [
    ('another project', 'a', 'hoje, 14:32 · a mais recente · Kwanga'),
    ('no project', '', 'hoje, 14:32 · a mais recente'),
    (
      'a project the person no longer has',
      'gone',
      'hoje, 14:32 · a mais recente',
    ),
    ('the active project', 'b', 'hoje, 14:32 · a mais recente'),
  ]) {
    testWidgets('a take made in $name reads «$row»', (tester) async {
      await _open(tester, madeIn: made);

      expect(find.text(row), findsOneWidget);
    });
  }

  testWidgets('«Descartar» never changes the project', (tester) async {
    await _open(tester, madeIn: 'a');

    await _discard(tester, '3:12');

    expect(_app(tester).read(activeProjectProvider)?.id, 'b');
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('at 320 dp and text scale 2.0 nothing overflows', (tester) async {
    await _open(tester, scale: 2);

    expectNoOverflow(tester);
    await tester.scrollUntilVisible(find.text('Descartar todas'), 100);
    expect(find.text('Descartar todas').hitTestable(), findsOneWidget);
  });

  testWidgets('«Continuar gravando» shows on the interrupted 3:12 and on the '
      'finished 0:45', (tester) async {
    await _open(tester);

    expect(find.text('Continuar gravando'), findsNWidgets(2));
  });

  testWidgets('on a 1180 px tablet «Continuar gravando» still shows on both', (
    tester,
  ) async {
    await _open(tester, screen: const Size(1180, 820));

    expect(find.text('Continuar gravando'), findsNWidgets(2));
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
    tester.view.padding = const FakeViewPadding(top: statusBar * 3);

    await _open(tester, screen: const Size(390, 360));

    expect(
      tester.getTopLeft(find.text('Para salvar')).dy,
      greaterThanOrEqualTo(statusBar),
    );
  });
}
