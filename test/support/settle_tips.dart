import 'package:flutter_test/flutter_test.dart';

Future<void> settleTips(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 600));
  }
}
