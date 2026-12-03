import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> pumpUntil(WidgetTester tester, bool Function() done) async {
  for (var i = 0; i < 250; i++) {
    if (done()) return;
    await tester.runAsync(() => Future<void>.delayed(Durations.short1));
    await tester.pump(Durations.short1);
  }
  fail('still waiting after 250 rounds of real time and frames');
}
