import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/startup/app_startup.dart';
import 'package:oral_collector/shared/widgets/entrance_glass.dart';

class _NoSession extends AuthNotifier {
  @override
  Future<void> restoreSession() async {}
}

void main() {
  testWidgets(
    'the startup gate opens only after the entrance photo is decoded',
    (tester) async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final cache = PaintingBinding.instance.imageCache..clear();
      final container = ProviderContainer(
        overrides: [authNotifierProvider.overrideWith(_NoSession.new)],
      );
      addTearDown(container.dispose);

      await tester.runAsync(() => container.read(appStartupProvider.future));

      final key = await AssetImage(
        EntrancePhoto.login.asset,
      ).obtainKey(ImageConfiguration.empty);
      expect(cache.containsKey(key), isTrue);
    },
  );
}
