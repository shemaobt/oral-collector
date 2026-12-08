import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/app_colors.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/admin/data/providers.dart';
import 'package:oral_collector/features/admin/presentation/notifiers/admin_notifier.dart';
import 'package:oral_collector/features/admin/presentation/widgets/cleaning_section.dart';
import 'package:oral_collector/features/recording/domain/entities/recording.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/app_table.dart';

import '../../../../support/admin_data.dart';
import '../../../../support/router_app.dart';
import '../../../../support/text_scale.dart';

const _band = 'Abra no computador para limpar áudio. Aqui você vê a fila.';
const _none = 'Nenhuma gravação na fila de limpeza.';

class _Offline extends OnlineSync {
  @override
  SyncState build() => const SyncState(connectivityKnown: true);
}

Recording _recording(String id, {String? title}) => Recording(
  id: id,
  projectId: 'p1',
  genreId: 'g1',
  subcategoryId: 's1',
  userId: 'u1',
  title: title,
  durationSeconds: 192,
  fileSizeBytes: 4404019,
  format: 'm4a',
  uploadStatus: 'verified',
  cleaningStatus: 'needs_cleaning',
  recordedAt: DateTime(2026),
);

class _Server extends FakeAdminData {
  _Server(this.queue);

  final List<Recording> queue;
  final refused = <String>{};
  final held = <String, Completer<void>>{};

  @override
  Future<List<Recording>> fetchCleaningQueue() async => List.of(queue);

  @override
  Future<void> triggerClean(String recordingId) async {
    await held[recordingId]?.future;
    if (refused.contains(recordingId)) throw Exception('refused');
    queue.removeWhere((r) => r.id == recordingId);
  }
}

Future<_Server> _serve(WidgetTester tester, List<Recording> queue) async {
  final server = _Server(queue);
  tester.view.physicalSize = const Size(1280, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final app = ProviderContainer(
    overrides: [
      syncNotifierProvider.overrideWith(OnlineSync.new),
      isWebPlatformProvider.overrideWithValue(true),
      adminRepositoryProvider.overrideWithValue(server),
    ],
  );
  addTearDown(app.dispose);
  await app.read(adminNotifierProvider.notifier).refreshCleaningQueue();
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: app,
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        locale: const Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: Consumer(
              builder: (context, ref, _) => CleaningSection(
                recordings: ref.watch(adminNotifierProvider).cleaningQueue,
              ),
            ),
          ),
        ),
      ),
    ),
  );
  return server;
}

Future<void> _tap(WidgetTester tester, String words) async {
  await tester.tap(find.bySemanticsLabel(words).last);
  await tester.pumpAndSettle();
}

Future<void> _letNoticesGo(WidgetTester tester) async {
  await tester.pump(const Duration(minutes: 1));
  await tester.pumpAndSettle();
}

