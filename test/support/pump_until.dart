import 'dart:async';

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

Future<void> waitUntil(FutureOr<bool> Function() done) async {
  for (var i = 0; i < 300; i++) {
    if (await done()) return;
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  fail('still waiting after 300 rounds of real time');
}
