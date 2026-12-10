import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_notifier.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/tokens.dart';
import '../../../features/profile/presentation/widgets/sign_out_warning.dart';
import '../../../l10n/app_localizations.dart';
import '../../utils/format.dart';
import '../app_button.dart';
import '../app_mark.dart';
import '../brush_sign.dart';
import '../hand_cut_rect.dart';
import '../pressable.dart';
import '../user_avatar.dart';
import 'tab_item.dart';

class WebSidebar extends ConsumerWidget {
  const WebSidebar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onTabTapped,
    required this.onRecord,
    required this.recordOff,
    required this.elapsed,
    required this.onOpenProfile,
    required this.profileSelected,
  });

  static const double width = 232;
  static const double margin = 16;

  final List<TabItem> tabs;
  final int selectedIndex;
  final ValueChanged<int> onTabTapped;
  final VoidCallback onRecord;
  final bool recordOff;
  final Duration? elapsed;
  final VoidCallback onOpenProfile;
  final bool profileSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppColors.of(context);
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(authNotifierProvider).currentUser;
    final elapsed = this.elapsed;
    final off = recordOff && elapsed == null;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(margin, margin, 0, margin),
      child: Container(
        width: width,
        padding: const EdgeInsets.all(_cardPadding),
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: BorderRadius.circular(_cardRadius),
          boxShadow: ShadowTints.of(context).edge,
        ),
        child: Column(
          spacing: SpacingScale.s4,
          children: [
            const _SidebarBrand(),
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SizedBox(
                width: double.infinity,
                child: Semantics(
                  label: off ? l10n.nav_recordOffNoProject : null,
                  button: off ? true : null,
                  enabled: off ? false : null,
                  excludeSemantics: off,
                  child: AppButton(
                    label: elapsed != null
                        ? l10n.nav_recordingBand(formatClock(elapsed))
                        : l10n.nav_record,
                    semanticLabel: elapsed != null
                        ? l10n.nav_recordingBandSpoken(
                            elapsed.inHours,
                            elapsed.inMinutes.remainder(60),
                            elapsed.inSeconds.remainder(60),
                          )
                        : null,
                    sign: Sign.mic,
                    tone: HandCutButtonTone.record,
                    size: HandCutButtonSize.menu,
                    onPressed: off ? null : onRecord,
                  ),
                ),
              ),
            ),
            for (var i = 0; i < tabs.length; i++)
              _SidebarNavItem(
                sign: tabs[i].sign,
                label: tabs[i].label,
                isSelected: i == selectedIndex,
                onTap: () => onTabTapped(i),
              ),
            const Spacer(),
            const SizedBox(height: _footAir),
            if (user != null)
              _SidebarUserRow(
                avatarUrl: user.avatarUrl,
                displayName: user.displayName,
                email: user.email,
                colors: colors,
                theme: theme,
                onOpenProfile: onOpenProfile,
                selected: profileSelected,
                onLogout: () => signOut(context, ref),
              ),
          ],
        ),
      ),
    );
  }
}

const double _pillHeight = 46;
const double _cardRadius = 22;
const double _cardPadding = 14;
const double _rowRadius = 9;
const double _footAir = 60;

class _SidebarNavItem extends StatelessWidget {
  const _SidebarNavItem({
    required this.sign,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final Sign sign;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final color = isSelected ? colors.card : colors.secondary;
    final fill = isSelected ? colors.primary : colors.primary.withAlpha(0);

    return Semantics(
      label: AppLocalizations.of(context).a11y_tabLabel(label),
      button: true,
      selected: isSelected,
      onTap: onTap,
      excludeSemantics: true,
      child: SizedBox(
        height: _pillHeight,
        child: Pressable(
          onTap: onTap,
          child: TweenAnimationBuilder<Color?>(
            tween: ColorTween(end: fill),
            duration: context.motion.fast,
            builder: (context, color, child) => CustomPaint(
              painter: HandCutRectPainter(fill: color!, radius: _rowRadius),
              child: child,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: _cardPadding),
              child: Row(
                spacing: SpacingScale.s12,
                children: [
                  BrushSign(sign, size: 18, color: color),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 15,
                        color: color,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SidebarUserRow extends StatelessWidget {
  const _SidebarUserRow({
    required this.avatarUrl,
    required this.displayName,
    required this.email,
    required this.colors,
    required this.theme,
    required this.onOpenProfile,
    required this.selected,
    required this.onLogout,
  });

  final String? avatarUrl;
  final String? displayName;
  final String? email;
  final AppColorSet colors;
  final ThemeData theme;
  final VoidCallback onOpenProfile;
  final bool selected;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = displayName ?? email ?? '';

    return SizedBox(
      height: _pillHeight,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Pressable(
              onTap: onOpenProfile,
              label: l10n.profile_openFor(name),
              selected: selected,
              child: ExcludeSemantics(
                child: TweenAnimationBuilder<Color?>(
                  tween: ColorTween(
                    end: selected
                        ? colors.primary
                        : colors.primary.withAlpha(0),
                  ),
                  duration: context.motion.fast,
                  builder: (context, fill, child) => CustomPaint(
                    painter: HandCutRectPainter(
                      fill: fill!,
                      radius: _rowRadius,
                    ),
                    child: child,
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(start: 14),
                    child: Row(
                      children: [
                        UserAvatar(
                          radius: 16,
                          avatarUrl: avatarUrl,
                          displayName: displayName,
                          email: email,
                        ),
                        const SizedBox(width: SpacingScale.s12),
                        Expanded(
                          child: Text(
                            name,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontSize: 15,
                              color: selected ? colors.card : colors.secondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            width: 48,
            child: Pressable(
              onTap: onLogout,
              label: l10n.profile_logOut,
              child: Center(
                child: BrushSign(
                  Sign.logout,
                  size: 18,
                  color: colors.secondary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarBrand extends StatelessWidget {
  const _SidebarBrand();

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(_cardPadding, 0, 0, 6),
      child: SizedBox(
        height: _pillHeight,
        child: Row(
          children: [
            const AppMark(size: MarkSize.menu),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                AppLocalizations.of(context).appTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: colors.foreground,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
