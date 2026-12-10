import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_disc.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/pressable.dart';
import '../../../../shared/widgets/progress_beads.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../../../auth/domain/entities/user.dart';

const double _photo = 88;
const double _adminSign = 14;

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.user,
    required this.uploadShare,
    required this.colors,
    required this.theme,
    required this.onPickAvatar,
    required this.onEditName,
    this.administers = false,
  });

  final User? user;
  final int? uploadShare;
  final AppColorSet colors;
  final ThemeData theme;
  final VoidCallback onPickAvatar;
  final VoidCallback onEditName;
  final bool administers;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = user?.displayName;
    final share = uploadShare;
    final pick = share == null ? onPickAvatar : null;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(4, 4, 4, 0),
      child: Row(
        spacing: SpacingScale.s16,
        children: [
          Semantics(
            label: l10n.profile_changePhoto,
            button: true,
            excludeSemantics: true,
            onTap: pick,
            child: Pressable(
              onTap: pick,
              child: SizedBox(
                width: _photo + 4,
                height: _photo + 2,
                child: Stack(
                  children: [
                    PositionedDirectional(
                      start: 0,
                      top: 0,
                      child: UserAvatar(
                        radius: _photo / 2,
                        avatarUrl: user?.avatarUrl,
                        displayName: name,
                        email: user?.email,
                        printed: true,
                      ),
                    ),
                    if (share == null)
                      const PositionedDirectional(
                        end: 0,
                        bottom: 0,
                        child: AppDisc(
                          size: DiscSize.small,
                          tone: DiscTone.action,
                          child: BrushSign(Sign.camera),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: SpacingScale.s4,
              children: [
                Text(
                  name ?? l10n.profile_setYourName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.innerTitle(
                    name != null ? colors.foreground : colors.secondary,
                  ),
                ),
                if (user?.email != null)
                  Text(
                    user!.email,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.secondary,
                    ),
                  ),
                if (administers)
                  Row(
                    spacing: 6,
                    children: [
                      BrushSign(
                        Sign.shield,
                        size: _adminSign,
                        color: colors.secondary,
                      ),
                      Flexible(
                        child: Text(
                          l10n.profile_adminBadge,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontSize: 13,
                            color: colors.secondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                if (share != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 6,
                    children: [
                      ProgressBeads(percent: share),
                      Text(
                        l10n.profile_uploadingPhoto,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 13,
                          color: colors.secondary,
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: SpacingScale.s4),
                AppButton(
                  label: l10n.profile_edit,
                  sign: Sign.pencil,
                  tone: HandCutButtonTone.quiet,
                  size: HandCutButtonSize.small,
                  onPressed: onEditName,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
