import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../shared/widgets/screen_header.dart';
import '../domain/entities/classification.dart';
import 'notifiers/recording_session_notifier.dart';
import 'notifiers/recording_session_state.dart';
import 'save_recording/save_recording_form.dart';
import 'widgets/confirmation_step.dart';
import 'widgets/recording_navigation_guard.dart';
import 'widgets/recording_step.dart';

class RecordingFlowScreen extends ConsumerStatefulWidget {
  const RecordingFlowScreen({super.key});

  @override
  ConsumerState<RecordingFlowScreen> createState() =>
      _RecordingFlowScreenState();
}

class _RecordingFlowScreenState extends ConsumerState<RecordingFlowScreen> {
  RecordingResult? _recordingResult;
  bool _startsAtOnce = true;

  void _onRecordingComplete(RecordingResult result) {
    setState(() => _recordingResult = result);
  }

  void _reRecord() {
    setState(() {
      _recordingResult = null;
      _startsAtOnce = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final result = _recordingResult;

    if (result != null && !ref.watch(isWebPlatformProvider)) {
      final router = GoRouter.of(context);
      return Scaffold(
        body: SaveRecordingForm(
          target: result,
          onSaved: () => context.go('/home'),
          onLater: () => context.go('/home'),
          onDiscarded: () => router.go('/home'),
          onGivenBack: () => router.go('/recovery-confirm'),
        ),
      );
    }

    return RecordingNavigationGuard(
      child: Scaffold(
        appBar: ScreenHeader(
          title: result == null
              ? l10n.recording_recordingStep
              : l10n.recording_reviewStep,
        ),
        body: result == null
            ? RecordingStep(
                genreId: kUnclassifiedGenreId,
                subcategoryId: kUnclassifiedSubcategoryId,
                onRecordingComplete: _onRecordingComplete,
                startsAtOnce: _startsAtOnce,
              )
            : ConfirmationStep(
                result: result,
                genreId: kUnclassifiedGenreId,
                subcategoryId: kUnclassifiedSubcategoryId,
                genreName: null,
                subcategoryName: null,
                onReRecord: _reRecord,
                onDiscard: () => context.go('/home'),
                onKeepForLater: () => context.go('/home'),
              ),
      ),
    );
  }
}
