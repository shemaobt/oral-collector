// ignore_for_file: only_kit_pieces
import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_disc.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/pressable.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../../../auth/domain/entities/user.dart';

const double _photo = 88;
const double _overhangEnd = 4;
const double _overhangBottom = 2;

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.user,
    required this.isUploadingAvatar,
    required this.colors,
    required this.theme,
    required this.onPickAvatar,
    required this.onEditName,
  });

  final User? user;
  final bool isUploadingAvatar;
  final AppColorSet colors;
  final ThemeData theme;
  final VoidCallback onPickAvatar;
  final VoidCallback onEditName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = user?.displayName;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(4, 4, 4, 0),
      child: Row(
        spacing: SpacingScale.s16,
        children: [
          Semantics(
            label: l10n.profile_changePhoto,
            button: true,
            excludeSemantics: true,
            onTap: isUploadingAvatar ? null : onPickAvatar,
            child: Pressable(
              onTap: isUploadingAvatar ? null : onPickAvatar,
              child: SizedBox(
                width: _photo + _overhangEnd,
                height: _photo + _overhangBottom,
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
                      ),
                    ),
                    if (isUploadingAvatar)
                      PositionedDirectional(
                        start: 0,
                        top: 0,
                        child: Container(
                          width: _photo,
                          height: _photo,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.black.withValues(alpha: 0.5),
                          ),
                          child: const Center(
                            child: SizedBox(
                              width: SpacingScale.s28,
                              height: SpacingScale.s28,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: AppColors.white,
                              ),
                            ),
                          ),
                        ),
                      )
                    else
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
