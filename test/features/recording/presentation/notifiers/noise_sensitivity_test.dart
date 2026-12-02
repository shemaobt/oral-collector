import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<NoiseSensitivity> _firstRead() async {
  final container = ProviderContainer();
  addTearDown(container.dispose);
  return container.read(noiseSensitivityProvider.future);
}

void main() {
  test('reads Média when nothing was chosen', () async {
    SharedPreferences.setMockInitialValues({});

    expect(await _firstRead(), NoiseSensitivity.medium);
  });

  test('the first read of a fresh container reads the stored Alta', () async {
    SharedPreferences.setMockInitialValues({'noise_sensitivity': 'high'});

    expect(await _firstRead(), NoiseSensitivity.high);
  });

  test('reads Alta after it was chosen and the app restarted', () async {
    SharedPreferences.setMockInitialValues({});
    final first = ProviderContainer();
    addTearDown(first.dispose);
    await first
        .read(noiseSensitivityProvider.notifier)
        .choose(NoiseSensitivity.high);

    expect(await _firstRead(), NoiseSensitivity.high);
  });
}
