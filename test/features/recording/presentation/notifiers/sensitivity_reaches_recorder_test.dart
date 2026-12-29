import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/database/database_provider.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/input_device_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:record/record.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockAudioRecorder extends Mock implements AudioRecorder {}

class _FakeRecordConfig extends Fake implements RecordConfig {}

class _NoDevices extends InputDeviceNotifier {
  @override
  InputDeviceState build() => const InputDeviceState();

  @override
  Future<void> refresh() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    registerFallbackValue(_FakeRecordConfig());
    registerFallbackValue(Duration.zero);
  });

  late AppDatabase db;
  late StreamController<Amplitude> amplitude;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    amplitude = StreamController<Amplitude>.broadcast();
  });

  tearDown(() async {
    await amplitude.close();
    await db.close();
  });

  Future<double> levelOfMinus50dB({required Map<String, Object> stored}) async {
    SharedPreferences.setMockInitialValues(stored);
    final recorder = _MockAudioRecorder();
    when(() => recorder.hasPermission()).thenAnswer((_) async => true);
    when(
      () => recorder.start(any(), path: any(named: 'path')),
    ).thenAnswer((_) async {});
    when(
      () => recorder.onAmplitudeChanged(any()),
    ).thenAnswer((_) => amplitude.stream);
    when(
      () => recorder.onStateChanged(),
    ).thenAnswer((_) => const Stream<RecordState>.empty());
    when(() => recorder.stop()).thenAnswer((_) async => null);
    when(() => recorder.dispose()).thenAnswer((_) async {});
    when(
      () => recorder.isEncoderSupported(AudioEncoder.opus),
    ).thenAnswer((_) async => true);
    when(
      () => recorder.isEncoderSupported(AudioEncoder.aacLc),
    ).thenAnswer((_) async => false);
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        isWebPlatformProvider.overrideWithValue(true),
        webAudioRecorderFactoryProvider.overrideWithValue(() => recorder),
        inputDeviceNotifierProvider.overrideWith(_NoDevices.new),
      ],
    );
    addTearDown(container.dispose);

    final started = await container
        .read(recordingSessionNotifierProvider.notifier)
        .startRecording('genre-1', 'sub-1');
    expect(started, isTrue);
    final level = container
        .read(recordingSessionNotifierProvider)
        .amplitudeStream!
        .first;
    amplitude.add(Amplitude(current: -50, max: -50));
    return level;
  }

  test('the first recording after a restart uses the stored Alta', () async {
    expect(
      await levelOfMinus50dB(stored: {'noise_sensitivity': 'high'}),
      closeTo(0.375, 0.001),
    );
  });

  test('the first recording after a restart uses the stored Baixa', () async {
    expect(await levelOfMinus50dB(stored: {'noise_sensitivity': 'low'}), 0);
  });

  test('with nothing chosen the recording uses Média', () async {
    expect(await levelOfMinus50dB(stored: {}), closeTo(0.167, 0.001));
  });
}
