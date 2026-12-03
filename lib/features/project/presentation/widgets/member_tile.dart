import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_word_button.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../../domain/entities/project_member.dart';

class MemberTile extends StatelessWidget {
  const MemberTile({
    super.key,
    required this.member,
    this.isSelf = false,
    this.onRemove,
  });

  final ProjectMember member;
  final bool isSelf;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    final given = member.displayName?.trim() ?? '';
    final name = given.isEmpty ? member.email : given;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 64),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: SpacingScale.s8),
        child: Row(
          spacing: 14,
          children: [
            UserAvatar(
              radius: 22,
              displayName: given.isEmpty ? null : given,
              email: member.email,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                spacing: 1,
                children: [
                  Text(
                    isSelf ? l10n.projectSettings_memberYou(name) : name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodyLarge?.copyWith(fontSize: 17, height: 1.25),
                  ),
                  if (given.isNotEmpty)
                    Text(
                      member.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(
                        fontSize: 13,
                        color: AppColors.of(context).secondary,
                      ),
                    ),
                ],
              ),
            ),
            if (onRemove != null)
              AppWordButton(
                label: l10n.projectSettings_takeOut,
                semanticLabel: l10n.projectSettings_takeOutLabel(name),
                small: true,
                padding: const EdgeInsetsDirectional.only(
                  start: SpacingScale.s12,
                  end: SpacingScale.s4,
                ),
                onPressed: onRemove,
              ),
          ],
        ),
      ),
    );
  }
}
