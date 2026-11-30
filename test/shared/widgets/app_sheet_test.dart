import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/app_colors.dart';
import 'package:oral_collector/shared/widgets/app_button.dart';
import 'package:oral_collector/shared/widgets/app_disc.dart';
import 'package:oral_collector/shared/widgets/app_sheet.dart';
import 'package:oral_collector/shared/widgets/app_window.dart';
import 'package:oral_collector/shared/widgets/hand_cut_disc.dart';
import 'package:oral_collector/shared/widgets/hand_cut_rect.dart';

void main() {
  final nested = GlobalKey<NavigatorState>();

  Future<void> open(
    WidgetTester t, {
    bool isDismissible = true,
    bool still = false,
    bool root = false,
    BoxConstraints? constraints,
    bool settle = true,
    bool scrollable = true,
    WidgetBuilder? builder,
  }) async {
    t.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(disableAnimations: still);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await t.pumpWidget(
      MaterialApp(
        home: Navigator(
          key: nested,
          onGenerateRoute: (_) => MaterialPageRoute<void>(
            builder: (c) => TextButton(
              onPressed: () => showAppSheet<void>(
                context: c,
                isDismissible: isDismissible,
                useRootNavigator: root,
                constraints: constraints,
                scrollable: scrollable,
                builder:
                    builder ??
                    (_) => const SizedBox(
                      width: double.infinity,
                      height: 300,
                      child: Text('body'),
                    ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('open'));
    await t.pump();
    if (!still && settle) await t.pumpAndSettle();
  }

  for (final bool dismissible in [true, false]) {
    final gestures = <String, Future<void> Function(WidgetTester)>{
      'drag': (t) => t.fling(find.text('body'), const Offset(0, 400), 2000),
      'ground tap': (t) => t.tapAt(const Offset(10, 10)),
    };
    for (final g in gestures.entries) {
      testWidgets('${g.key}, dismissible $dismissible', (t) async {
        await open(t, isDismissible: dismissible);
        await g.value(t);
        await t.pumpAndSettle();
        expect(find.text('body'), dismissible ? findsNothing : findsOneWidget);
      });
    }
  }
  for (final int grabAtMs in [0, 100]) {
    testWidgets('slow drag at ${grabAtMs}ms follows the finger', (t) async {
      await open(t, settle: grabAtMs == 0);
      await t.pump(Duration(milliseconds: grabAtMs));
      double top() => t.getTopLeft(find.text('body')).dy;
      final double start = top();
      final finger = await t.startGesture(t.getCenter(find.text('body')));
      await finger.moveBy(const Offset(0, 21));
      double moved = 0;
      for (final double step in [0, 60, 89]) {
        await t.pump(const Duration(milliseconds: 16));
        await finger.moveBy(Offset(0, step));
        await t.pump(const Duration(milliseconds: 16));
        expect(top() - start, closeTo(moved += step, 1));
      }
    });
  }
  testWidgets('less motion: whole at once, gone at once', (t) async {
    await open(t, still: true);
    expect(t.getTopLeft(find.text('body')).dy, 300);
    await t.tapAt(const Offset(10, 10));
    await t.pump();
    expect(find.text('body'), findsNothing);
  });

  testWidgets('constraints cap the sheet width', (t) async {
    await open(t, constraints: const BoxConstraints(maxWidth: 600));
    final sheet = find.ancestor(
      of: find.text('body'),
      matching: find.byType(Material),
    );
    expect(t.getSize(sheet.first).width, 600);
  });

  testWidgets('useRootNavigator pushes above the nested navigator', (t) async {
    await open(t, root: true);
    expect(find.text('body'), findsOneWidget);
    expect(
      find.descendant(of: find.byKey(nested), matching: find.text('body')),
      findsNothing,
    );
  });

  testWidgets('the route is named for assistive tech', (t) async {
    final handle = t.ensureSemantics();
    await open(t);
    expect(find.bySemanticsLabel('Dialog'), findsOneWidget);
    handle.dispose();
  });

  group('from the wide breakpoint', () {
    void wide(WidgetTester t, Size size, {double keyboard = 0}) {
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      t.view.viewInsets = FakeViewPadding(bottom: keyboard);
      addTearDown(t.view.reset);
    }

    Widget form(BuildContext c) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(c).bottom),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [SizedBox(height: 360), Text('last')],
      ),
    );

    for (final (Size size, double keyboard) in [
      (const Size(1280, 420), 0.0),
      (const Size(1194, 834), 400.0),
    ]) {
      testWidgets('a tall form at $size, keyboard $keyboard, scrolls', (
        t,
      ) async {
        wide(t, size, keyboard: keyboard);
        await open(t, builder: form);
        expect(t.takeException(), isNull);
        final window = find.descendant(
          of: find.byType(AppWindow),
          matching: find.byType(SingleChildScrollView),
        );
        expect(t.getBottomLeft(window).dy, lessThan(size.height - keyboard));
        await t.dragUntilVisible(
          find.text('last'),
          window,
          const Offset(0, -50),
        );
        expect(
          t.getBottomLeft(find.text('last')).dy,
          lessThanOrEqualTo(t.getBottomLeft(window).dy),
        );
      });
    }

    testWidgets('content that scrolls by itself lays out unscrolled', (
      t,
    ) async {
      wide(t, const Size(1280, 810));
      await open(
        t,
        scrollable: false,
        builder: (_) => DraggableScrollableSheet(
          expand: false,
          builder: (_, controller) =>
              ListView(controller: controller, children: const [Text('body')]),
        ),
      );
      expect(t.takeException(), isNull);
      expect(find.text('body'), findsOneWidget);
    });

    for (final (double width, bool inWindow) in [
      (1023.0, false),
      (1024.0, true),
    ]) {
      testWidgets(
        'at $width quiet pieces fill with ${inWindow ? 'card' : 'pale'}',
        (t) async {
          wide(t, Size(width, 810));
          await open(
            t,
            builder: (_) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppButton(
                  label: 'quiet',
                  tone: HandCutButtonTone.quietOnCard,
                  onPressed: () {},
                ),
                const AppDisc(
                  tone: DiscTone.onCard,
                  pressable: true,
                  child: SizedBox(),
                ),
              ],
            ),
          );
          final colors = AppColors.of(t.element(find.text('quiet')));
          Iterable<Color> fills<P>(Color Function(P) fill) => t
              .widgetList<CustomPaint>(find.byType(CustomPaint))
              .map((p) => p.painter)
              .whereType<P>()
              .map(fill);
          final expected = inWindow ? colors.card : colors.pale;
          expect(
            [
              ...fills<HandCutRectPainter>((p) => p.fill),
              ...fills<HandCutDiscPainter>((p) => p.fill),
            ],
            [expected, expected],
          );
        },
      );
    }
  });
}
