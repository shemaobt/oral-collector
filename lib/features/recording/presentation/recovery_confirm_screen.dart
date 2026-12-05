import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'notifiers/interrupted_sessions_notifier.dart';
import 'save_recording/save_recording_form.dart';

class RecoveryConfirmScreen extends ConsumerWidget {
  const RecoveryConfirmScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(pendingRecoveryProvider);

    if (pending == null) return const SizedBox.shrink();

    final router = GoRouter.of(context);
    void leave() {
      ref.read(pendingRecoveryProvider.notifier).state = null;
      context.go('/home');
    }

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
}
