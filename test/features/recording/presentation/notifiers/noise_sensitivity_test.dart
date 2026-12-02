import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<NoiseSensitivity> _opened() async {
  final container = ProviderContainer();
  addTearDown(container.dispose);
  container.listen(noiseSensitivityProvider, (_, _) {});
  await Future<void>.delayed(Duration.zero);
  return container.read(noiseSensitivityProvider);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('reads Média when nothing was chosen', () async {
    expect(await _opened(), NoiseSensitivity.medium);
  });

  test('reads Alta after it was chosen and the app restarted', () async {
    final first = ProviderContainer();
    addTearDown(first.dispose);
    await first
        .read(noiseSensitivityProvider.notifier)
        .choose(NoiseSensitivity.high);
    expect(first.read(noiseSensitivityProvider), NoiseSensitivity.high);

    expect(await _opened(), NoiseSensitivity.high);
  });
}
