import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_word_button.dart';
import '../../../../shared/widgets/error_notice.dart';
import '../../../../shared/widgets/quick_notice.dart';
import '../../../project/presentation/notifiers/project_notifier.dart';
import '../../../storyteller/presentation/notifiers/project_storytellers_notifier.dart';
import '../../data/providers.dart';
import '../../data/services/recording_trash.dart';
import '../../data/services/recovery_coordinator.dart';
import '../../domain/entities/classification.dart';
import '../notifiers/interrupted_sessions_notifier.dart';
import '../notifiers/recording_session_notifier.dart';
import '../notifiers/recording_session_state.dart';
import 'save_recording_notifier.dart';
import 'save_step_frame.dart';
import 'what_about_step.dart';
import 'who_told_step.dart';

class SaveRecordingForm extends ConsumerStatefulWidget {
  const SaveRecordingForm({
    super.key,
    required this.target,
    required this.onSaved,
    required this.onLater,
    required this.onDiscarded,
    required this.onGivenBack,
  });

  final SaveRecordingTarget target;
  final VoidCallback onSaved;
  final VoidCallback onLater;
  final VoidCallback onDiscarded;
  final VoidCallback onGivenBack;

  @override
  ConsumerState<SaveRecordingForm> createState() => _SaveRecordingFormState();
}

class _SaveRecordingFormState extends ConsumerState<SaveRecordingForm> {
  late final StateController<RecordingResult?> _decision = ref.read(
    pendingRecordingDecisionProvider.notifier,
  );
  ({String title, DateTime? startedAt, bool kept})? _recording;

  RecordingResult get _result => widget.target;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      _decision.state = _result;
      final projectId = ref.read(projectNotifierProvider).activeProject?.id;
      if (projectId == null) return;
      unawaited(
        ref.read(projectStorytellersNotifierProvider.notifier).fetch(projectId),
      );
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_recording != null) return;
    final locale = Localizations.localeOf(context).toString();
    ref
        .read(saveRecordingProvider(widget.target).notifier)
        .recording(locale)
        .then((recording) {
          if (mounted) setState(() => _recording = recording);
        });
  }

  @override
  void dispose() {
    final decision = _decision;
    final owned = _result;
    Future.microtask(() {
      if (decision.mounted && identical(decision.state, owned)) {
        decision.state = null;
      }
    });
    super.dispose();
  }

  Widget _row(String meta) => SaveRecordingRow(
    filePath: _result.filePath,
    name: _recording?.title ?? '',
    meta: '${formatLength(_result.durationSeconds)} · $meta',
  );

  String _whenKept(AppLocalizations l10n) {
    final startedAt = _recording?.startedAt;
    if (_recording?.kept != true) return l10n.saveForm_recordedNow;
    if (startedAt == null) return '';
    return l10n.saveForm_keptWhen(
      formatWhen(
        startedAt,
        now: DateTime.now(),
        locale: Localizations.localeOf(context).toString(),
        l10n: l10n,
      ),
    );
  }

  void _toStepTwo() {
    final storytellerId = ref
        .read(saveRecordingProvider(widget.target))
        .storytellerId;
    final name = ref
        .read(projectStorytellersNotifierProvider)
        .storytellers
        .where((s) => s.id == storytellerId)
        .firstOrNull
        ?.name;
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (route) => Scaffold(
            body: WhatAboutStep(
              target: widget.target,
              recording: _row(name ?? ''),
              onBack: () => Navigator.of(route).pop(),
              onSave: () => _save(route),
              later: _laterButton(route),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _save(BuildContext route) async {
    final l10n = AppLocalizations.of(context);
    final notifier = ref.read(saveRecordingProvider(widget.target).notifier);
    try {
      await notifier.save(locale: Localizations.localeOf(context).toString());
    } on Exception catch (e) {
      if (route.mounted) {
        showErrorNotice(route, e, template: l10n.recording_uploadFailed);
      }
      return;
    }
    _decision.state = null;
    unawaited(HapticFeedback.mediumImpact());
    if (!route.mounted) return;
    showQuickNotice(route, l10n.recording_saved);
    Navigator.of(route).pop();
    widget.onSaved();
  }

  Future<void> _later() async {
    final interrupted = ref.read(interruptedSessionsNotifierProvider.notifier);
    final sessionId = _result.sessionId;
    if (sessionId != null) await interrupted.keepForLater(sessionId);
    if (_decision.mounted) _decision.state = null;
    if (!mounted) return;
    final stepOne = ModalRoute.of(context);
    Navigator.of(context).popUntil((route) => route == stepOne);
    widget.onLater();
  }

  Future<void> _discard() async {
    final sessionId = _result.sessionId;
    if (sessionId == null) return;
    final l10n = AppLocalizations.of(context);
    final sessions = ref.read(recordingSessionRepositoryProvider);
    final coordinator = ref.read(recoveryCoordinatorProvider);
    final pending = ref.read(pendingRecoveryProvider.notifier);
    final notice = quickNoticeOf(context);
    final result = _result;
    final onGivenBack = widget.onGivenBack;
    try {
      await RecordingTrash.putRecordingInTrash(sessions, sessionId);
    } on FileSystemException catch (e) {
      if (mounted) showErrorNotice(context, e);
      return;
    }
    await coordinator.refresh();
    if (_decision.mounted) _decision.state = null;

    Future<void> giveBack() async {
      if (!await RecordingTrash.giveBackRecording(sessions, sessionId)) return;
      await coordinator.refresh();
      pending.state = PendingRecovery(
        result: RecordingResult(
          filePath: result.filePath,
          durationSeconds: result.durationSeconds,
          format: result.format,
          sessionId: sessionId,
        ),
        sessionId: sessionId,
        genreId: kUnclassifiedGenreId,
        subcategoryId: kUnclassifiedSubcategoryId,
      );
      onGivenBack();
    }

    notice.show(
      l10n.saveForm_discarded,
      action: QuickNoticeAction.undo(() => unawaited(giveBack())),
    );
    if (mounted) widget.onDiscarded();
  }

  Widget _laterButton(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: l10n.saveForm_laterSpoken,
      excludeSemantics: true,
      onTap: _later,
      child: AppButton(
        label: l10n.saveForm_later,
        tone: HandCutButtonTone.quiet,
        size: HandCutButtonSize.small,
        onPressed: _later,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: false,
      child: BackButtonListener(
        onBackButtonPressed: _backOnStepOne,
        child: WhoToldStep(
          later: _laterButton(context),
          target: widget.target,
          recording: _row(_whenKept(l10n)),
          onChosen: _toStepTwo,
          foot: SizedBox(
            height: 48,
            child: AppWordButton(
              label: l10n.saveForm_discard,
              onPressed: _discard,
            ),
          ),
        ),
      ),
    );
  }

  Future<bool> _backOnStepOne() async {
    if (ModalRoute.of(context)?.isCurrent != true) return false;
    unawaited(_later());
    return true;
  }
}
