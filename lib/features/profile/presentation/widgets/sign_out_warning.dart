import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/auth/auth_notifier.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_question.dart';
import '../../../recording/data/providers.dart';
import '../../../recording/data/services/recovery_coordinator.dart';
import '../../../recording/presentation/widgets/finish_recording_first.dart';

final _signingOutProvider = StateProvider<bool>((_) => false);

String pendingOnDeviceMessage(
  AppLocalizations l10n, {
  required int unsent,
  required int unsaved,
}) {
  if (unsaved == 0) return l10n.profile_leavePendingUnsent(unsent);
  if (unsent == 0) return l10n.profile_leavePendingUnsaved(unsaved);
  return l10n.profile_leavePendingBoth(unsent, unsaved);
}

Future<void> signOut(BuildContext context, WidgetRef ref) async {
  if (refusedWhileRecording(context, ref)) return;
  final signingOut = ref.read(_signingOutProvider.notifier);
  if (signingOut.state) return;
  signingOut.state = true;
  try {
    if (!await _leavesWhatIsKept(context, ref)) return;
    await ref.read(authNotifierProvider.notifier).logout();
    if (!context.mounted) return;
    context.go('/login');
  } finally {
    signingOut.state = false;
  }
}

Future<bool> _leavesWhatIsKept(BuildContext context, WidgetRef ref) async {
  final userId = ref.read(authNotifierProvider).currentUser?.id;
  if (userId == null) return true;
  final unsent = await ref
      .read(localRecordingRepositoryProvider)
      .countUnsentOf(userId);
  if (!context.mounted) return false;
  final unsaved = ref.read(interruptedSessionsProvider).length;
  if (unsent + unsaved == 0) return true;
  return _confirm(context, unsent: unsent, unsaved: unsaved);
}

Future<bool> _confirm(
  BuildContext context, {
  required int unsent,
  required int unsaved,
}) async {
  final l10n = AppLocalizations.of(context);
  final leave = await showAppQuestion<bool>(
    context: context,
    title: l10n.profile_leavePendingTitle,
    message: pendingOnDeviceMessage(l10n, unsent: unsent, unsaved: unsaved),
    actionsBuilder: (ctx) => [
      AppButton(
        label: l10n.common_cancel,
        tone: HandCutButtonTone.quietOnCard,
        size: HandCutButtonSize.small,
        onPressed: () => Navigator.of(ctx).pop(false),
      ),
      AppButton(
        label: l10n.profile_leaveAnyway,
        tone: HandCutButtonTone.danger,
        size: HandCutButtonSize.small,
        onPressed: () => Navigator.of(ctx).pop(true),
      ),
    ],
  );
  return leave ?? false;
}
