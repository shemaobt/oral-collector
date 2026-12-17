import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:oral_collector/shared/widgets/app_shell/tab_fade.dart';
import 'package:oral_collector/shared/widgets/brush_sign.dart';
import 'package:oral_collector/shared/widgets/screen_tip.dart';

import '../../support/system_back.dart';

const _title = 'Record here';
const _message = 'Tap the microphone. Recording starts after 3, 2, 1.';
const _phone = Size(360, 740);

void main() {
  var closed = 0;

  Widget tipped({bool due = true}) => ScreenTip(
    due: due,
    sign: Sign.mic,
    title: _title,
    message: _message,
    button: 'Got it',
    onClosed: () => closed++,
    child: const SizedBox(key: Key('target'), width: 80, height: 80),
  );

  Future<void> pump(
    WidgetTester tester, {
    bool due = true,
    double childTop = 0,
    int wait = 600,
  }) async {
    tester.view.physicalSize = _phone;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: Transform.translate(
              offset: Offset(0, childTop),
              child: tipped(due: due),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(Duration(milliseconds: wait));
  }

  Future<void> leave(WidgetTester tester) async {
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
  }

  setUp(() => closed = 0);

  final closings = <String, Future<void> Function(WidgetTester)>{
    'the button': (t) => t.tap(find.text('Got it')),
    'a tap outside the balloon': (t) => t.tapAt(const Offset(8, 8)),
    'a tap on the control pointed at': (t) =>
        t.tapAt(t.getCenter(find.byKey(const Key('target')))),
    'the system back': (t) => simulateSystemBack(),
  };

  for (final MapEntry(key: how, value: close) in closings.entries) {
    testWidgets('$how closes it, once', (tester) async {
      await pump(tester);
      await close(tester);
      await leave(tester);

      expect(find.text(_title), findsNothing);
      expect(closed, 1);
    });
  }

  testWidgets('a control off the screen waits', (tester) async {
    await pump(tester, childTop: 60);
    expect(find.text(_title), findsNothing);

    await pump(tester);
    await leave(tester);
    expect(find.text(_title), findsOneWidget);
  });

  testWidgets('it waits until whatever is on top closes', (tester) async {
    await pump(tester, due: false);
    final context = tester.element(find.byKey(const Key('target')));
    unawaited(
      showDialog<void>(context: context, builder: (_) => const Text('notice')),
    );
    await tester.pumpAndSettle();

    await pump(tester);
    expect(find.text(_title), findsNothing);

    Navigator.of(context).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(find.text(_title), findsNothing);

    await leave(tester);
    expect(find.text(_title), findsOneWidget);
  });

  testWidgets('it waits for a page that is still leaving', (tester) async {
    await pump(tester, due: false);
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    unawaited(
      navigator.push(MaterialPageRoute(builder: (_) => const SizedBox())),
    );
    await tester.pumpAndSettle();
    navigator.pop();
    await pump(tester, wait: 16);
    expect(find.text(_title), findsNothing);

    await leave(tester);
    expect(find.text(_title), findsOneWidget);
  });

  testWidgets('taken down with its page, it is not read', (tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Center(child: tipped()),
        ),
        GoRoute(path: '/login', builder: (_, _) => const SizedBox()),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await leave(tester);
    expect(find.text(_title), findsOneWidget);

    router.go('/login');
    await leave(tester);

    expect(find.text(_title), findsNothing);
    expect(closed, 0);
  });

  testWidgets('it waits for the tab it is on to fade in', (tester) async {
    Widget tabs(int index) => MaterialApp(
      home: TabFade(
        currentIndex: index,
        children: [
          const SizedBox(),
          Center(child: tipped()),
        ],
      ),
    );
    await tester.pumpWidget(tabs(0));
    await tester.pumpWidget(tabs(1));
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 16));
    expect(find.text(_title), findsNothing);

    await leave(tester);
    expect(find.text(_title), findsOneWidget);
  });

  testWidgets('it leaves unread when it stops being due', (tester) async {
    await pump(tester);
    await pump(tester, due: false);
    await leave(tester);

    expect(find.text(_title), findsNothing);
    expect(closed, 0);
  });
}
