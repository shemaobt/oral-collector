// ignore_for_file: only_kit_pieces
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/observability/error_reporter.dart';
import '../../../../core/router/navigation.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_disc.dart';
import '../../../../shared/widgets/app_question.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/quick_notice.dart';
import '../../../../shared/widgets/record_button.dart';
import '../../../../shared/widgets/recording_clock.dart';
import '../../../../shared/widgets/recording_countdown.dart';
import '../../../../shared/widgets/round_button.dart';
import '../../../../shared/widgets/status_banner.dart';
import '../../data/services/storage_guard.dart';
import '../microphone_blocked_screen.dart';
import '../notifiers/input_device_notifier.dart';
import '../notifiers/recording_session_notifier.dart';
import '../notifiers/recording_session_state.dart';
import 'control_button.dart';
import 'finalizing_overlay.dart';
import 'para_salvar_sheet.dart';
import 'reduced_quality_notice.dart';
import 'scrolling_waveform.dart';
import 'undo_discard.dart';

enum _Phase { idle, checking, counting, leaving }

class RecordingStep extends ConsumerStatefulWidget {
  const RecordingStep({
    super.key,
    required this.genreId,
    required this.subcategoryId,
    required this.onRecordingComplete,
    this.startsAtOnce = false,
  });

  final String genreId;
  final String subcategoryId;
  final ValueChanged<RecordingResult> onRecordingComplete;
  final bool startsAtOnce;

  @override
  ConsumerState<RecordingStep> createState() => _RecordingStepState();
}

