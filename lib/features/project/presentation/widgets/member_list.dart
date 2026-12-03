// ignore_for_file: only_kit_pieces
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/auth/auth_notifier.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_rule.dart';
import '../../../../shared/widgets/app_tile.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../auth/data/providers/role_provider.dart';
import '../../domain/entities/project_member.dart';
import '../../presentation/notifiers/member_notifier.dart';
import 'member_tile.dart';

class MemberList extends ConsumerWidget {
  const MemberList({
    super.key,
    required this.projectId,
    required this.canManage,
    required this.onInvite,
    required this.onRemove,
  });

  final String projectId;
  final bool canManage;
  final VoidCallback onInvite;
  final void Function(ProjectMember member) onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        SectionHeader(
          title: l10n.projectSettings_team,
          trailing: canManage
              ? AppButton(
                  label: l10n.common_invite,
                  sign: Sign.personPlus,
                  tone: HandCutButtonTone.quiet,
                  size: HandCutButtonSize.small,
                  onPressed: onInvite,
                )
              : null,
        ),
        _card(context, ref),
      ],
    );
  }

  Widget _card(BuildContext context, WidgetRef ref) {
    final memberState = ref.watch(memberNotifierProvider);
    final me = ref.watch(authNotifierProvider.select((s) => s.currentUser?.id));
    final platformAdmin = ref.watch(isPlatformAdminProvider);
    final members = memberState.members;

    if (memberState.isLoading && members.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(SpacingScale.s24),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    if (members.every((m) => m.userId == me)) {
      return AppTile(
        padding: const EdgeInsets.all(18),
        child: Text(
          AppLocalizations.of(context).projectSettings_teamEmpty,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.of(context).secondary,
          ),
        ),
      );
    }

    return AppTile(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, member) in members.indexed) ...[
            if (i > 0) const AppRule(),
            MemberTile(
              member: member,
              isSelf: member.userId == me,
              onRemove:
                  canManage &&
                      member.userId != me &&
                      (platformAdmin || member.managerMayTakeOut)
                  ? () => onRemove(member)
                  : null,
            ),
          ],
        ],
      ),
    );
  }
}
