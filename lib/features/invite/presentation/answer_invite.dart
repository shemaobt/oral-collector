import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../shared/widgets/error_notice.dart';
import '../../../shared/widgets/quick_notice.dart';
import '../../project/presentation/notifiers/project_notifier.dart';
import '../domain/entities/invite.dart';
import 'notifiers/invite_notifier.dart';

Future<bool> acceptInvite(
  BuildContext context,
  WidgetRef ref,
  Invite invite,
) async {
  final l10n = AppLocalizations.of(context);
  final notifier = ref.read(inviteNotifierProvider.notifier);
  final accepted = await notifier.acceptInvite(invite.id);
  if (!context.mounted) return accepted;
  if (accepted) {
    unawaited(ref.read(projectNotifierProvider.notifier).fetchProjects());
    showQuickNotice(context, l10n.profile_joinedSuccess(invite.projectName));
  } else {
    final err = ref.read(inviteNotifierProvider).error;
    showErrorNotice(context, err ?? l10n.profile_inviteAcceptFailed);
  }
  return accepted;
}

Future<bool> declineInvite(
  BuildContext context,
  WidgetRef ref,
  Invite invite,
) async {
  final l10n = AppLocalizations.of(context);
  final declined = await ref
      .read(inviteNotifierProvider.notifier)
      .declineInvite(invite.id);
  if (!context.mounted) return declined;
  if (declined) {
    showQuickNotice(context, l10n.profile_inviteDeclined);
  } else {
    final err = ref.read(inviteNotifierProvider).error;
    showErrorNotice(context, err ?? l10n.profile_inviteDeclineFailed);
  }
  return declined;
}
