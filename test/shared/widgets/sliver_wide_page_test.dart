import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/shared/widgets/sliver_wide_page.dart';

const _padded = 40.0;

Future<void> _pump(WidgetTester tester, double width) async {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: CustomScrollView(
        slivers: [
          SliverWidePage(
            slivers: [
              SliverToBoxAdapter(
                child: Container(key: const Key('a'), height: 50),
              ),
              SliverToBoxAdapter(
                child: Container(key: const Key('b'), height: 3000),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

void main() {
  testWidgets('on a wide window the content stops at 1100 px, centred', (
    tester,
  ) async {
    await _pump(tester, 1920);

    final box = tester.getRect(find.byKey(const Key('a')));
    expect(box.width, 1100 + _padded);
    expect(box.left, 1920 - box.right);
  });

  testWidgets('the same frame holds every sliver it is given', (tester) async {
    await _pump(tester, 1920);

    expect(
      tester.getSize(find.byKey(const Key('b'))).width,
      tester.getSize(find.byKey(const Key('a'))).width,
    );
  });

  testWidgets(
    'at 1048 px, the page beside the menu at a 1280 px window, the content has the whole width',
    (tester) async {
      await _pump(tester, 1048);

      expect(tester.getSize(find.byKey(const Key('a'))).width, 1048);
    },
  );

  testWidgets('the wheel scrolls over the gutter', (tester) async {
    await _pump(tester, 1920);
    final before = tester.getTopLeft(find.byKey(const Key('b'))).dy;

    await tester.sendEventToBinding(
      const PointerScrollEvent(
        position: Offset(100, 400),
        scrollDelta: Offset(0, 200),
      ),
    );
    await tester.pump();

    expect(tester.getTopLeft(find.byKey(const Key('b'))).dy, before - 200);
  });
}
