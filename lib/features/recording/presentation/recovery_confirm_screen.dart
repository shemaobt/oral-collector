import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/content_l10n.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../shared/widgets/screen_header.dart';
import '../../genre/presentation/notifiers/genre_notifier.dart';
import 'notifiers/interrupted_sessions_notifier.dart';
import 'notifiers/recording_session_notifier.dart';
import 'save_recording/save_recording_form.dart';
import 'widgets/confirmation_step.dart';

/// Hosts the [ConfirmationStep] for a crash-recovered recording. The audio is
/// already finalized on disk but the session is still `crashed`: saving here
/// marks it recovered (and materializes the recording), discarding marks it
/// discarded, and leaving without deciding keeps it in the recovery banner —
/// the segments are preserved, so nothing is lost.
class RecoveryConfirmScreen extends ConsumerWidget {
  const RecoveryConfirmScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(pendingRecoveryProvider);
    final l10n = AppLocalizations.of(context);

    // Nothing pending (e.g. a refresh/deep-link straight to this route): there
    // is nothing to confirm, so bounce home.
    if (pending == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go('/home');
      });
      return const SizedBox.shrink();
    }

    void clearPending() =>
        ref.read(pendingRecoveryProvider.notifier).state = null;

    final router = GoRouter.of(context);
    void leave() {
      clearPending();
      context.go('/home');
    }

    if (!ref.watch(isWebPlatformProvider)) {
      return Scaffold(
        body: SaveRecordingForm(
          target: pending.result,
          onSaved: leave,
          onLater: leave,
          onDiscarded: leave,
          onGivenBack: () => router.go('/recovery-confirm'),
        ),
      );
    }

    final notifier = ref.read(interruptedSessionsNotifierProvider.notifier);
    final genreState = ref.watch(genreNotifierProvider);
    final genre = genreState.genres
        .where((g) => g.id == pending.genreId)
        .firstOrNull;
    final subcategory = genre?.subcategories
        .where((s) => s.id == pending.subcategoryId)
        .firstOrNull;

    return Scaffold(
      appBar: ScreenHeader(title: l10n.recording_saveRecording),
      body: ConfirmationStep(
        result: pending.result,
        genreId: pending.genreId,
        subcategoryId: pending.subcategoryId,
        registerId: null,
        genreName: genre != null
            ? localizedGenreName(l10n, genre.name, id: genre.id)
            : null,
        subcategoryName: subcategory != null
            ? localizedSubcategoryName(
                l10n,
                subcategory.name,
                id: subcategory.id,
              )
            : null,
        registerName: null,
        showReRecord: false,
        onReRecord: () {},
        onSaved: () {
          notifier.confirmRecovery(
            pending.sessionId,
            keepPath: pending.result.filePath,
            durationSeconds: pending.result.durationSeconds,
          );
          clearPending();
          context.go('/recordings');
        },
        // The session is already the banner's; parking it again is a no-op
        // beyond leaving the screen, and the segments stay untouched.
        onKeepForLater: () {
          clearPending();
          context.go('/home');
        },
        onDiscard: () {
          // ConfirmationStep already deleted the finalized file; discard() just
          // clears the kept segments and marks the session discarded.
          notifier.discard(pending.sessionId);
          clearPending();
          context.go('/home');
        },
      ),
    );
  }
}
