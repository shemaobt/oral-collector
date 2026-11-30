import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/pressable.dart';
import '../../../../shared/widgets/user_avatar.dart';

class HomeTop extends StatelessWidget {
  const HomeTop({
    super.key,
    required this.projectName,
    required this.displayName,
    required this.email,
    required this.avatarUrl,
    required this.onSwitchProject,
    required this.onOpenProfile,
    this.standIn,
    this.showPerson = true,
  });

  final String? projectName;
  final String? displayName;
  final String? email;
  final String? avatarUrl;
  final VoidCallback onSwitchProject;
  final VoidCallback onOpenProfile;
  final Widget? standIn;
  final bool showPerson;

  static const double _touch = 48;
  static const double _disc = 44;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ink = AppColors.of(context).foreground;
    final name = projectName;
    final person = (displayName?.isNotEmpty ?? false)
        ? displayName!
        : (email ?? '');

    return Row(
      children: [
        Expanded(
          child: name == null
              ? standIn ??
                    Text(
                      l10n.nav_home,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(
                        context,
                      ).textTheme.displayMedium?.copyWith(color: ink),
                    )
              : Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Semantics(
                    button: true,
                    label: l10n.home_switchProjectNamed(name),
                    onTap: onSwitchProject,
                    excludeSemantics: true,
                    child: Pressable(
                      onTap: onSwitchProject,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: _touch),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.innerTitle(ink),
                              ),
                            ),
                            const SizedBox(width: SpacingScale.s8),
                            BrushSign(
                              Sign.next,
                              size: 18,
                              color: ink,
                              turns: 0.25,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
        ),
        if (showPerson) const SizedBox(width: SpacingScale.s16),
        if (showPerson)
          Semantics(
            button: true,
            label: l10n.profile_openFor(person),
            onTap: onOpenProfile,
            excludeSemantics: true,
            child: SizedBox.square(
              dimension: _touch,
              child: Pressable(
                onTap: onOpenProfile,
                customBorder: const CircleBorder(),
                child: Center(
                  child: UserAvatar(
                    radius: _disc / 2,
                    avatarUrl: avatarUrl,
                    displayName: displayName,
                    email: email,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
