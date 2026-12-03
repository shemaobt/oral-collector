import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/input_device_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_state.dart';
import 'package:oral_collector/features/recording/presentation/widgets/finalizing_overlay.dart';
import 'package:oral_collector/core/theme/app_colors.dart';
import 'package:oral_collector/features/recording/presentation/widgets/recording_step.dart';
import 'package:oral_collector/features/recording/presentation/widgets/scrolling_waveform.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/app_disc.dart';
import 'package:oral_collector/shared/widgets/brush_number.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MutableRecordingSessionNotifier extends RecordingSessionNotifier {
  _MutableRecordingSessionNotifier(this._initial);
  final RecordingState _initial;

  @override
  RecordingState build() => _initial;

  void setStateForTest(RecordingState newState) {
    state = newState;
  }
}

class _DegradedStopNotifier extends _MutableRecordingSessionNotifier {
  _DegradedStopNotifier(super.initial);

  @override
  Future<RecordingResult?> stopRecording() async => const RecordingResult(
    filePath: '/tmp/stopped.wav',
    durationSeconds: 12,
    degraded: true,
  );
}

class _FakeInputDeviceNotifier extends InputDeviceNotifier {
  @override
  InputDeviceState build() => const InputDeviceState();

  @override
  Future<void> refresh() async {}
}

const _dontClose = "Don't close the app. The form opens next.";

final _popScope = find.byType(PopScope<Object?>);

