import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart' show LocalRecording;
import '../../../../core/l10n/content_l10n.dart';
import '../../../../core/observability/error_reporter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_word_button.dart';
import '../../../../shared/widgets/error_notice.dart';
import '../../../../shared/widgets/quick_notice.dart';
import '../../../genre/domain/entities/genre.dart';
import '../../../genre/presentation/notifiers/genre_notifier.dart';
import '../../../project/presentation/notifiers/project_notifier.dart';
import '../../../storyteller/presentation/notifiers/project_storytellers_notifier.dart';
import '../../../sync/presentation/notifiers/sync_notifier.dart';
import '../../data/providers.dart';
import '../../data/services/direct_recording_uploader.dart';
import '../../data/services/recording_trash.dart';
import '../../data/services/recovery_coordinator.dart';
import '../../data/services/stopped_web_send.dart';
import '../../domain/entities/classification.dart';
import '../notifiers/interrupted_sessions_notifier.dart';
import '../notifiers/recording_detail_notifier.dart';
import '../notifiers/recording_session_notifier.dart';
import '../notifiers/recording_session_state.dart';
import '../widgets/para_salvar_sheet.dart';
import '../widgets/undo_discard.dart';
import 'genre_step.dart';
import 'register_step.dart';
import 'save_recording_notifier.dart';
import 'save_recording_web_page.dart';
import 'save_step_frame.dart';
import 'subcategory_step.dart';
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
  bool get _discarding =>
      ref.read(saveRecordingProvider(widget.target)).discarding;
  bool get _sending => ref.read(saveRecordingProvider(widget.target)).sending;

  RecordingResult get _result => widget.target;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      _decision.state = _result;
      if (ref.read(isWebPlatformProvider) &&
          ref.read(syncNotifierProvider).isOnline) {
        unawaited(ref.read(genreNotifierProvider.notifier).fetchGenres());
      }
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

  Widget _row(String meta, {bool saved = false}) => SaveRecordingRow(
    filePath: _result.filePath,
    name: _recording?.title ?? '',
    meta: '${formatLength(_result.durationSeconds)} · $meta',
    saved: saved,
  );

  String _storytellerName() {
    final storytellerId = ref
        .read(saveRecordingProvider(widget.target))
        .storytellerId;
    return ref
            .read(projectStorytellersNotifierProvider)
            .storytellers
            .where((s) => s.id == storytellerId)
            .firstOrNull
            ?.name ??
        '';
  }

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
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (route) => Scaffold(
            body: WhatAboutStep(
              target: widget.target,
              recording: _row(_storytellerName()),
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
    unawaited(
      Navigator.of(route).push(
        MaterialPageRoute<void>(
          builder: (step) => Scaffold(
            body: PopScope(
              canPop: false,
              onPopInvokedWithResult: (didPop, _) {
                if (!didPop) _leaveSaved();
              },
              child: GenreStep(
                target: widget.target,
                recording: _row(_storytellerName(), saved: true),
                onChosen: (genre) => _chooseGenre(step, genre),
                later: _laterSavedButton(step),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _send() async {
    if (_sending || _discarding) return;
    final l10n = AppLocalizations.of(context);
    final notifier = ref.read(saveRecordingProvider(widget.target).notifier);
    try {
      await notifier.save(locale: Localizations.localeOf(context).toString());
    } on Exception catch (e) {
      if (!mounted) return;
      if (isDuplicateRecordingTitle(e)) {
        showQuickNotice(
          context,
          l10n.saveForm_titleTaken,
          tone: QuickNoticeTone.failed,
        );
      } else if (ref.read(saveRecordingProvider(widget.target)).stoppedAt ==
          null) {
        showErrorNotice(context, e, template: l10n.recording_uploadFailed);
      }
      return;
    }
    _decision.state = null;
    if (!mounted) return;
    showQuickNotice(context, l10n.saveForm_savedAndSent);
    widget.onSaved();
  }

  Future<void> _chooseGenre(BuildContext step, Genre genre) async {
    final name = localizedGenreName(
      AppLocalizations.of(step),
      genre.name,
      id: genre.id,
    );
    if (genre.subcategories.isEmpty) {
      if (await _classify(step, genreId: genre.id) && step.mounted) {
        await _toRegister(step, said: name, genreId: genre.id);
      }
      return;
    }
    ref.read(saveRecordingProvider(widget.target).notifier).pickGenre(genre.id);
    await Navigator.of(step).push(
      MaterialPageRoute<void>(
        builder: (route) => Scaffold(
          body: SubcategoryStep(
            target: widget.target,
            genre: genre,
            recording: _row('${_storytellerName()} · $name', saved: true),
            onBack: () => Navigator.of(route).pop(),
            onChosen: (subcategory) async {
              final said = localizedSubcategoryName(
                AppLocalizations.of(route),
                subcategory.name,
                id: subcategory.id,
              );
              if (await _classify(
                    route,
                    genreId: genre.id,
                    subcategoryId: subcategory.id,
                  ) &&
                  route.mounted) {
                await _toRegister(
                  route,
                  said: said,
                  genreId: genre.id,
                  subcategoryId: subcategory.id,
                );
              }
            },
            later: _laterSavedButton(route),
          ),
        ),
      ),
    );
  }

  Future<void> _toRegister(
    BuildContext step, {
    required String said,
    required String genreId,
    String? subcategoryId,
  }) => Navigator.of(step).push(
    MaterialPageRoute<void>(
      builder: (route) => Scaffold(
        body: RegisterStep(
          target: widget.target,
          recording: _row('${_storytellerName()} · $said', saved: true),
          onBack: () => Navigator.of(route).pop(),
          onChosen: (register) async {
            if (await _classify(
              route,
              genreId: genreId,
              subcategoryId: subcategoryId,
              registerId: register.id,
            )) {
              _leaveSaved();
            }
          },
          later: _laterSavedButton(route),
        ),
      ),
    ),
  );

  Future<bool> _classify(
    BuildContext step, {
    required String genreId,
    String? subcategoryId,
    String? registerId,
  }) async {
    final failed = AppLocalizations.of(step).recording_updateFailed;
    final outcome = await ref
        .read(saveRecordingProvider(widget.target).notifier)
        .classify(
          genreId: genreId,
          subcategoryId: subcategoryId,
          registerId: registerId,
        );
    switch (outcome) {
      case RecordingMutationResult.success ||
          RecordingMutationResult.savedLocallyOnly:
        return true;
      case RecordingMutationResult.failed ||
          RecordingMutationResult.forbidden ||
          RecordingMutationResult.titleConflict:
        if (step.mounted) {
          showQuickNotice(step, failed, tone: QuickNoticeTone.failed);
        }
        return false;
    }
  }

  void _leaveSaved() {
    if (!mounted) return;
    if (ref.read(saveRecordingProvider(widget.target)).classifying) return;
    final stepOne = ModalRoute.of(context);
    Navigator.of(context).popUntil((route) => route == stepOne);
    widget.onSaved();
  }

  Future<void> _later() async {
    if (_sending) return;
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
    if (_discarding || _sending) return;
    final save = ref.read(saveRecordingProvider(widget.target).notifier);
    save.markDiscarding(on: true);
    try {
      await _trashRecording();
    } finally {
      if (mounted) save.markDiscarding(on: false);
    }
  }

  Future<void> _trashRecording() async {
    final sessionId = _result.sessionId;
    if (sessionId == null) return;
    final stopped = ref.read(isWebPlatformProvider)
        ? await ref
              .read(saveRecordingProvider(widget.target).notifier)
              .stoppedSends()
        : const <LocalRecording>[];
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    final sessions = ref.read(recordingSessionRepositoryProvider);
    final coordinator = ref.read(recoveryCoordinatorProvider);
    final pending = ref.read(pendingRecoveryProvider.notifier);
    final notice = quickNoticeOf(context);
    final result = _result;
    final onGivenBack = widget.onGivenBack;
    final reporter = ref.read(errorReporterProvider);
    final web = ref.read(isWebPlatformProvider);
    final recorder = ref.read(recordingSessionNotifierProvider.notifier);
    final interrupted = ref.read(interruptedSessionsNotifierProvider.notifier);
    final api = ref.read(recordingApiRepositoryProvider);
    final rows = ref.read(localRecordingRepositoryProvider);
    final navigator = Navigator.of(context, rootNavigator: true);
    final kept = keptForLater(
      ref,
      show: () => unawaited(ParaSalvarSheet.show(navigator.context)),
    );
    try {
      if (web) {
        await sessions.markDiscarded(sessionId);
      } else {
        await RecordingTrash.putRecordingInTrash(sessions, sessionId);
      }
    } on FileSystemException catch (e) {
      if (mounted) showErrorNotice(context, e);
      return;
    }
    await coordinator.refresh();
    if (_decision.mounted) _decision.state = null;

    var givenBack = false;
    Future<bool> giveBack(String id) async {
      givenBack = true;
      final back = web
          ? (await recorder.giveBackDiscarded(id)).form != null
          : await RecordingTrash.giveBackRecording(sessions, id);
      if (!back) return false;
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
      return true;
    }

    Future<void> forget() async {
      if (!await discardStoppedWebSends(api, rows, stopped)) {
        await interrupted.keepForLater(sessionId);
        notice.show(l10n.recording_deleteFailed, tone: QuickNoticeTone.failed);
        return;
      }
      await recorder.forgetDiscarded(sessionId);
    }

    notice.show(
      stopped.isNotEmpty
          ? l10n.saveForm_sendDiscarded
          : l10n.saveForm_discarded,
      action: QuickNoticeAction.undo(
        () => unawaited(
          undoDiscard(
            notice: notice,
            l10n: l10n,
            reporter: reporter,
            sessionIds: [sessionId],
            giveBack: giveBack,
            kept: kept,
          ),
        ),
      ),
      onGone: web
          ? () {
              if (!givenBack) unawaited(forget());
            }
          : null,
    );
    if (mounted) widget.onDiscarded();
  }

  Widget _laterButton(BuildContext context, {bool web = false}) {
    final l10n = AppLocalizations.of(context);
    return Consumer(
      builder: (context, ref, _) {
        final later =
            ref.watch(
              saveRecordingProvider(widget.target).select((s) => s.sending),
            )
            ? null
            : _later;
        return Semantics(
          button: true,
          enabled: later != null,
          label: web ? l10n.saveForm_laterWebSpoken : l10n.saveForm_laterSpoken,
          excludeSemantics: true,
          onTap: later,
          child: AppButton(
            label: l10n.saveForm_later,
            tone: HandCutButtonTone.quiet,
            size: HandCutButtonSize.small,
            onPressed: later,
          ),
        );
      },
    );
  }

  Widget _laterSavedButton(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Consumer(
      builder: (context, ref, _) {
        final leave =
            ref.watch(
              saveRecordingProvider(widget.target).select((s) => s.classifying),
            )
            ? null
            : _leaveSaved;
        return Semantics(
          button: true,
          enabled: leave != null,
          label: l10n.saveForm_laterSavedSpoken,
          excludeSemantics: true,
          onTap: leave,
          child: AppButton(
            label: l10n.saveForm_later,
            tone: HandCutButtonTone.quiet,
            size: HandCutButtonSize.small,
            onPressed: leave,
          ),
        );
      },
    );
  }

  String _recordedWhen() {
    final startedAt = _recording?.startedAt;
    if (startedAt == null) return '';
    return formatDayWordAndClock(
      startedAt,
      now: DateTime.now(),
      locale: Localizations.localeOf(context).toString(),
      l10n: AppLocalizations.of(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (ref.watch(isWebPlatformProvider)) {
      return SaveRecordingWebPage(
        target: widget.target,
        recordedWhen: _recordedWhen(),
        datedTitle: _recording?.title ?? '',
        later: _laterButton(context, web: true),
        onSend: _send,
        onDiscard: _discard,
      );
    }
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
    final shell = ModalRoute.of(Navigator.of(context).context);
    if (ModalRoute.of(context)?.isCurrent != true ||
        shell?.isCurrent == false) {
      return false;
    }
    unawaited(_later());
    return true;
  }
}
