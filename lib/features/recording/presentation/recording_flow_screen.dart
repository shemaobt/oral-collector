import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../domain/entities/classification.dart';
import 'notifiers/recording_session_notifier.dart';
import 'notifiers/recording_session_state.dart';
import 'save_recording/save_recording_form.dart';
import 'widgets/recording_step.dart';

class RecordingFlowScreen extends ConsumerStatefulWidget {
  const RecordingFlowScreen({super.key, this.stopped});

  final RecordingResult? stopped;

  @override
  ConsumerState<RecordingFlowScreen> createState() =>
      _RecordingFlowScreenState();
}

class _RecordingFlowScreenState extends ConsumerState<RecordingFlowScreen> {
  late RecordingResult? _recordingResult = widget.stopped;

  void _onRecordingComplete(RecordingResult result) {
    setState(() => _recordingResult = result);
  }

  @override
  Widget build(BuildContext context) {
    final result = _recordingResult;
    final asked = ref.watch(takeAskedProvider);
    if (asked) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(takeAskedProvider.notifier).state = false;
      });
    }

    if (result != null) {
      final router = GoRouter.of(context);
      return Scaffold(
        body: SaveRecordingForm(
          target: result,
          onSaved: () => context.go('/recordings'),
          onLater: () => context.go('/home'),
          onDiscarded: () => router.go('/home'),
          onGivenBack: () => router.go('/recovery-confirm'),
        ),
      );
    }

    return Scaffold(
      body: RecordingStep(
        genreId: kUnclassifiedGenreId,
        subcategoryId: kUnclassifiedSubcategoryId,
        onRecordingComplete: _onRecordingComplete,
        startsAtOnce: asked || !ref.watch(isWebPlatformProvider),
      ),
    );
  }
}