Widget _wrap({
  required RecordingState state,
  _MutableRecordingSessionNotifier? notifier,
  ValueChanged<RecordingResult>? onComplete,
}) {
  final notif = notifier ?? _MutableRecordingSessionNotifier(state);
  return ProviderScope(
    overrides: [
      recordingSessionNotifierProvider.overrideWith(() => notif),
      inputDeviceNotifierProvider.overrideWith(_FakeInputDeviceNotifier.new),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Scaffold(
        body: RecordingStep(
          genreId: 'g1',
          subcategoryId: 's1',
          onRecordingComplete: onComplete ?? (_) {},
        ),
      ),
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('does not show finalization UI in idle state', (tester) async {
    await tester.pumpWidget(_wrap(state: const RecordingState()));
    await tester.pump();
    expect(find.text(_dontClose), findsNothing);
    expect(find.byType(FinalizingOverlay), findsNothing);
  });

  testWidgets(
    'while saving the screen says Saving and offers nothing to press',
    (tester) async {
      await tester.pumpWidget(
        _wrap(
          state: const RecordingState(
            isRecording: true,
            finalizationStage: FinalizationStage.compressingAudio,
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Saving'), findsNWidgets(2));
      expect(find.text(_dontClose), findsOneWidget);
      expect(
        tester.widget<AppDisc>(find.byType(AppDisc)),
        isA<AppDisc>()
            .having((d) => d.tone, 'tone', DiscTone.working)
            .having((d) => d.pressable, 'pressable', isFalse),
      );
      for (final gone in ['Minimize', 'Pause', 'Stop and save', 'Discard']) {
        expect(find.text(gone), findsNothing, reason: gone);
      }
      expect(tester.hasRunningAnimations, isFalse);
    },
  );

  testWidgets('saving keeps the wave and mutes it and the clock', (
    tester,
  ) async {
    final amplitudes = StreamController<double>.broadcast();
    addTearDown(amplitudes.close);
    final live = RecordingState(
      isRecording: true,
      amplitudeStream: amplitudes.stream,
    );
    final notifier = _MutableRecordingSessionNotifier(live);
    await tester.pumpWidget(_wrap(state: live, notifier: notifier));
    await tester.pump();
    amplitudes.add(0.8);
    await tester.pump();

    notifier.setStateForTest(
      const RecordingState(finalizationStage: FinalizationStage.finalizing),
    );
    await tester.pump();

    final muted = AppColors.light.secondary;
    expect(
      find.byType(ScrollingWaveform),
      paints..rrect(color: muted.withValues(alpha: 0.35)),
    );
    expect(tester.widget<BrushNumber>(find.byType(BrushNumber)).color, muted);
  });

  testWidgets('shows error overlay when finalizationError is set', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        state: const RecordingState(
          finalizationErrorKind: FinalizationErrorKind.noSegments,
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(FinalizingOverlay), findsOneWidget);
    expect(find.text("Couldn't save this recording"), findsOneWidget);
    // Inline finalization widgets should NOT render in error state.
    expect(find.text(_dontClose), findsNothing);
  });

  testWidgets('inline UI appears when state transitions idle → finalizing', (
    tester,
  ) async {
    final notifier = _MutableRecordingSessionNotifier(const RecordingState());
    await tester.pumpWidget(
      _wrap(state: const RecordingState(), notifier: notifier),
    );
    await tester.pump();
    expect(find.text(_dontClose), findsNothing);

    notifier.setStateForTest(
      const RecordingState(finalizationStage: FinalizationStage.finalizing),
    );
    await tester.pump();
    expect(find.text(_dontClose), findsOneWidget);
  });

  testWidgets('inline UI dismisses when state transitions finalizing → idle', (
    tester,
  ) async {
    final notifier = _MutableRecordingSessionNotifier(
      const RecordingState(finalizationStage: FinalizationStage.finalizing),
    );
    await tester.pumpWidget(
      _wrap(
        state: const RecordingState(
          finalizationStage: FinalizationStage.finalizing,
        ),
        notifier: notifier,
      ),
    );
    await tester.pump();
    expect(find.text(_dontClose), findsOneWidget);

    notifier.setStateForTest(const RecordingState());
    await tester.pump();
    expect(find.text(_dontClose), findsNothing);
  });

  testWidgets('blocks back navigation while finalizing', (tester) async {
    await tester.pumpWidget(
      _wrap(
        state: const RecordingState(
          finalizationStage: FinalizationStage.compressingAudio,
        ),
      ),
    );
    await tester.pump();

    final popScope = tester.widget<PopScope>(_popScope.first);
    expect(popScope.canPop, isFalse);
  });

  testWidgets('blocks back navigation while error overlay is up', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        state: const RecordingState(
          finalizationErrorKind: FinalizationErrorKind.noSegments,
        ),
      ),
    );
    await tester.pump();
    final popScope = tester.widget<PopScope>(_popScope.first);
    expect(popScope.canPop, isFalse);
  });

  testWidgets('idle, nothing beneath, holds back for Home', (tester) async {
    await tester.pumpWidget(_wrap(state: const RecordingState()));
    await tester.pump();
    final popScope = tester.widget<PopScope>(_popScope.first);
    expect(popScope.canPop, isFalse);
  });

  testWidgets('an auto-stopped result fires onRecordingComplete', (
    tester,
  ) async {
    final notifier = _MutableRecordingSessionNotifier(const RecordingState());
    RecordingResult? completed;
    await tester.pumpWidget(
      _wrap(
        state: const RecordingState(),
        notifier: notifier,
        onComplete: (result) => completed = result,
      ),
    );
    await tester.pump();

    notifier.setStateForTest(
      const RecordingState(
        autoStoppedResult: RecordingResult(
          filePath: '/tmp/auto.m4a',
          durationSeconds: 12,
        ),
      ),
    );
    await tester.pump(); // ref.listen fires, schedules the post-frame callback
    await tester.pump(); // post-frame callback runs

    expect(completed, isNotNull);
    expect(completed!.filePath, '/tmp/auto.m4a');
  });

  testWidgets('a stop that lost quality says so as the form opens', (
    tester,
  ) async {
    final notifier = _MutableRecordingSessionNotifier(const RecordingState());
    await tester.pumpWidget(
      _wrap(state: const RecordingState(), notifier: notifier),
    );
    await tester.pump();

    notifier.setStateForTest(
      const RecordingState(
        autoStoppedResult: RecordingResult(
          filePath: '/tmp/auto.m4a',
          durationSeconds: 12,
          degraded: true,
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 750));

    expect(
      find.text('Saved. The sound may have lost quality.'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('«Stop» that ends with lost quality says so', (tester) async {
    await tester.pumpWidget(
      _wrap(
        state: const RecordingState(isRecording: true),
        notifier: _DegradedStopNotifier(
          const RecordingState(isRecording: true),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.bySemanticsLabel('Stop and save'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 750));

    expect(
      find.text('Saved. The sound may have lost quality.'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a stop error surfaces the recovery-failed snackbar', (
    tester,
  ) async {
    final notifier = _MutableRecordingSessionNotifier(const RecordingState());
    await tester.pumpWidget(
      _wrap(state: const RecordingState(), notifier: notifier),
    );
    await tester.pump();

    notifier.setStateForTest(
      const RecordingState(
        lastStopError: RecordingStopError(
          kind: RecordingStopErrorKind.finalizationFailed,
          recoverable: false,
        ),
      ),
    );
    await tester.pump(); // ref.listen fires, schedules the post-frame callback
    await tester.pump(); // post-frame callback calls showSnackBar
    await tester.pump(const Duration(milliseconds: 750)); // snackbar slides in

    expect(find.text('Recovery failed'), findsOneWidget);

    // Unmount to cancel the snackbar's auto-dismiss timer.
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });
}
