import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/app_colors.dart';
import 'package:oral_collector/core/theme/app_motion.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/quick_notice.dart';

const _heldFor = Duration(milliseconds: 2900);

MaterialApp _app({required Widget home, Brightness? brightness, Key? key}) =>
    MaterialApp(
      navigatorKey: key as GlobalKey<NavigatorState>?,
      locale: const Locale('pt'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(brightness: brightness ?? Brightness.light),
      home: home,
    );

Widget _shell(Widget body) => Scaffold(
  extendBody: true,
  body: QuickNoticeFloor(child: body),
  bottomNavigationBar: const SizedBox(height: 88),
);

Widget _caller(String sentence) => SafeArea(
  child: Builder(
    builder: (context) => TextButton(
      onPressed: () => showQuickNotice(context, sentence),
      child: const Text('show'),
    ),
  ),
);

double _barBottom(WidgetTester tester, String sentence) => tester
    .getRect(
      find
          .ancestor(of: find.text(sentence), matching: find.byType(CustomPaint))
          .first,
    )
    .bottom;

void _phone(WidgetTester tester, {double inset = 0}) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  tester.view.padding = const FakeViewPadding(bottom: 34);
  tester.view.viewInsets = FakeViewPadding(bottom: inset);
  addTearDown(tester.view.reset);
}

Future<void> _pump(
  WidgetTester tester, {
  bool still = false,
  ValueChanged<int>? onUndo,
  String? word,
  QuickNoticeTone tone = QuickNoticeTone.calm,
  Brightness? brightness,
  ValueChanged<int>? onGone,
  double menu = 0,
}) async {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      FakeAccessibilityFeatures(disableAnimations: still);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  var count = 0;
  await tester.pumpWidget(
    _app(
      brightness: brightness,
      home: QuickNoticeFloor(
        menuWidth: menu,
        child: Builder(
          builder: (context) => TextButton(
            onPressed: () {
              final n = ++count;
              showQuickNotice(
                context,
                'Saved $n',
                tone: tone,
                onGone: onGone == null ? null : () => onGone(n),
                action: switch ((onUndo, word)) {
                  (null, _) => null,
                  (final f?, null) => QuickNoticeAction.undo(() => f(n)),
                  (final f?, final w?) => QuickNoticeAction(w, () => f(n)),
                },
              );
            },
            child: const Text('show'),
          ),
        ),
      ),
    ),
  );
}

Future<void> _show(WidgetTester tester) async {
  await tester.tap(find.text('show'));
  await tester.pump();
  while (tester.binding.hasScheduledFrame) {
    await tester.pump(const Duration(milliseconds: 10));
  }
}

