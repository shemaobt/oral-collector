import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:oral_collector/shared/widgets/app_disc.dart';
import 'package:oral_collector/shared/widgets/app_question.dart';

void main() {
  String? answer;

  Future<void> open(
    WidgetTester t, {
    bool isDismissible = true,
    bool still = false,
    bool settle = true,
    String title = 'Sair?',
    String message = 'Linha.',
    List<String> buttons = const ['Sim'],
  }) async {
    answer = null;
    await t.pumpWidget(
      MaterialApp(
        builder: (c, child) => MediaQuery(
          data: MediaQuery.of(c).copyWith(disableAnimations: still),
          child: child!,
        ),
        home: Builder(
          builder: (c) => TextButton(
            onPressed: () async {
              answer = await showAppQuestion<String>(
                context: c,
                title: title,
                message: message,
                isDismissible: isDismissible,
                actionsBuilder: (ctx) => [
                  for (final b in buttons)
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, b),
                      child: Text(b),
                    ),
                ],
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    );
    await t.tap(find.text('open'));
    await t.pump();
    if (!still && settle) await t.pumpAndSettle();
  }

  testWidgets('gives the caller the answer that was tapped', (t) async {
    await open(t);
    expect(find.text('Linha.'), findsOneWidget);
    await t.tap(find.text('Sim'));
    await t.pumpAndSettle();
    expect(find.text('Sair?'), findsNothing);
    expect(answer, 'Sim');
  });

  for (final dismissible in [true, false]) {
    testWidgets('ground tap, dismissible $dismissible', (t) async {
      await open(t, isDismissible: dismissible);
      await t.tapAt(const Offset(10, 10));
      await t.pumpAndSettle();
      expect(find.text('Sair?'), dismissible ? findsNothing : findsOneWidget);
      expect(answer, isNull);
    });
  }

  testWidgets('less motion: whole at the first frame, gone at once', (t) async {
    await open(t, still: true);
    expect(t.widget<Opacity>(find.byType(Opacity).last).opacity, 1);
    await t.tap(find.text('Sim'));
    await t.pump();
    expect(find.text('Sair?'), findsNothing);
  });

  testWidgets('a pop mid-entrance reverses without a jump', (t) async {
    await open(t, settle: false);
    await t.pump(const Duration(milliseconds: 100));
    final double top = t.getTopLeft(find.text('Sair?')).dy;
    await t.tap(find.text('Sim'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 1));
    expect(t.getTopLeft(find.text('Sair?')).dy, closeTo(top, 0.5));
  });

  testWidgets('scrolls at 2.0x on 320x640', (t) async {
    t.view.physicalSize = const Size(960, 1920);
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await open(
      t,
      title: 'Leave without saving?',
      buttons: ['Cancel', 'Keep', 'Discard'],
    );
    await t.ensureVisible(find.text('Discard'));
    expect(t.getRect(find.text('Discard')).bottom, lessThan(640));
  });

  testWidgets('the caller builder runs once per open', (t) async {
    var builds = 0;
    await t.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (c) => TextButton(
            onPressed: () => showAppDialog<void>(
              context: c,
              builder: (ctx) {
                builds++;
                return TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('fechar'),
                );
              },
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    await t.tap(find.text('fechar'));
    await t.pumpAndSettle();
    expect(builds, 1);
  });

  testWidgets('the builder runs under the theme captured at the caller', (
    t,
  ) async {
    Color? seen;
    await t.pumpWidget(
      MaterialApp(
        home: Theme(
          data: ThemeData(primaryColor: const Color(0xFF123456)),
          child: Builder(
            builder: (c) => TextButton(
              onPressed: () => showAppDialog<void>(
                context: c,
                builder: (ctx) {
                  seen = Theme.of(ctx).primaryColor;
                  return const SizedBox();
                },
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    expect(seen, const Color(0xFF123456));
  });

  testWidgets('leaves with the page it was opened over, and only then', (
    t,
  ) async {
    final router = GoRouter(
      routes: [
        ShellRoute(
          builder: (_, _, child) => child,
          routes: [
            for (final page in ['/a', '/b'])
              GoRoute(path: page, builder: (_, _) => Text('page $page')),
          ],
        ),
      ],
      initialLocation: '/a?tab=1',
    );
    addTearDown(router.dispose);
    await t.pumpWidget(MaterialApp.router(routerConfig: router));
    unawaited(
      showAppQuestion<void>(
        context: t.element(find.text('page /a')),
        title: 'Sair?',
        message: 'Linha.',
        actionsBuilder: (_) => [],
      ),
    );
    await t.pumpAndSettle();

    router.go('/a?tab=2');
    await t.pumpAndSettle();
    expect(find.text('Sair?'), findsOneWidget);

    router.go('/b');
    await t.pumpAndSettle();
    expect(find.text('page /b'), findsOneWidget);
    expect(find.text('Sair?'), findsNothing);
  });

  group('with the keyboard up on 360x640', () {
    Future<void> ask(
      WidgetTester t, {
      required double keyboard,
      Widget? body,
    }) async {
      t.view.physicalSize = const Size(360, 640);
      t.view.devicePixelRatio = 1;
      t.view.viewInsets = FakeViewPadding(bottom: keyboard);
      addTearDown(t.view.reset);
      await t.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (c) => TextButton(
              onPressed: () => showAppQuestion<void>(
                context: c,
                title: 'Seu nome',
                body: body ?? const TextField(),
                actionsBuilder: (ctx) => [
                  TextButton(onPressed: () {}, child: const Text('Cancelar')),
                  TextButton(onPressed: () {}, child: const Text('Salvar')),
                ],
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await t.tap(find.text('open'));
      await t.pumpAndSettle();
    }

    testWidgets('title, field and both buttons stay above it', (t) async {
      await ask(t, keyboard: 300);
      for (final f in [
        find.text('Seu nome'),
        find.byType(TextField),
        find.text('Cancelar'),
        find.text('Salvar'),
      ]) {
        expect(t.getRect(f).top, greaterThanOrEqualTo(0));
        expect(t.getRect(f).bottom, lessThanOrEqualTo(340));
      }
    });

    testWidgets('a taller question scrolls and keeps the buttons reachable', (
      t,
    ) async {
      await ask(t, keyboard: 300, body: const SizedBox(height: 400));
      await t.ensureVisible(find.text('Salvar'));
      expect(t.getRect(find.text('Salvar')).bottom, lessThanOrEqualTo(340));
    });

    testWidgets('with the keyboard down it stays centred', (t) async {
      await ask(t, keyboard: 0);
      expect(t.getCenter(find.byType(TextField)).dy, closeTo(320, 80));
    });
  });

  group('with a crest', () {
    Future<void> openCrested(WidgetTester t) async {
      answer = null;
      await t.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (c) => TextButton(
              onPressed: () async {
                answer = await showAppCrestedQuestion<String>(
                  context: c,
                  crest: const AppDisc(size: DiscSize.huge, child: SizedBox()),
                  title: 'Há uma versão nova',
                  message:
                      'Ela já está na loja. Suas gravações continuam aqui.',
                  actionsBuilder: (ctx) => [
                    for (final b in ['Atualizar', 'Agora não'])
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, b),
                        child: Text(b),
                      ),
                  ],
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      );
      await t.tap(find.text('open'));
      await t.pumpAndSettle();
    }

    testWidgets('the crest sits on the card top edge, half over it', (t) async {
      await openCrested(t);
      final crest = t.getRect(find.byType(AppDisc));
      final card = t.getRect(
        find
            .ancestor(of: find.byType(AppDisc), matching: find.byType(Material))
            .first,
      );
      expect(crest.center.dy, closeTo(card.top, 0.5));
    });

    for (final (screen, scale) in [
      (const Size(375, 667), 2.0),
      (const Size(667, 375), 1.0),
    ]) {
      testWidgets('both answers stay reachable on $screen at ${scale}x', (
        t,
      ) async {
        t.view.physicalSize = screen;
        t.view.devicePixelRatio = 1;
        t.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(t.view.reset);
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        await openCrested(t);

        await t.ensureVisible(find.text('Agora não'));
        await t.pumpAndSettle();
        expect(
          t.getRect(find.text('Agora não')).bottom,
          lessThanOrEqualTo(screen.height),
        );
        await t.tap(find.text('Agora não'));
        await t.pumpAndSettle();
        expect(answer, 'Agora não');
      });
    }
  });
}
