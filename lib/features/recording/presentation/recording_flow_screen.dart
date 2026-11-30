import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../shared/widgets/screen_header.dart';
import '../domain/entities/classification.dart';
import 'notifiers/recording_session_state.dart';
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

  void _onRecordingComplete(RecordingResult result) {
    setState(() => _recordingResult = result);
  }

  void _reRecord() {
    setState(() => _recordingResult = null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final result = _recordingResult;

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
                genreName: null,
                subcategoryName: null,
                onRecordingComplete: _onRecordingComplete,
                startsAtOnce: true,
              )
            : ConfirmationStep(
                result: result,
                genreId: kUnclassifiedGenreId,
                subcategoryId: kUnclassifiedSubcategoryId,
                genreName: null,
                subcategoryName: null,
                onReRecord: _reRecord,
                onDiscard: () => context.go('/home'),
                // Home, not back to the flow: the person is leaving to do
                // something else, and home is where the unsaved-recordings
                // banner is.
                onKeepForLater: () => context.go('/home'),
              ),
      ),
    );
  }
}
