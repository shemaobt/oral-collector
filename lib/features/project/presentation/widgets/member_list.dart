// ignore_for_file: only_kit_pieces
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/auth/auth_notifier.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/app_rule.dart';
import '../../../../shared/widgets/app_tile.dart';
import '../../domain/entities/project_member.dart';
import '../../presentation/notifiers/member_notifier.dart';
import 'member_tile.dart';

class MemberList extends ConsumerWidget {
  const MemberList({super.key, required this.projectId, this.onRemove});

  final String projectId;
  final void Function(ProjectMember member)? onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final memberState = ref.watch(memberNotifierProvider);
    final me = ref.watch(authNotifierProvider.select((s) => s.currentUser?.id));

    if (memberState.isLoading && memberState.members.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(SpacingScale.s24),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    if (memberState.members.isEmpty) {
      final l10n = AppLocalizations.of(context);
      return Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(RadiusScale.r16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(SpacingScale.s24),
          child: Center(child: Text(l10n.projectSettings_noMembers)),
        ),
      );
    }

    return AppTile(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, member) in memberState.members.indexed) ...[
            if (i > 0) const AppRule(),
            MemberTile(
              member: member,
              isSelf: member.userId == me,
              onRemove: onRemove != null && member.userId != me
                  ? () => onRemove!(member)
                  : null,
            ),
          ],
        ],
      ),
    );
  }
}
