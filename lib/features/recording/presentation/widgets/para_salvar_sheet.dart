import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart' show Theme;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/observability/error_reporter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_question.dart';
import '../../../../shared/widgets/app_sheet.dart';
import '../../../../shared/widgets/app_window.dart';
import '../../../../shared/widgets/app_word_button.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/error_notice.dart';
import '../../../../shared/widgets/leaving_row.dart';
import '../../../../shared/widgets/quick_notice.dart';
import '../../../../shared/widgets/round_button.dart';
import '../../../project/presentation/notifiers/project_notifier.dart';
import '../../data/services/recovery_coordinator.dart';
import '../notifiers/interrupted_sessions_notifier.dart';
import '../notifiers/recording_session_notifier.dart';
import '../notifiers/recording_session_state.dart';
import 'finish_recording_first.dart';
import 'para_salvar_row.dart';
import 'undo_discard.dart';

final _discardedLately = StateProvider<List<String>>((_) => const []);
const _discardedNotice = #paraSalvarDiscarded;

class ParaSalvarSheet extends ConsumerStatefulWidget {
  const ParaSalvarSheet({super.key, this.onSessionResumed});

  final VoidCallback? onSessionResumed;

  static Future<void> show(
    BuildContext context, {
    VoidCallback? onSessionResumed,
  }) => showAppSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    scrollable: false,
    builder: (_) => ParaSalvarSheet(onSessionResumed: onSessionResumed),
  );

  @override
  ConsumerState<ParaSalvarSheet> createState() => _ParaSalvarSheetState();
}

class _ParaSalvarSheetState extends ConsumerState<ParaSalvarSheet> {
  final _gone = <String>{};
  List<InterruptedSession> _shown = const [];

  InterruptedSessionsNotifier get _sessions =>
      ref.read(interruptedSessionsNotifierProvider.notifier);

  List<InterruptedSession> _merge(List<InterruptedSession> live) {
    final ids = {for (final s in live) s.sessionId};
    final leaving = [
      for (final s in _shown)
        if (_gone.contains(s.sessionId) && !ids.contains(s.sessionId)) s,
    ];
    return [...live, ...leaving]
      ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
  }

  Future<void> _resume(InterruptedSession session) async {
    final recording = ref.read(recordingSessionNotifierProvider.notifier);
    final ok = await recording.loadInterruptedSession(session.sessionId);
    if (!mounted) return;
    Navigator.of(context).pop();
    if (ok) widget.onSessionResumed?.call();
  }

