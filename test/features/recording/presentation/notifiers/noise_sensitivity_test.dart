import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_state.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

Future<NoiseSensitivity> _firstRead() async {
  final container = ProviderContainer();
  addTearDown(container.dispose);
  return container.read(noiseSensitivityProvider.future);
}

class _UnreadableStore extends SharedPreferencesStorePlatform {
  @override
  Future<Map<String, Object>> getAll() async =>
      throw Exception('the preferences cannot be read');

  @override
  Future<bool> clear() async => true;

  @override
  Future<bool> remove(String key) async => true;

  @override
  Future<bool> setValue(String valueType, String key, Object value) async =>
      true;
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

  test('reads Média when the preferences cannot be read', () async {
    SharedPreferences.setMockInitialValues({});
    final readable = SharedPreferencesStorePlatform.instance;
    SharedPreferencesStorePlatform.instance = _UnreadableStore();
    addTearDown(() => SharedPreferencesStorePlatform.instance = readable);

    expect(await _firstRead(), NoiseSensitivity.medium);
  });
}
