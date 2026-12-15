import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';

import '../../../../support/refused_microphone.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final granted in [true, false]) {
    test('asking before the start with the microphone '
        '${granted ? 'allowed' : 'refused'} answers $granted and starts '
        'nothing', () async {
      final microphone = refuseMicrophone(addTearDown)..granted = granted;
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(
        recordingSessionNotifierProvider.notifier,
      );

      expect(await notifier.askBeforeStart(), granted);

      expect(notifier.isMicrophoneBlocked(), !granted);
      expect(microphone.asked, [true]);
      expect(
        container.read(recordingSessionNotifierProvider).isInProgress,
        isFalse,
      );
    });
  }
}