  Future<void> _save(InterruptedSession session) async {
    final project = ref.read(keptProjectProvider(session.projectId));
    if (project != null && refusedWhileRecording(context, ref)) return;
    final RecordingResult? result;
    try {
      result = await _sessions.save(session.sessionId);
    } on SaveFailed catch (failed) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      showQuickNotice(
        context,
        failed.noSpace
            ? l10n.paraSalvar_noSpace
            : l10n.projectSettings_saveFailed,
        tone: QuickNoticeTone.failed,
      );
      return;
    }
    if (!mounted || result == null || _gone.contains(session.sessionId)) {
      return;
    }
    if (project != null) {
      try {
        await ref
            .read(projectNotifierProvider.notifier)
            .setActiveProject(project);
      } on Exception catch (e, st) {
        ref.read(errorReporterProvider).reportError(e, st);
        if (mounted) showErrorNotice(context, e);
        return;
      }
      if (!mounted) return;
    }
    ref.read(pendingRecoveryProvider.notifier).state = PendingRecovery(
      result: result,
      sessionId: session.sessionId,
      genreId: session.genreId,
      subcategoryId: session.subcategoryId,
    );
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    router.go('/recovery-confirm');
  }

  Future<void> _discard(InterruptedSession session) async {
    final id = session.sessionId;
    final l10n = AppLocalizations.of(context);
    final sessions = _sessions;
    final notice = quickNoticeOf(context);
    final reporter = ref.read(errorReporterProvider);
    final kept = keptForLater(ref);
    final lately = ref.read(_discardedLately.notifier);
    setState(() => _gone.add(id));
    try {
      await sessions.putInTrash(id);
    } on FileSystemException catch (e) {
      if (!mounted) return;
      setState(() => _gone.remove(id));
      showErrorNotice(context, e);
      return;
    }
    final discarded = [...lately.state, id];
    lately.state = discarded;
    notice.show(
      l10n.paraSalvar_discarded(discarded.length),
      sign: Sign.trash,
      key: _discardedNotice,
      onGone: () {
        if (!identical(lately.state, discarded)) return;
        lately.state = const [];
        unawaited(sessions.letGo(discarded));
      },
      action: QuickNoticeAction.undo(() {
        lately.state = const [];
        unawaited(
          undoDiscard(
            notice: notice,
            l10n: l10n,
            reporter: reporter,
            sessionIds: discarded,
            kept: kept,
            giveBack: (id) async {
              try {
                return await sessions.giveBack(id);
              } finally {
                if (mounted) setState(() => _gone.remove(id));
              }
            },
          ),
        );
      }),
    );
  }

  Future<void> _discardAll(List<String> ids) async {
    final l10n = AppLocalizations.of(context);
    final sessions = _sessions;
    if (await _ask(
      l10n.paraSalvar_discardAllTitle(ids.length),
      l10n.paraSalvar_cannotUndo,
      ids.length == 1 ? l10n.recovery_discard : l10n.recovery_discardAll,
    )) {
      await sessions.discardAll(ids);
    }
  }

  Future<bool> _ask(String title, String message, String danger) async {
    final l10n = AppLocalizations.of(context);
    final yes = await showAppQuestion<bool>(
      context: context,
      title: title,
      message: message,
      actionsBuilder: (ctx) => [
        AppButton(
          label: l10n.recording_cancel,
          tone: HandCutButtonTone.quiet,
          size: HandCutButtonSize.small,
          onPressed: () => Navigator.of(ctx).pop(false),
        ),
        AppButton(
          label: danger,
          tone: HandCutButtonTone.danger,
          size: HandCutButtonSize.small,
          onPressed: () => Navigator.of(ctx).pop(true),
        ),
      ],
    );
    return yes ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final live = ref.watch(interruptedSessionsProvider);
    if (live.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      });
    }
    _shown = _merge(live);
    final newest = _shown
        .where((s) => !_gone.contains(s.sessionId))
        .firstOrNull
        ?.sessionId;
    final l10n = AppLocalizations.of(context);
    final window = AppWindow.contains(context);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: window
            ? EdgeInsets.zero
            : const EdgeInsets.fromLTRB(
                SpacingScale.s20,
                SpacingScale.s24,
                SpacingScale.s20,
                SpacingScale.s16,
              ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: window ? 14 : 0,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 52),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.paraSalvar_title,
                      style: Theme.of(context).textTheme.displayMedium
                          ?.copyWith(fontSize: window ? 30 : 32, height: 1.1),
                    ),
                  ),
                  RoundButton.sign(
                    sign: Sign.plus,
                    size: RoundButtonSize.small,
                    turns: 0.125,
                    tone: RoundButtonTone.onCard,
                    semanticLabel: l10n.common_close,
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Text(
              ref.watch(isWebPlatformProvider)
                  ? l10n.paraSalvar_sentenceWeb
                  : l10n.paraSalvar_sentence,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 15,
                color: AppColors.of(context).secondary,
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final session in _shown)
                  LeavingRow(
                    key: ValueKey(session.sessionId),
                    gone: _gone.contains(session.sessionId),
                    child: ParaSalvarRow(
                      session: session,
                      mostRecent: session.sessionId == newest,
                      divided: session != _shown.first,
                      onSave: () => _save(session),
                      onContinue: () => _resume(session),
                      onDiscard: () => _discard(session),
                    ),
                  ),
              ],
            ),
            if (!window) const SizedBox(height: 6),
            SizedBox(
              height: 48,
              child: AppWordButton(
                label: l10n.recovery_discardAll,
                sign: Sign.trash,
                onPressed: () => _discardAll([
                  for (final s in live)
                    if (!_gone.contains(s.sessionId)) s.sessionId,
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