class _RecordingStepState extends ConsumerState<RecordingStep>
    with WidgetsBindingObserver {
  bool _wasBackgrounded = false;
  bool _showBackgroundResumeBanner = false;
  Timer? _backgroundBannerTimer;
  _Phase _phase = _Phase.idle;
  late bool _opening = _opensToCount;
  bool _countFromDisc = false;
  bool _leftDuringCheck = false;
  bool _covering = false;
  late final StateController<bool> _cover;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _cover = ref.read(countCoverProvider.notifier);
    Future.microtask(() {
      if (!mounted) return;
      ref
          .read(recordingSessionNotifierProvider.notifier)
          .forgetMicrophoneRefusal();
      ref.read(inputDeviceNotifierProvider.notifier).refresh();
      if (widget.startsAtOnce) _startUnlessBlocked();
    });
  }

  @override
  void didUpdateWidget(RecordingStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.startsAtOnce || oldWidget.startsAtOnce) return;
    _opening = _opensToCount;
    Future.microtask(() {
      if (mounted) _startUnlessBlocked();
    });
  }

  bool get _opensToCount {
    final recState = ref.read(recordingSessionNotifierProvider);
    return widget.startsAtOnce && !recState.isInProgress;
  }

  void _startUnlessBlocked() {
    if (!ref.read(recordingSessionNotifierProvider).hasFinalizationError &&
        ModalRoute.isCurrentOf(context) != false) {
      _startOnce();
    } else {
      setState(() => _opening = false);
    }
  }

  void _startOnce() {
    final notifier = ref.read(recordingSessionNotifierProvider.notifier);
    unawaited(
      _handleRecordTap(
        notifier,
        ref.read(recordingSessionNotifierProvider),
        fromDisc: false,
      ),
    );
  }

  @override
  void dispose() {
    if (_covering) {
      final cover = _cover;
      Future.microtask(() {
        if (cover.mounted) cover.state = false;
      });
    }
    _backgroundBannerTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The framework synthesizes intermediate states, so the return path is
    // always paused → hidden → inactive → resumed. We can't key off the state
    // right before `resumed` (it's always `inactive`); instead we remember
    // whether the app actually went to background (hidden/paused) and act on
    // the next `resumed`. A bare `inactive` blip (e.g. iOS control center)
    // never sets the flag, so it neither re-activates nor shows the banner.
    if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      _wasBackgrounded = true;
      _leftDuringCheck = _phase == _Phase.checking;
      _cancelCount();
    }
    if (state != AppLifecycleState.resumed) return;
    final wasBackgrounded = _wasBackgrounded;
    _wasBackgrounded = false;
    if (!wasBackgrounded) return;
    if (!ref.read(recordingSessionNotifierProvider).isRecording) return;
    unawaited(
      ref
          .read(recordingSessionNotifierProvider.notifier)
          .reactivateAudioSession(),
    );
    if (!mounted) return;
    setState(() => _showBackgroundResumeBanner = true);
    _backgroundBannerTimer?.cancel();
    _backgroundBannerTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      setState(() => _showBackgroundResumeBanner = false);
    });
  }

  Future<void> _handleStop(RecordingSessionNotifier notifier) async {
    unawaited(HapticFeedback.heavyImpact());
    final result = await notifier.stopRecording();
    if (!mounted) return;
    if (result != null) {
      noticeReducedQuality(context, result);
      widget.onRecordingComplete(result);
    }
  }

  Future<void> _handleDiscard(RecordingSessionNotifier notifier) async {
    final onWeb = ref.read(isWebPlatformProvider);
    final l10n = AppLocalizations.of(context);
    final notice = quickNoticeOf(context);
    final router = GoRouter.of(context);
    final reporter = ref.read(errorReporterProvider);
    final navigator = Navigator.of(context, rootNavigator: true);
    final kept = keptForLater(
      ref,
      show: () => unawaited(ParaSalvarSheet.show(navigator.context)),
    );
    final trashed = await notifier.discardRecording();
    void undo(
      String sessionId,
      Future<bool> Function(String) giveBack, [
      KeptForLater? kept,
    ]) => unawaited(
      undoDiscard(
        notice: notice,
        l10n: l10n,
        reporter: reporter,
        sessionIds: [sessionId],
        giveBack: giveBack,
        kept: kept,
      ),
    );
    if (trashed case (:final sessionId, newPart: true)) {
      notice.show(
        l10n.recording_newPartDiscarded,
        sign: Sign.trash,
        action: QuickNoticeAction.undo(
          () => undo(sessionId, notifier.giveBackNewPart),
        ),
      );
    } else if (trashed case (:final sessionId, newPart: false)) {
      var givenBack = false;
      Future<bool> giveBack(String id) async {
        givenBack = true;
        final back = await notifier.giveBackDiscarded(id);
        if (back.keptForLater) {
          notice.show(l10n.recording_notSavedKept);
          return true;
        }
        final result = back.form;
        if (result == null) return false;
        if (onWeb) {
          router.go('/record', extra: result);
        } else {
          unawaited(router.push('/record', extra: result));
        }
        return true;
      }

      notice.show(
        l10n.saveForm_discarded,
        sign: Sign.trash,
        action: QuickNoticeAction.undo(() => undo(sessionId, giveBack, kept)),
        onGone: onWeb
            ? () {
                if (!givenBack) unawaited(notifier.forgetDiscarded(sessionId));
              }
            : null,
      );
    }
    if (!mounted) return;
    popOrGo(context, '/home');
  }

  Future<void> _handleRecordTap(
    RecordingSessionNotifier notifier,
    RecordingState recState, {
    bool fromDisc = true,
  }) async {
    _opening = false;
    if (recState.isRecording || recState.isPaused) return;
    if (_phase != _Phase.idle) return;
    setState(() => _phase = _Phase.checking);
    _countFromDisc = fromDisc;
    _leftDuringCheck = false;
    var count = false;
    try {
      count = await _canCount(notifier);
    } finally {
      if (mounted) {
        final left = count && _leftDuringCheck;
        setState(() => _phase = count && !left ? _Phase.counting : _Phase.idle);
        if (left) _goBack();
      }
    }
  }

  Future<bool> _canCount(RecordingSessionNotifier notifier) async {
    final check = await notifier.checkStorageBeforeStart();
    if (!mounted) return false;

    if (check.severity == PreStartSeverity.refuse) {
      await _showRefuseDialog();
      return false;
    }

    if (check.severity == PreStartSeverity.warn) {
      final proceed = await _showWarnDialog(check.estimatedSeconds);
      if (!mounted || proceed != true) return false;
      _leftDuringCheck = false;
    }

    if (await notifier.askBeforeStart()) return true;
    if (!mounted) return false;
    if (notifier.isMicrophoneBlocked()) {
      await context.push<void>('/microphone-blocked');
      _leftDuringCheck = false;
      return mounted && await ref.read(microphoneAllowedProvider)();
    }
    if (ref.read(recordingSessionNotifierProvider).browserCannotKeepAudio) {
      await _showCannotKeepNotice();
    }
    return false;
  }

  Future<bool> _record() async {
    if (_phase != _Phase.counting || !_stillWanted()) return false;
    final notifier = ref.read(recordingSessionNotifierProvider.notifier);
    setState(() => _phase = _Phase.leaving);
    unawaited(HapticFeedback.mediumImpact());
    final started = await notifier.startRecording(
      widget.genreId,
      widget.subcategoryId,
      stillWanted: _stillWanted,
    );
    _openBlockedScreenIfRefused(notifier);
    return started;
  }

  void _cancelCount() {
    if (_phase != _Phase.counting) return;
    setState(() => _phase = _Phase.idle);
    _goBack();
  }

  void _goBack() {
    if (_countFromDisc) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(ref.read(recordOriginProvider) ?? '/home');
    }
  }

  bool _stillWanted() =>
      mounted &&
      TickerMode.getValuesNotifier(context).value.enabled &&
      ModalRoute.of(context)?.isActive != false;

  Future<void> _showCannotKeepNotice() {
    final l10n = AppLocalizations.of(context);
    return showAppQuestion<void>(
      context: context,
      title: l10n.recording_browserCannotKeepTitle,
      message: l10n.recording_browserCannotKeepBody,
      actionsBuilder: (ctx) => [
        AppButton(
          label: l10n.common_close,
          size: HandCutButtonSize.small,
          onPressed: () => Navigator.of(ctx).pop(),
        ),
      ],
    );
  }

  Future<void> _handleResume(RecordingSessionNotifier notifier) async {
    await notifier.resumeRecording();
    _openBlockedScreenIfRefused(notifier);
  }

  void _openBlockedScreenIfRefused(RecordingSessionNotifier notifier) {
    if (mounted && notifier.isMicrophoneBlocked()) {
      unawaited(context.push('/microphone-blocked'));
    }
  }

  Future<void> _showRefuseDialog() async {
    final l10n = AppLocalizations.of(context);
    final freeSpace = await showAppQuestion<bool>(
      context: context,
      title: l10n.recording_storageRefuseTitle,
      message: l10n.recording_storageRefuseBody,
      actionsBuilder: (ctx) => [
        _notNowButton(ctx, l10n),
        AppButton(
          label: l10n.recording_storageFree,
          size: HandCutButtonSize.small,
          onPressed: () => Navigator.of(ctx).pop(true),
        ),
      ],
    );
    if (freeSpace == true && mounted) {
      unawaited(openScreen(context, ref, '/profile'));
    }
  }

  Future<bool?> _showWarnDialog(int estimatedSeconds) {
    final l10n = AppLocalizations.of(context);
    return showAppQuestion<bool>(
      context: context,
      title: l10n.recording_storageLowWarnTitle,
      message: l10n.recording_storageLowWarnBody(
        (estimatedSeconds / 60).floor(),
      ),
      actionsBuilder: (ctx) => [
        _notNowButton(ctx, l10n),
        AppButton(
          label: l10n.recording_storageRecord,
          sign: Sign.mic,
          size: HandCutButtonSize.small,
          onPressed: () => Navigator.of(ctx).pop(true),
        ),
      ],
    );
  }

  Widget _notNowButton(BuildContext ctx, AppLocalizations l10n) => AppButton(
    label: l10n.recording_storageNotNow,
    tone: HandCutButtonTone.quiet,
    size: HandCutButtonSize.small,
    onPressed: () => Navigator.of(ctx).pop(false),
  );

  Future<void> _handleCancelPendingResume(
    RecordingSessionNotifier notifier,
  ) async {
    unawaited(HapticFeedback.selectionClick());
    await notifier.cancelPendingResume();
  }

  void _recordAgain(RecordingSessionNotifier notifier) {
    notifier.dismissFinalizationError();
    if (!ref.read(isWebPlatformProvider)) return;
    _startOnce();
  }

  void _onAutoStopped(RecordingState? prev, RecordingState next) {
    final result = next.autoStoppedResult;
    if (result == null) return;
    if (prev?.autoStoppedResult == result) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(recordingSessionNotifierProvider.notifier).acknowledgeAutoStop();
      noticeReducedQuality(context, result);
      widget.onRecordingComplete(result);
    });
  }

  @override
  Widget build(BuildContext context) {
    final background = AppColors.of(context).background;
    final covering =
        (_opening || _phase != _Phase.idle) &&
        TickerMode.valuesOf(context).enabled;
    if (covering != _covering) {
      _covering = covering;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _cover.state = covering;
      });
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        _buildScreen(context),
        if (_opening || _phase == _Phase.checking)
          ColoredBox(color: background)
        else if (_phase != _Phase.idle)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _cancelCount,
            child: RecordingCountdown(
              onStart: _record,
              onGone: () => setState(() => _phase = _Phase.idle),
            ),
          ),
      ],
    );
  }

  Widget _buildScreen(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final recState = ref.watch(recordingSessionNotifierProvider);
    final notifier = ref.read(recordingSessionNotifierProvider.notifier);

    ref.listen<RecordingState>(
      recordingSessionNotifierProvider,
      _onAutoStopped,
    );

    final isFinalizing = recState.isFinalizing;
    final hasError = recState.hasFinalizationError;
    final isFinalizingOrError = isFinalizing || hasError;
    final isReady =
        !recState.isRecording && !recState.isPaused && !isFinalizingOrError;
    final showsLive = recState.isRecording || isFinalizing;

    final nothingBeneath = !Navigator.of(context).canPop();
    final wide =
        ref.watch(isWebPlatformProvider) &&
        MediaQuery.sizeOf(context).width >= AppShell.wideBreakpoint;

    return PopScope<Object?>(
      canPop:
          !isFinalizingOrError &&
          !nothingBeneath &&
          !(_phase == _Phase.counting && _countFromDisc),
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || isFinalizingOrError) return;
        if (_phase == _Phase.counting) return _cancelCount();
        context.go('/home');
      },
      child: SizedBox.expand(
        child: ColoredBox(
          color: colors.background,
          child: SafeArea(
            child: hasError || recState.microphoneRefused
                ? _buildNotice(notifier, recState)
                : showsLive && wide
                ? _buildWideLive(colors, notifier, recState, l10n)
                : showsLive
                ? _buildLive(colors, notifier, recState, l10n)
                : Column(
                    children: [
                      if (isReady && !wide)
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(
                              SpacingScale.s16,
                              6,
                              SpacingScale.s16,
                              0,
                            ),
                            child: AppButton(
                              label: l10n.recording_minimize,
                              sign: Sign.next,
                              signTurns: 0.25,
                              tone: HandCutButtonTone.quiet,
                              size: HandCutButtonSize.small,
                              onPressed: () => popOrGo(context, '/home'),
                            ),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.only(top: SpacingScale.s24),
                        child: SizedBox(
                          width: double.infinity,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.center,
                            child: RecordingClock(
                              elapsed: recState.elapsed,
                              paused: recState.isPaused,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: _buildReadyContent(colors, notifier, recState),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildNotice(
    RecordingSessionNotifier notifier,
    RecordingState recState,
  ) {
    final l10n = AppLocalizations.of(context);
    final kind = recState.finalizationErrorKind;
    final card = kind == null
        ? RecordingNotice(
            sign: Sign.micOff,
            text: l10n.recording_micRefusedWeb,
            hint: l10n.recording_micRefusedWebHint,
            actionLabel: l10n.common_retry,
            actionSign: Sign.again,
            onAction: () => _handleRecordTap(notifier, recState),
          )
        : FinalizingOverlay(
            errorKind: kind,
            onDiscard: () => _recordAgain(notifier),
            onSeeKept: () {
              notifier.dismissFinalizationError();
              unawaited(ParaSalvarSheet.show(context));
            },
          );
    final narrowWeb =
        ref.watch(isWebPlatformProvider) &&
        MediaQuery.sizeOf(context).width < AppShell.wideBreakpoint;
    if (!narrowWeb) return card;
    return Column(
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(SpacingScale.s16, 6, 0, 0),
            child: RoundButton.sign(
              sign: Sign.plus,
              size: RoundButtonSize.small,
              turns: 0.125,
              tone: RoundButtonTone.resting,
              semanticLabel: l10n.common_close,
              onPressed: () {
                notifier
                  ..dismissFinalizationError()
                  ..forgetMicrophoneRefusal();
                context.go('/home');
              },
            ),
          ),
        ),
        Expanded(child: card),
      ],
    );
  }

  Widget _buildReadyContent(
    AppColorSet colors,
    RecordingSessionNotifier notifier,
    RecordingState recState,
  ) {
    return Column(
      children: [
        Expanded(
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: _buildRecordButtonWithRings(
                colors,
                () => _handleRecordTap(notifier, recState),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(
            top: SpacingScale.s8,
            bottom: SpacingScale.s24,
          ),
          child: Text(
            AppLocalizations.of(context).recording_tapToRecord,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: colors.secondary),
          ),
        ),
      ],
    );
  }

  Widget _buildRecordButtonWithRings(AppColorSet colors, VoidCallback onTap) {
    return SizedBox(
      width: 220,
      height: 220,
      child: Stack(
        alignment: Alignment.center,
        children: [
          _buildRing(200, 44, colors.border.withValues(alpha: 0.12)),
          _buildRing(160, 36, colors.border.withValues(alpha: 0.22)),
          _buildRing(120, 28, colors.border.withValues(alpha: 0.38)),
          RecordButton(
            state: RecordButtonState.ready,
            calling: true,
            onTap: onTap,
          ),
        ],
      ),
    );
  }

  Widget _buildRing(double size, double radius, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: color, width: 1.5),
      ),
    );
  }

  Widget _buildLive(
    AppColorSet colors,
    RecordingSessionNotifier notifier,
    RecordingState recState,
    AppLocalizations l10n,
  ) {
    final saving = recState.isFinalizing;
    final paused = recState.isPaused;
    final still = paused || saving;
    final resumed = recState.isPendingResume || recState.wasResumedSession;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        SpacingScale.s16,
        6,
        SpacingScale.s16,
        SpacingScale.s24,
      ),
      child: Column(
        spacing: 18,
        children: [
          Column(
            spacing: 4,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ?_storageBanner(recState, l10n),
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: saving
                    ? null
                    : Row(
                        children: [
                          Semantics(
                            button: true,
                            label: l10n.recording_minimizeSpoken,
                            excludeSemantics: true,
                            onTap: () => popOrGo(context, '/home'),
                            child: AppButton(
                              label: l10n.recording_minimize,
                              sign: Sign.next,
                              signTurns: 0.25,
                              tone: HandCutButtonTone.quiet,
                              size: HandCutButtonSize.small,
                              onPressed: () => popOrGo(context, '/home'),
                            ),
                          ),
                          if (resumed) ...[
                            const Spacer(),
                            _BackToListButton(
                              label: l10n.recovery_backToList,
                              onTap: () => _handleCancelPendingResume(notifier),
                            ),
                          ],
                        ],
                      ),
              ),
            ],
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 22,
                    children: [
                      if (_showBackgroundResumeBanner)
                        StatusBanner(
                          sign: Sign.info,
                          text: l10n.recording_continuedInBackground,
                          margin: EdgeInsets.zero,
                        ),
                      if (saving)
                        const _SavingWord()
                      else
                        _StateWord(paused: paused),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: RecordingClock(
                          elapsed: recState.elapsed,
                          paused: still,
                          height: 104,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 18),
                        child: ScrollingWaveform(
                          amplitudeStream: recState.amplitudeStream,
                          isPaused: still,
                          color: saving ? colors.secondary : null,
                          height: 72,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (saving)
            const _SavingFoot()
          else
            Padding(
              padding: const EdgeInsets.only(bottom: 28),
              child: _controls(colors, notifier, l10n, paused: paused, gap: 26),
            ),
        ],
      ),
    );
  }

  Widget _buildWideLive(
    AppColorSet colors,
    RecordingSessionNotifier notifier,
    RecordingState recState,
    AppLocalizations l10n,
  ) {
    final saving = recState.isFinalizing;
    final paused = recState.isPaused;
    final still = paused || saving;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(36, 36, 28, 56),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 22,
              children: [
                ?_storageBanner(recState, l10n),
                if (saving) const _SavingWord() else _StateWord(paused: paused),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: RecordingClock(
                    elapsed: recState.elapsed,
                    paused: still,
                    height: 128,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 18, bottom: 30),
                  child: ScrollingWaveform(
                    amplitudeStream: recState.amplitudeStream,
                    isPaused: still,
                    color: saving ? colors.secondary : null,
                    height: 80,
                  ),
                ),
                if (saving)
                  const _SavingFoot()
                else ...[
                  _controls(colors, notifier, l10n, paused: paused, gap: 30),
                  Text(
                    l10n.recording_menuKeepsRecording,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 15,
                      color: colors.secondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget? _storageBanner(RecordingState recState, AppLocalizations l10n) =>
      recState.storageBand.severity == StorageBannerSeverity.critical
      ? StatusBanner(
          sign: Sign.device,
          tone: StatusBannerTone.attention,
          title: l10n.recording_storageBandTitle,
          text: l10n.recording_storageBandBody(
            recState.storageBand.minutesLeft,
          ),
          margin: EdgeInsets.zero,
        )
      : null;

  Widget _controls(
    AppColorSet colors,
    RecordingSessionNotifier notifier,
    AppLocalizations l10n, {
    required bool paused,
    required double gap,
  }) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: gap,
      children: [
        ControlButton(
          sign: paused ? Sign.mic : Sign.pause,
          signColor: paused ? colors.mic : null,
          label: paused ? l10n.recording_resume : l10n.recording_pause,
          semanticLabel: paused ? l10n.recording_resumeSpoken : null,
          onTap: () =>
              paused ? _handleResume(notifier) : notifier.pauseRecording(),
        ),
        ControlButton.stop(
          label: l10n.recording_stop,
          semanticLabel: l10n.recording_stop,
          sounding: !paused,
          onTap: () => _handleStop(notifier),
        ),
        ControlButton(
          sign: Sign.trash,
          label: l10n.recording_discard,
          onTap: () => _handleDiscard(notifier),
        ),
      ],
    ),
  );
}

