import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../auth/data/providers/role_provider.dart';
import '../../../invite/presentation/notifiers/invite_notifier.dart';

class NoProjectHome extends ConsumerWidget {
  const NoProjectHome({super.key, required this.onNewProject});

  final VoidCallback onNewProject;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final invited = ref.watch(inviteNotifierProvider).pendingCount > 0;
    final creates = !invited && ref.watch(canCreateProjectProvider);

    return EmptyState.sign(
      sign: Sign.folder,
      title: l10n.home_noProject,
      description: invited
          ? l10n.home_noProjectAcceptInvite
          : creates
          ? l10n.home_noProjectCreateOrAsk
          : l10n.home_noProjectAskInvite,
      action: creates
          ? AppButton(
              label: l10n.project_newProject,
              sign: Sign.plus,
              size: HandCutButtonSize.small,
              onPressed: onNewProject,
            )
          : null,
    );
  }
}
