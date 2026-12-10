import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'dart:ui' show FramePhase, FrameTiming, PlatformDispatcher;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:oral_collector/features/auth/presentation/login_screen.dart';
import 'package:oral_collector/features/home/presentation/home_screen.dart';
import 'package:oral_collector/features/recording/presentation/recording_detail_screen.dart';
import 'package:oral_collector/features/recording/presentation/trim_editor_screen.dart';
import 'package:oral_collector/features/recording/presentation/widgets/cut_wave_card.dart';
import 'package:oral_collector/features/recording/presentation/widgets/recording_row.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/main.dart' as app;

const _email = String.fromEnvironment('JOURNEY_EMAIL');
const _password = String.fromEnvironment('JOURNEY_PASSWORD');

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.benchmarkLive;

  testWidgets('main journey', (tester) async {
    final errorHandler = FlutterError.onError;
    final platformErrorHandler = PlatformDispatcher.instance.onError;
    await const FlutterSecureStorage().deleteAll();

    final start = Timeline.now;
    final firstRaster = Completer<int>();
    void watchFirstFrame(List<FrameTiming> timings) {
      for (final timing in timings) {
        if (timing.timestampInMicroseconds(FramePhase.vsyncStart) >= start &&
            !firstRaster.isCompleted) {
          firstRaster.complete(
            timing.timestampInMicroseconds(FramePhase.rasterFinish),
          );
        }
      }
    }

    binding.addTimingsCallback(watchFirstFrame);
    app.main();
    await _waitFor(tester, find.byType(app.OralCollectorApp));
    FlutterError.onError = errorHandler;
    PlatformDispatcher.instance.onError = platformErrorHandler;
    await _waitFor(tester, find.byType(LoginScreen));
    final firstScreen = (Timeline.now - start) ~/ 1000;
    final firstFrame = (await firstRaster.future - start) ~/ 1000;
    binding.removeTimingsCallback(watchFirstFrame);

    final l10n = AppLocalizations.of(tester.element(find.byType(LoginScreen)));
    final steps = <String, Future<void> Function()>{
      'sign_in': () async {
        tester.testTextInput.register();
        await tester.enterText(find.byType(EditableText).at(0), _email);
        await tester.enterText(find.byType(EditableText).at(1), _password);
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await _waitFor(tester, find.byType(HomeScreen));
      },
      'recordings': () async {
        await tester.tap(find.text(l10n.nav_recordings).last);
        await _waitFor(tester, _sentRecording);
      },
      'recording_page': () async {
        await tester.ensureVisible(_sentRecording.first);
        await tester.tap(_sentRecording.first);
        await _waitFor(tester, find.byType(RecordingDetailScreen));
      },
      'cut': () async {
        await tester.ensureVisible(find.text(l10n.recording_editAudio));
        await tester.pump(const Duration(milliseconds: 500));
        await tester.tap(find.text(l10n.recording_editAudio));
        await _waitFor(
          tester,
          find.text(l10n.common_download).hitTestable(),
          or: find.byType(TrimEditorScreen),
        );
        if (find.byType(TrimEditorScreen).evaluate().isEmpty) {
          await tester.tap(find.text(l10n.common_download));
        }
        await _waitFor(tester, find.byKey(kCutStartDiscKey));
      },
      'back_home': () async {
        await _systemBack(tester);
        await _waitFor(
          tester,
          find.byType(RecordingDetailScreen).hitTestable(),
        );
        await _systemBack(tester);
        await tester.tap(find.text(l10n.nav_home).last);
        await _waitFor(tester, find.byType(HomeScreen).hitTestable());
      },
    };
    for (final MapEntry(key: step, value: walk) in steps.entries) {
      await binding.watchPerformance(walk, reportKey: step);
    }

    binding.reportData = {
      'device': await _device(),
      'time_to_first_frame_ms': firstFrame,
      'time_to_first_screen_ms': firstScreen,
      'frame_budget_ms': 16,
      'steps': {
        for (final step in steps.keys)
          step: _frames(binding.reportData![step] as Map<String, dynamic>),
      },
    };
  });
}

Map<String, Object?> _frames(Map<String, dynamic> summary) => {
  'frames': summary['frame_count'],
  'build_average_ms': summary['average_frame_build_time_millis'],
  'build_worst_ms': summary['worst_frame_build_time_millis'],
  'build_over_budget': summary['missed_frame_build_budget_count'],
  'raster_average_ms': summary['average_frame_rasterizer_time_millis'],
  'raster_worst_ms': summary['worst_frame_rasterizer_time_millis'],
  'raster_over_budget': summary['missed_frame_rasterizer_budget_count'],
};

final _sentRecording = find.byWidgetPredicate(
  (widget) =>
      widget is RecordingRow && (widget.recording.gcsUrl ?? '').isNotEmpty,
);

Future<String> _device() async {
  if (!Platform.isAndroid) {
    return '${Platform.operatingSystem} ${Platform.operatingSystemVersion}';
  }
  Future<String> prop(String name) async =>
      ((await Process.run('getprop', [name])).stdout as String).trim();
  final emulator = await prop('ro.kernel.qemu') == '1' ? ' (emulator)' : '';
  return '${await prop('ro.product.manufacturer')} '
      '${await prop('ro.product.model')}, '
      'Android ${await prop('ro.build.version.release')}$emulator';
}

Future<void> _waitFor(
  WidgetTester tester,
  Finder finder, {
  Finder? or,
  Duration timeout = const Duration(seconds: 30),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (finder.evaluate().isEmpty && (or?.evaluate().isEmpty ?? true)) {
    if (DateTime.now().isAfter(deadline)) {
      throw TestFailure('Not on screen after $timeout: $finder');
    }
    await tester.pump(const Duration(milliseconds: 10));
  }
}

Future<void> _systemBack(WidgetTester tester) async {
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    'flutter/navigation',
    const JSONMessageCodec().encodeMessage({'method': 'popRoute'}),
    (_) {},
  );
  await tester.pump(const Duration(seconds: 1));
}