class _BackToListButton extends StatelessWidget {
  const _BackToListButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(RadiusScale.r20),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SpacingScale.s12,
            vertical: SpacingScale.s8,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              BrushSign(Sign.back, size: 14, color: colors.secondary),
              const SizedBox(width: SpacingScale.s8),
              Text(
                label,
                style: TextStyle(
                  color: colors.secondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SavingWord extends StatelessWidget {
  const _SavingWord();

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Text(
      AppLocalizations.of(context).recording_savingRecording,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        color: AppColors.of(context).foreground,
        fontSize: 17,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

class _SavingFoot extends StatelessWidget {
  const _SavingFoot();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        spacing: 18,
        children: [
          Column(
            spacing: 14,
            children: [
              const AppDisc(
                size: DiscSize.huge,
                tone: DiscTone.working,
                child: BrushSign(Sign.up),
              ),
              ExcludeSemantics(
                child: Text(
                  l10n.recording_savingRecording,
                  style: text.labelSmall?.copyWith(
                    fontSize: 13,
                    color: colors.secondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280),
            child: Text(
              l10n.recording_dontCloseSaveNext,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(
                fontSize: 15,
                color: colors.secondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StateWord extends StatelessWidget {
  const _StateWord({required this.paused});

  final bool paused;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final color = paused ? colors.secondary : colors.foreground;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 9,
      children: [
        Container(
          width: 11,
          height: 11,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: paused ? null : colors.mic,
            border: paused ? Border.all(color: color, width: 2) : null,
          ),
        ),
        Text(
          paused ? l10n.recording_paused : l10n.recording_recording,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: color,
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
