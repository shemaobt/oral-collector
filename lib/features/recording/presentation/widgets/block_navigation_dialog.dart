// ignore_for_file: only_kit_pieces
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_question.dart';
import '../notifiers/recording_session_notifier.dart';

Future<bool> showBlockNavigationDialog(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final result = await showAppQuestion<bool>(
    context: context,
    isDismissible: false,
    title: l10n.recording_blockNavTitle,
    message: l10n.recording_blockNavMessage,
    actionsBuilder: (ctx) => [
      TextButton(
        onPressed: () => Navigator.of(ctx).pop(false),
        child: Text(l10n.common_cancel),
      ),
      TextButton(
        onPressed: () => Navigator.of(ctx).pop(true),
        style: TextButton.styleFrom(
          foregroundColor: Theme.of(ctx).colorScheme.error,
        ),
        child: Text(l10n.recording_blockNavDiscardAndLeave),
      ),
    ],
  );
  return result ?? false;
}

Future<bool> confirmRecordingNavigationFromTab(
  BuildContext context,
  WidgetRef ref,
) async {
  final inProgress = ref.read(
    recordingSessionNotifierProvider.select((s) => s.isInProgress),
  );
  if (!inProgress) return true;
  final confirmed = await showBlockNavigationDialog(context);
  if (!confirmed) return false;
  await ref.read(recordingSessionNotifierProvider.notifier).discardRecording();
  return true;
}
