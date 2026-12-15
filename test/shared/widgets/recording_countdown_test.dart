import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/shared/widgets/brush_number.dart';
import 'package:oral_collector/shared/widgets/recording_countdown.dart';

class _Log {
  int started = 0;
  int gone = 0;
  Future<bool> start = Future.value(true);
}

Future<_Log> _pump(WidgetTester tester, {bool still = false}) async {
  final log = _Log();
  await tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: still),
        child: RecordingCountdown(
          onStart: () {
            log.started++;
            return log.start;
          },
          onGone: () => log.gone++,
        ),
      ),
    ),
  );
  return log;
}

String? _spoken(WidgetTester tester) {
  for (final d in ['3', '2', '1']) {
    if (find.bySemanticsLabel(d).evaluate().isNotEmpty) return d;
  }
  return null;
}

double _numberOpacity(WidgetTester tester) => tester
    .widget<Opacity>(
      find
          .ancestor(
            of: find.byType(BrushNumber),
            matching: find.byType(Opacity),
          )
          .first,
    )
    .opacity;

Future<void> _pass(WidgetTester tester, int toTimer, int settle) async {
  await tester.pump(Duration(milliseconds: toTimer));
  await tester.pump(Duration(milliseconds: settle));
}

void main() {
  testWidgets('shows 3, 2 and 1 one second each, then starts', (tester) async {
    final handle = tester.ensureSemantics();
    final log = await _pump(tester);
    await tester.pump(const Duration(milliseconds: 50));
    expect(_spoken(tester), '3');

    await _pass(tester, 1000, 400);
    expect(_spoken(tester), '2');
    await _pass(tester, 600, 400);
    expect(_spoken(tester), '1');
    expect(log.started, 0);

    await tester.pump(const Duration(milliseconds: 600));
    expect(log.started, 1);
    handle.dispose();
  });

  testWidgets('the 3 grows in like the other numbers', (tester) async {
    await _pump(tester);
    await tester.pump(const Duration(milliseconds: 50));
    expect(_numberOpacity(tester), lessThan(1));

    await tester.pump(const Duration(milliseconds: 400));
    expect(_numberOpacity(tester), 1);
  });

  testWidgets('it is gone after the last transition, not before', (
    tester,
  ) async {
    final log = await _pump(tester);
    await tester.pump(const Duration(seconds: 3));
    expect(log.gone, 0);

    await tester.pump(const Duration(milliseconds: 400));
    expect(log.gone, 0);
    await tester.pump(const Duration(milliseconds: 600));
    expect(log.gone, 1);
    expect(log.started, 1);
  });

  testWidgets('it holds the screen until the recording has started', (
    tester,
  ) async {
    final log = await _pump(tester);
    final recording = Completer<bool>();
    log.start = recording.future;
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 2));
    expect(log.gone, 0);

    recording.complete(true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(log.gone, 0);
    await tester.pump(const Duration(seconds: 1));
    expect(log.gone, 1);
  });

  testWidgets('a start that fails ends the count at once', (tester) async {
    final log = await _pump(tester);
    log.start = Future.value(false);

    await tester.pump(const Duration(seconds: 3));
    await tester.pump();

    expect(log.gone, 1);
  });

  testWidgets('removed during the count, it never starts', (tester) async {
    final log = await _pump(tester);
    await tester.pump(const Duration(milliseconds: 2500));

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));

    expect(log.started, 0);
    expect(log.gone, 0);
  });

  testWidgets('with less motion the time is the same', (tester) async {
    final log = await _pump(tester, still: true);

    await tester.pump(const Duration(milliseconds: 2999));
    expect(log.started, 0);
    await tester.pump(const Duration(milliseconds: 1));
    expect(log.started, 1);
    await tester.pump();
    expect(log.gone, 1);
  });
}
