import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/screen_tips/presentation/seen_tips_notifier.dart';
import 'package:oral_collector/shared/widgets/app_selector.dart';
import 'package:oral_collector/shared/widgets/screen_tip/screen_tip_layer.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/router_app.dart';
import '../../support/settle_tips.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Gravações points its tip at the views', (tester) async {
    final app = await pumpApp(tester, at: '/recordings');
    await app.read(seenTipsProvider.notifier).restore();
    await settleTips(tester);

    expect(find.text('What is left to do'), findsOneWidget);
    expect(
      tester.widget<ScreenTipLayer>(find.byType(ScreenTipLayer)).target,
      tester.getRect(find.byType(AppSelector)),
    );
  });
}