void main() {
  for (final still in [false, true]) {
    testWidgets('a notice stays, then leaves by itself'
        '${still ? ' with reduced motion' : ''}', (tester) async {
      await _pump(tester, still: still);

      await _show(tester);
      for (var i = 0; i < 29; i++) {
        await tester.pump(_heldFor ~/ 29);
      }
      expect(find.text('Saved 1'), findsOneWidget);

      await tester.pump(MotionScale.noticeStay - _heldFor);
      await tester.pumpAndSettle();
      expect(find.text('Saved 1'), findsNothing);
    });
  }

  testWidgets('a new notice replaces the one on screen, even as it leaves', (
    tester,
  ) async {
    final live = <Object>{};
    void track(ObjectEvent e) =>
        e is ObjectCreated ? live.add(e.object) : live.remove(e.object);

    await _pump(tester);
    FlutterMemoryAllocations.instance.addListener(track);
    addTearDown(() => FlutterMemoryAllocations.instance.removeListener(track));
    await _show(tester);
    await _show(tester);
    expect(find.text('Saved 1'), findsNothing);
    expect(find.text('Saved 2'), findsOneWidget);

    await tester.pump(MotionScale.noticeStay);
    await tester.pump(MotionScale.fast - const Duration(milliseconds: 1));
    await tester.tap(find.text('show'));
    await tester.pump(const Duration(milliseconds: 2));
    expect(find.text('Saved 3'), findsOneWidget);

    await tester.pumpAndSettle();
    await tester.pump(MotionScale.noticeStay);
    await tester.pumpAndSettle();
    expect(live.whereType<OverlayEntry>(), isEmpty);
  });

  testWidgets(
    'a notice shown from a route that is gone still leaves by itself',
    (tester) async {
      final navigator = GlobalKey<NavigatorState>();
      await tester.pumpWidget(_app(key: navigator, home: const Text('home')));
      Route<void> page(String name) => MaterialPageRoute(
        builder: (context) => TextButton(
          onPressed: () => showQuickNotice(context, 'Saved'),
          child: Text(name),
        ),
      );

      unawaited(navigator.currentState!.push(page('first')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('first'));
      await tester.pumpAndSettle();

      navigator.currentState!.pop();
      await tester.pumpAndSettle();
      expect(find.text('Saved'), findsOneWidget);
      unawaited(navigator.currentState!.push(page('second')));
      await tester.pumpAndSettle();
      expect(find.text('Saved'), findsOneWidget);

      await tester.pump(MotionScale.noticeStay);
      await tester.pumpAndSettle();
      expect(find.text('Saved'), findsNothing);
    },
  );

  testWidgets('a tap on the action calls it once and the notice leaves', (
    tester,
  ) async {
    final undone = <int>[];
    await _pump(tester, onUndo: undone.add, word: 'Ver');
    await _show(tester);

    await tester.tap(find.text('Ver'));
    await tester.tap(find.text('Ver'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(undone, [1]);
    expect(find.text('Saved 1'), findsNothing);
  });

  testWidgets('a notice with undo stays 6 s and never calls undo by itself', (
    tester,
  ) async {
    final undone = <int>[];
    await _pump(tester, onUndo: undone.add);
    await _show(tester);

    for (var i = 0; i < 59; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Saved 1'), findsOneWidget);
    expect(find.text('Desfazer'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.text('Saved 1'), findsNothing);
    expect(undone, isEmpty);
  });

  testWidgets('onGone runs when a new notice replaces it, and when it '
      'leaves', (tester) async {
    final gone = <int>[];
    await _pump(tester, onGone: gone.add);
    await _show(tester);
    await _show(tester);
    expect(gone, [1]);

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('Saved 2'), findsNothing);
    expect(gone, [1, 2]);
  });

  group('a notice with an action is never cut short', () {
    Future<void> tapShow(WidgetTester tester) async {
      await tester.tap(find.text('show'));
      await tester.pump();
    }

    testWidgets('a plain notice asked meanwhile waits, and undo still works at '
        '5 s', (tester) async {
      final undone = <int>[];
      await _pump(tester, onUndo: undone.add);
      await _show(tester);
      showQuickNotice(tester.element(find.text('show')), 'Plain');
      await tester.pump(const Duration(seconds: 5));

      expect(find.text('Saved 1'), findsOneWidget);
      expect(find.text('Plain'), findsNothing);
      await tester.tap(find.text('Desfazer'));
      await tester.pumpAndSettle();
      expect(undone, [1]);
      expect(find.text('Plain'), findsOneWidget);
      await tester.pump(MotionScale.noticeStay);
      await tester.pumpAndSettle();
    });

    testWidgets('two with an action: the second shows when the first leaves, '
        'for its own 6 s; each leaves once', (tester) async {
      final gone = <int>[];
      await _pump(tester, onUndo: (_) {}, onGone: gone.add);
      await _show(tester);
      await tapShow(tester);
      expect(find.text('Saved 2'), findsNothing);

      await tester.pump(MotionScale.noticeStayAction);
      await tester.pumpAndSettle(const Duration(milliseconds: 10));
      expect(find.text('Saved 1'), findsNothing);
      expect(find.text('Saved 2'), findsOneWidget);
      expect(gone, [1]);

      await tester.pump(const Duration(seconds: 5));
      expect(find.text('Saved 2'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('Saved 2'), findsNothing);
      expect(gone, [1, 2]);
    });

    testWidgets('a tap on «Desfazer» sends the first away at once and the next '
        'shows', (tester) async {
      await _pump(tester, onUndo: (_) {});
      await _show(tester);
      await tapShow(tester);

      await tester.tap(find.text('Desfazer'));
      await tester.pumpAndSettle(const Duration(milliseconds: 10));

      expect(find.text('Saved 1'), findsNothing);
      expect(find.text('Saved 2'), findsOneWidget);
      await tester.pump(MotionScale.noticeStayAction);
      await tester.pumpAndSettle();
    });

    testWidgets('two plain asked behind one with an action: only the later '
        'shows after it', (tester) async {
      await _pump(tester, onUndo: (_) {});
      await _show(tester);
      final context = tester.element(find.text('show'));
      showQuickNotice(context, 'First plain');
      showQuickNotice(context, 'Second plain');

      await tester.pump(MotionScale.noticeStayAction);
      await tester.pumpAndSettle(const Duration(milliseconds: 10));

      expect(find.text('First plain'), findsNothing);
      expect(find.text('Second plain'), findsOneWidget);
      await tester.pump(MotionScale.noticeStay);
      await tester.pumpAndSettle();
      expect(find.text('Second plain'), findsNothing);
    });

    testWidgets('a plain one showing with an action waiting behind it is not '
        'cut short by a newer plain: the line holds', (tester) async {
      await _pump(tester, onUndo: (_) {});
      await _show(tester);
      final context = tester.element(find.text('show'));
      showQuickNotice(context, 'P1');
      showQuickNotice(context, 'B', action: QuickNoticeAction.undo(() {}));
      await tester.pump(MotionScale.noticeStayAction);
      await tester.pumpAndSettle(const Duration(milliseconds: 10));
      expect(find.text('P1'), findsOneWidget);

      showQuickNotice(context, 'P2');
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('P1'), findsOneWidget);
      expect(find.text('P2'), findsNothing);

      await tester.pump(MotionScale.noticeStay);
      await tester.pumpAndSettle(const Duration(milliseconds: 10));
      expect(find.text('B'), findsOneWidget);
      await tester.pump(MotionScale.noticeStayAction);
      await tester.pumpAndSettle(const Duration(milliseconds: 10));
      expect(find.text('P2'), findsOneWidget);
      await tester.pump(MotionScale.noticeStay);
      await tester.pumpAndSettle();
    });

    testWidgets('a notice with the same key replaces the showing one at once', (
      tester,
    ) async {
      await _pump(tester);
      await tester.pump();
      final context = tester.element(find.text('show'));
      final undo = QuickNoticeAction.undo(() {});
      showQuickNotice(context, 'Count 1', key: #count, action: undo);
      await tester.pumpAndSettle(const Duration(milliseconds: 10));
      showQuickNotice(context, 'Count 2', key: #count, action: undo);
      await tester.pump();

      expect(find.text('Count 1'), findsNothing);
      expect(find.text('Count 2'), findsOneWidget);
      await tester.pump(MotionScale.noticeStayAction);
      await tester.pumpAndSettle();
    });

    testWidgets('a dropped key takes down the notice on screen, and the next '
        'one shows', (tester) async {
      await _pump(tester);
      final context = tester.element(find.text('show'));
      var gone = 0;
      showQuickNotice(
        context,
        'Failed',
        key: #part,
        uncut: true,
        onGone: () => gone++,
      );
      showQuickNotice(context, 'Next', uncut: true);
      await tester.pumpAndSettle(const Duration(milliseconds: 10));

      quickNoticeOf(context).drop(#part);
      await tester.pumpAndSettle(const Duration(milliseconds: 10));

      expect(find.text('Failed'), findsNothing);
      expect(find.text('Next'), findsOneWidget);
      expect(gone, 1);
      await tester.pump(MotionScale.noticeStay);
      await tester.pumpAndSettle();
    });

    testWidgets('a notice with the key of a waiting one takes its place', (
      tester,
    ) async {
      await _pump(tester, onUndo: (_) {});
      await _show(tester);
      final context = tester.element(find.text('show'));
      final undo = QuickNoticeAction.undo(() {});
      showQuickNotice(context, 'Count 1', key: #count, action: undo);
      showQuickNotice(context, 'Count 2', key: #count, action: undo);

      await tester.pump(MotionScale.noticeStayAction);
      await tester.pumpAndSettle(const Duration(milliseconds: 10));
      expect(find.text('Count 1'), findsNothing);
      expect(find.text('Count 2'), findsOneWidget);

      await tester.pump(MotionScale.noticeStayAction);
      await tester.pumpAndSettle();
      expect(find.text('Count 2'), findsNothing);
    });
  });

  for (final (characters, action, ms) in [
    (60, false, 3000),
    (150, false, 7500),
    (400, false, 10000),
    (60, true, 6000),
    (150, true, 7500),
  ]) {
    testWidgets('a notice of $characters characters'
        '${action ? ' with an action' : ''} stays $ms ms', (tester) async {
      await _pump(tester);
      await tester.pump();
      final sentence = 'x' * characters;
      showQuickNotice(
        tester.element(find.text('show')),
        sentence,
        action: action ? QuickNoticeAction.undo(() {}) : null,
      );
      await tester.pumpAndSettle(const Duration(milliseconds: 10));

      await tester.pump(Duration(milliseconds: ms - 100));
      await tester.pumpAndSettle(const Duration(milliseconds: 10));
      expect(find.text(sentence), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle(const Duration(milliseconds: 10));
      expect(find.text(sentence), findsNothing);
    });
  }

  testWidgets('uncut notices show one after the other, each whole, and one '
      'with an action waits behind them', (tester) async {
    await _pump(tester);
    final context = tester.element(find.text('show'));
    showQuickNotice(context, 'One', uncut: true);
    showQuickNotice(context, 'Two', uncut: true);
    showQuickNotice(context, 'Three', uncut: true);
    showQuickNotice(context, 'Act', action: QuickNoticeAction.undo(() {}));

    for (final sentence in ['One', 'Two', 'Three']) {
      await tester.pumpAndSettle(const Duration(milliseconds: 10));
      expect(find.text(sentence), findsOneWidget);
      expect(find.text('Act'), findsNothing);
      await tester.pump(MotionScale.noticeStay - const Duration(seconds: 1));
      expect(find.text(sentence), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
    }
    await tester.pumpAndSettle(const Duration(milliseconds: 10));
    expect(find.text('Act'), findsOneWidget);
    await tester.pump(MotionScale.noticeStayAction);
    await tester.pumpAndSettle();
  });

  testWidgets('a handle taken before an await shows after its screen is gone', (
    tester,
  ) async {
    final navigator = GlobalKey<NavigatorState>();
    late QuickNotice handle;
    await tester.pumpWidget(_app(key: navigator, home: const Text('home')));
    unawaited(
      navigator.currentState!.push(
        MaterialPageRoute<void>(
          builder: (context) {
            handle = quickNoticeOf(context);
            return const Text('screen');
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    navigator.currentState!.pop();
    await tester.pumpAndSettle();
    expect(find.text('screen'), findsNothing);

    handle.show('Late', action: QuickNoticeAction.undo(() {}));
    await tester.pumpAndSettle(const Duration(milliseconds: 10));

    expect(find.text('Late'), findsOneWidget);
    expect(find.text('Desfazer'), findsOneWidget);
    await tester.pump(MotionScale.noticeStayAction);
    await tester.pumpAndSettle();
  });

  testWidgets('a notice shown inside a nested navigator outlives it', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        home: Navigator(
          onGenerateRoute: (_) =>
              MaterialPageRoute<void>(builder: (_) => _caller('Saved')),
        ),
      ),
    );
    await tester.tap(find.text('show'));
    await tester.pumpAndSettle(const Duration(milliseconds: 10));

    await tester.pumpWidget(_app(home: const SizedBox()));
    expect(find.text('Saved'), findsOneWidget);
    await tester.pump(MotionScale.noticeStay);
    await tester.pumpAndSettle();
  });

  testWidgets('a notice stands 10 above the bottom bar, whatever the caller', (
    tester,
  ) async {
    _phone(tester);
    await tester.pumpWidget(_app(home: _shell(_caller('Saved'))));
    await tester.tap(find.text('show'));
    await tester.pumpAndSettle(const Duration(milliseconds: 10));

    expect(_barBottom(tester, 'Saved'), 844 - 88 - 10);
    await tester.pump(MotionScale.noticeStay);
    await tester.pumpAndSettle();
  });

  testWidgets('a notice moves above the bar when its screen closes on a tab', (
    tester,
  ) async {
    _phone(tester);
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      _app(key: navigator, home: _shell(const Text('tab'))),
    );
    unawaited(
      navigator.currentState!.push(
        MaterialPageRoute<void>(builder: (_) => _caller('Saved')),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('show'));
    await tester.pumpAndSettle(const Duration(milliseconds: 10));
    expect(_barBottom(tester, 'Saved'), 844 - 34 - 10);

    navigator.currentState!.pop();
    await tester.pumpAndSettle(const Duration(milliseconds: 10));
    expect(_barBottom(tester, 'Saved'), 844 - 88 - 10);
    await tester.pump(MotionScale.noticeStay);
    await tester.pumpAndSettle();
  });

  testWidgets(
    'once the shell is gone, a notice stands 10 above the safe area',
    (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app(home: _shell(const Text('tab'))));
      await tester.pumpWidget(_app(home: _caller('Saved')));
      await tester.tap(find.text('show'));
      await tester.pumpAndSettle(const Duration(milliseconds: 10));

      expect(_barBottom(tester, 'Saved'), 844 - 34 - 10);
      await tester.pump(MotionScale.noticeStay);
      await tester.pumpAndSettle();
    },
  );

  group('on a wide window the notice is a card beside the menu', () {
    Rect cardOf(WidgetTester tester, String sentence) => tester.getRect(
      find
          .ancestor(of: find.text(sentence), matching: find.byType(CustomPaint))
          .first,
    );

    void window(WidgetTester tester, double width) {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    testWidgets('at 1280 it is at most 480 wide, centred past the menu', (
      tester,
    ) async {
      window(tester, 1280);
      await _pump(tester, word: 'Desfazer', onUndo: (_) {}, menu: 232);
      await _show(tester);

      final card = cardOf(tester, 'Saved 1');
      expect(card.width, lessThanOrEqualTo(480));
      expect(card.left, greaterThanOrEqualTo(232));
      expect(card.center.dx, (232 + 1280) / 2);
      await tester.pump(MotionScale.noticeStay);
      await tester.pumpAndSettle();
    });

    testWidgets('with no menu at 1280 it is centred in the whole window', (
      tester,
    ) async {
      window(tester, 1280);
      await _pump(tester);
      await _show(tester);

      expect(cardOf(tester, 'Saved 1').center.dx, 640);
      await tester.pump(MotionScale.noticeStay);
      await tester.pumpAndSettle();
    });

    testWidgets('crossing 1024 both ways keeps the floor and the menu', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(bottom: 34);
      addTearDown(tester.view.reset);
      Future<void> resize(double width) async {
        tester.view.physicalSize = Size(width, 800);
        await tester.pump();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
      }

      tester.view.physicalSize = const Size(1280, 800);
      await tester.pumpWidget(
        _app(
          home: Builder(
            builder: (context) {
              final button = TextButton(
                onPressed: () => showQuickNotice(context, 'Saved'),
                child: const Text('show'),
              );
              return MediaQuery.sizeOf(context).width >= 1024
                  ? Row(
                      children: [
                        const SizedBox(width: 232),
                        Expanded(
                          child: QuickNoticeFloor(
                            menuWidth: 232,
                            child: button,
                          ),
                        ),
                      ],
                    )
                  : QuickNoticeFloor(child: button);
            },
          ),
        ),
      );
      await _show(tester);
      expect(cardOf(tester, 'Saved').center.dx, (232 + 1280) / 2);

      await resize(800);
      expect(cardOf(tester, 'Saved').bottom, 800 - 34 - 10);
      expect(cardOf(tester, 'Saved').left, 16);

      await resize(1280);
      expect(cardOf(tester, 'Saved').center.dx, (232 + 1280) / 2);
      await tester.pump(MotionScale.noticeStay);
      await tester.pumpAndSettle();
    });

    testWidgets('a long sentence wraps inside the card, «Desfazer» whole', (
      tester,
    ) async {
      window(tester, 1280);
      final sentence = List.filled(30, 'word').join(' ');
      await tester.pumpWidget(
        _app(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showQuickNotice(
                context,
                sentence,
                action: QuickNoticeAction.undo(() {}),
              ),
              child: const Text('show'),
            ),
          ),
        ),
      );
      await _show(tester);

      final card = cardOf(tester, sentence);
      expect(card.width, lessThanOrEqualTo(480));
      expect(tester.getRect(find.text(sentence)).height, greaterThan(40));
      expect(
        card.contains(tester.getRect(find.text('Desfazer')).bottomRight),
        isTrue,
      );
      await tester.pump(MotionScale.noticeStay);
      await tester.pumpAndSettle();
    });

    testWidgets('below 1024 it spans the window with a 16 margin', (
      tester,
    ) async {
      window(tester, 1000);
      await _pump(tester);
      await _show(tester);

      final card = cardOf(tester, 'Saved 1');
      expect(card.left, 16);
      expect(card.right, 1000 - 16);
      await tester.pump(MotionScale.noticeStay);
      await tester.pumpAndSettle();
    });
  });

  testWidgets('a notice stands 10 above the keyboard', (tester) async {
    _phone(tester, inset: 300);
    await _pump(tester);
    await _show(tester);

    expect(_barBottom(tester, 'Saved 1'), 844 - 300 - 10);
    await tester.pump(MotionScale.noticeStay);
    await tester.pumpAndSettle();
  });

  for (final ms in [100, 1500]) {
    testWidgets('a downward swipe over $ms ms sends the notice away', (
      tester,
    ) async {
      await _pump(tester);
      await _show(tester);

      final swipe = Duration(milliseconds: ms);
      await tester.timedDrag(find.text('Saved 1'), const Offset(0, 70), swipe);
      await tester.pumpAndSettle(const Duration(milliseconds: 10));

      expect(find.text('Saved 1'), findsNothing);
    });
  }

  group('the action reads in the kit colours', () {
    final cases = {
      'calm in light': (
        Brightness.light,
        QuickNoticeTone.calm,
        AppColors.light.sand,
      ),
      'failed in light': (
        Brightness.light,
        QuickNoticeTone.failed,
        AppColors.background,
      ),
      'calm in dark': (
        Brightness.dark,
        QuickNoticeTone.calm,
        AppColors.darkPale,
      ),
      'failed in dark': (
        Brightness.dark,
        QuickNoticeTone.failed,
        AppColors.darkPale,
      ),
    };
    for (final MapEntry(key: name, value: (brightness, tone, color))
        in cases.entries) {
      testWidgets(
        '$name, 15 at weight 600, its own button 44 high in a bar 52 high',
        (tester) async {
          final semantics = tester.ensureSemantics();
          await _pump(
            tester,
            onUndo: (_) {},
            tone: tone,
            brightness: brightness,
          );
          await _show(tester);

          final style = tester.widget<Text>(find.text('Desfazer')).style!;
          expect(style.color, color);
          expect(style.fontSize, 15);
          expect(style.fontWeight, FontWeight.w600);
          final action = tester.getSemantics(find.text('Desfazer'));
          expect(action.flagsCollection.isButton, isTrue);
          expect(action.rect.height, 44);
          final bar = find.ancestor(
            of: find.text('Saved 1'),
            matching: find.byType(CustomPaint),
          );
          expect(tester.getSize(bar.first).height, 52);
          await tester.pump(MotionScale.noticeStayAction);
          await tester.pumpAndSettle();
          semantics.dispose();
        },
      );
    }
  });

  testWidgets('screen readers hear the sentence when the notice arrives', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester);
    await _show(tester);

    final node = tester.getSemantics(find.bySemanticsLabel('Saved 1'));
    expect(node.flagsCollection.isLiveRegion, isTrue);

    await tester.pump(MotionScale.noticeStay);
    await tester.pumpAndSettle();
    handle.dispose();
  });
}
