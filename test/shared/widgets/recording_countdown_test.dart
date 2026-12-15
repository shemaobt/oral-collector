import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/shared/widgets/recording_countdown.dart';

class _Log {
  int started = 0;
  int gone = 0;
}

Future<_Log> _pump(WidgetTester tester, {bool still = false}) async {
  final log = _Log();
  await tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: still),
        child: RecordingCountdown(
          onStart: () => log.started++,
          onGone: () => log.gone++,
        ),
      ),
    ),
  );
  return log;
}

String? _spoken(WidgetTester tester) {
  final digits = ['3', '2', '1'];
  for (final d in digits) {
    if (find.bySemanticsLabel(d).evaluate().isNotEmpty) return d;
  }
  return null;
}

Future<void> _pass(WidgetTester tester, int toTimer, int settle) async {
  await tester.pump(Duration(milliseconds: toTimer));
  await tester.pump(Duration(milliseconds: settle));
}

void main() {
  testWidgets('shows 3, 2 and 1 one second each, then starts', (tester) async {
    final handle = tester.ensureSemantics();
    final log = await _pump(tester);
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

  testWidgets('it is gone after the last transition, not before', (
    tester,
  ) async {
    final log = await _pump(tester);
    await tester.pump(const Duration(seconds: 3));
    expect(log.gone, 0);

    await tester.pump(const Duration(milliseconds: 400));
    expect(log.gone, 0);
    await tester.pump(const Duration(milliseconds: 100));
    expect(log.gone, 1);
    expect(log.started, 1);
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