Future<void> _show(
  WidgetTester tester,
  List<Recording> recordings, {
  SyncNotifier Function() sync = OnlineSync.new,
  bool web = false,
  Size size = kPhoneSize,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        syncNotifierProvider.overrideWith(sync),
        isWebPlatformProvider.overrideWithValue(web),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        locale: const Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: CleaningSection(recordings: recordings),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('the phone only reads the queue: where to clean, how many, and '
      'each title, length, size and format', (tester) async {
    await _show(tester, [
      _recording('a', title: 'A criação'),
      _recording('b', title: '  '),
    ]);

    expect(find.text(_band), findsOneWidget);
    expect(find.text('Na fila'), findsOneWidget);
    expect(find.text('2 gravações'), findsOneWidget);
    expect(find.text('A criação'), findsOneWidget);
    expect(find.text('3:12 · 4,2 MB · M4A'), findsNWidgets(2));
    final untitled = tester.widget<Text>(find.text('Sem título'));
    final context = tester.element(find.byType(CleaningSection));
    expect(untitled.style?.color, AppColors.of(context).secondary);
    expect(find.byType(Checkbox), findsNothing);
    expect(find.text('Limpar'), findsNothing);
    expect(find.text('Selecionar Todos'), findsNothing);
  });

  testWidgets('an empty queue says there is nothing in it', (tester) async {
    await _show(tester, const []);

    expect(find.text(_band), findsOneWidget);
    expect(find.text(_none), findsOneWidget);
    expect(find.text('Na fila'), findsNothing);
  });

  testWidgets('with no internet a band says so', (tester) async {
    await _show(tester, const [], sync: _Offline.new);

    expect(
      find.text('Sem internet. Os números voltam quando a internet voltar.'),
      findsOneWidget,
    );
  });

  testWidgets('on the web a narrow window shows the table at its width, '
      'scrolling sideways, with no band about the web', (tester) async {
    await _show(
      tester,
      [_recording('a', title: 'A criação')],
      web: true,
      size: const Size(600, 800),
    );

    expect(find.text('Duração'), findsOneWidget);
    expect(find.text('A criação'), findsOneWidget);
    expect(find.textContaining('exclusivo para web'), findsNothing);
    expect(tester.getSize(find.byType(AppTable)).width, greaterThan(600));
  });

  testWidgets('on the web an empty queue says so, and with no internet a band '
      'says so', (tester) async {
    await _show(
      tester,
      const [],
      web: true,
      sync: _Offline.new,
      size: const Size(1280, 800),
    );

    expect(find.text(_none), findsOneWidget);
    expect(
      find.text('Sem internet. Os números voltam quando a internet voltar.'),
      findsOneWidget,
    );
  });

  testWidgets('on the web each row shows its length, size, format and day, and '
      'names its tick and its «Limpar» by the title', (tester) async {
    await _show(
      tester,
      [_recording('a', title: 'A criação'), _recording('b')],
      web: true,
      size: const Size(1280, 800),
    );

    expect(find.text('3:12'), findsNWidgets(2));
    expect(find.text('4,2 MB'), findsNWidgets(2));
    expect(find.text('M4A'), findsNWidgets(2));
    expect(find.text('1 jan 2026'), findsNWidgets(2));
    expect(find.bySemanticsLabel('Marcar A criação'), findsOneWidget);
    expect(find.bySemanticsLabel('Limpar A criação'), findsOneWidget);
    expect(find.bySemanticsLabel('Marcar Sem título'), findsOneWidget);
    final untitled = tester.widget<Text>(find.text('Sem título'));
    final context = tester.element(find.byType(CleaningSection));
    expect(untitled.style?.color, AppColors.of(context).secondary);
  });

  testWidgets('«Marcar todas» marks every row, and again unmarks every row', (
    tester,
  ) async {
    await _show(
      tester,
      [
        _recording('a', title: 'A criação'),
        _recording('b', title: 'O dilúvio'),
      ],
      web: true,
      size: const Size(1280, 800),
    );
    Matcher marked(bool on) => isSemantics(isChecked: on);
    SemanticsNode tick(String title) =>
        tester.getSemantics(find.bySemanticsLabel('Marcar $title'));

    await tester.tap(find.bySemanticsLabel('Marcar todas'));
    await tester.pump();

    expect(tick('A criação'), marked(true));
    expect(tick('O dilúvio'), marked(true));

    await tester.tap(find.bySemanticsLabel('Marcar todas'));
    await tester.pump();

    expect(tick('A criação'), marked(false));
    expect(tick('O dilúvio'), marked(false));
  });

  testWidgets('the line says how many wait and how many are marked, and offers '
      '«Limpar» only once one is marked', (tester) async {
    final queue = [
      _recording('a', title: 'A criação'),
      _recording('b', title: 'O dilúvio'),
    ];
    await _show(tester, queue, web: true, size: const Size(1280, 800));

    expect(find.text('2 na fila'), findsOneWidget);
    expect(find.text('Atualizar'), findsOneWidget);
    expect(find.textContaining('marcada'), findsNothing);

    await tester.tap(find.bySemanticsLabel('Marcar A criação'));
    await tester.pump();

    expect(find.text('2 na fila · 1 marcada'), findsOneWidget);
    expect(find.text('Limpar 1 marcada'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('a marked recording that left the queue is no longer counted', (
    tester,
  ) async {
    final queue = [
      _recording('a', title: 'A criação'),
      _recording('b', title: 'O dilúvio'),
    ];
    await _show(tester, queue, web: true, size: const Size(1280, 800));
    await tester.tap(find.bySemanticsLabel('Marcar todas'));
    await tester.pump();

    await _show(tester, [queue.last], web: true, size: const Size(1280, 800));

    expect(find.text('1 na fila · 1 marcada'), findsOneWidget);
    expect(find.text('Limpar 1 marcada'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Marcar todas'));
    await tester.pump();

    expect(find.text('1 na fila'), findsOneWidget);
  });

  testWidgets('when the server refuses both marked, «Tentar de novo» starts '
      'the same two once it accepts', (tester) async {
    final server = await _serve(tester, [
      _recording('a', title: 'A criação'),
      _recording('b', title: 'O dilúvio'),
    ]);
    server.refused.addAll({'a', 'b'});
    await _tap(tester, 'Marcar todas');

    await _tap(tester, 'Limpar 2 marcadas');

    expect(find.text('A limpeza não começou.'), findsOneWidget);
    expect(find.text('2 na fila'), findsOneWidget);

    server.refused.clear();
    await tester.tap(find.text('Tentar de novo'));
    await tester.pumpAndSettle();

    expect(find.text('A criação'), findsNothing);
    expect(find.text('O dilúvio'), findsNothing);
    expect(find.text(_none), findsOneWidget);
    await _letNoticesGo(tester);
  });

  testWidgets('the notice counts what started', (tester) async {
    final server = await _serve(tester, [
      _recording('a', title: 'A criação'),
      _recording('b', title: 'O dilúvio'),
      _recording('c', title: 'A torre'),
      _recording('d', title: 'O êxodo'),
      _recording('e', title: 'A arca'),
      _recording('f', title: 'O jardim'),
    ]);
    server.refused.addAll({'b', 'f'});

    await _tap(tester, 'Marcar A criação');
    await _tap(tester, 'Marcar O dilúvio');
    await _tap(tester, 'Marcar O jardim');
    await _tap(tester, 'Limpar 3 marcadas');

    expect(
      find.text('Limpeza começou em 1 de 3 gravações. As outras não.'),
      findsOneWidget,
    );
    expect(find.text('Tentar de novo'), findsNothing);
    await _letNoticesGo(tester);

    await _tap(tester, 'Marcar A torre');
    await _tap(tester, 'Marcar O êxodo');
    await _tap(tester, 'Limpar 2 marcadas');

    expect(find.text('Limpeza começou em 2 de 2 gravações'), findsOneWidget);
    await _letNoticesGo(tester);

    await _tap(tester, 'Limpar A arca');

    expect(find.text('Limpeza começou'), findsOneWidget);
    expect(find.text('O dilúvio'), findsOneWidget);
    expect(find.text('A arca'), findsNothing);
    await _letNoticesGo(tester);
  });

  testWidgets('a row\'s «Limpar» refused offers «Tentar de novo», which starts '
      'that one recording', (tester) async {
    final server = await _serve(tester, [
      _recording('a', title: 'A criação'),
      _recording('b', title: 'O dilúvio'),
    ]);
    server.refused.add('a');

    await _tap(tester, 'Limpar A criação');

    expect(find.text('A limpeza não começou.'), findsOneWidget);

    server.refused.clear();
    await tester.tap(find.text('Tentar de novo'));
    await tester.pumpAndSettle();

    expect(find.text('A criação'), findsNothing);
    expect(find.text('O dilúvio'), findsOneWidget);
    await _letNoticesGo(tester);
  });

  testWidgets('a new start takes down an earlier «Tentar de novo», and a '
      'retry never sends again what has since started', (tester) async {
    final server = await _serve(tester, [
      _recording('a', title: 'A criação'),
      _recording('b', title: 'O dilúvio'),
    ]);
    server.refused.addAll({'a', 'b'});
    await _tap(tester, 'Limpar A criação');
    server.refused.remove('a');

    await _tap(tester, 'Limpar A criação');

    expect(find.text('Limpeza começou'), findsOneWidget);
    expect(find.text('Tentar de novo'), findsNothing);
    await _letNoticesGo(tester);

    await _tap(tester, 'Limpar O dilúvio');
    server.queue.removeWhere((r) => r.id == 'b');
    await _tap(tester, 'Atualizar');
    await tester.tap(find.text('Tentar de novo'));
    await tester.pumpAndSettle();

    expect(find.text('A limpeza não começou.'), findsNothing);
    await _letNoticesGo(tester);
  });

  testWidgets('while a cleaning starts, a retry\'s too, every «Limpar» is off, '
      'with no turning circle', (tester) async {
    final server = await _serve(tester, [
      _recording('a', title: 'A criação'),
      _recording('b', title: 'O dilúvio'),
    ]);
    server.refused.add('a');
    await _tap(tester, 'Limpar A criação');
    server.refused.clear();
    server.held['a'] = Completer<void>();
    await tester.tap(find.text('Tentar de novo'));
    await tester.pump();

    await _tap(tester, 'Marcar O dilúvio');

    expect(
      tester.getSemantics(find.bySemanticsLabel('Limpar 1 marcada').last),
      isSemantics(isEnabled: false),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Limpar O dilúvio').last),
      isSemantics(isEnabled: false),
    );
    expect(find.byType(CircularProgressIndicator), findsNothing);

    server.held['a']!.complete();
    await tester.pumpAndSettle();
    await _letNoticesGo(tester);
  });

  testWidgets('«Atualizar» asks the queue again', (tester) async {
    final server = await _serve(tester, [_recording('a', title: 'A criação')]);
    server.queue.add(_recording('b', title: 'O dilúvio'));

    await _tap(tester, 'Atualizar');

    expect(find.text('O dilúvio'), findsOneWidget);
    expect(find.text('2 na fila'), findsOneWidget);
  });
}
