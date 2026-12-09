import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/startup/app_frame.dart';

void main() {
  Future<double> scaledTenPoints(WidgetTester tester, double system) async {
    late double result;
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(system)),
        child: AppFrame(
          browserReducedMotion: () => false,
          watchBrowserReducedMotion: () => const Stream<bool>.empty(),
          child: Builder(
            builder: (context) {
              result = MediaQuery.textScalerOf(context).scale(10);
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    return result;
  }

  testWidgets(
    'system font size of twice reaches the screens as one and a half',
    (tester) async {
      expect(await scaledTenPoints(tester, 2.0), 15.0);
    },
  );

  testWidgets('system font size up to one and a half passes through', (
    tester,
  ) async {
    expect(await scaledTenPoints(tester, 1.3), closeTo(13.0, 0.001));
    expect(await scaledTenPoints(tester, 1.0), 10.0);
  });
}
