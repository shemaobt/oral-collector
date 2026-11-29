import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../round_button.dart';
import 'tab_item.dart';

class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onTabTapped,
    required this.colors,
    required this.bottomPadding,
  }) : assert(tabs.length == 3);

  static final double discOverhang =
      RoundButtonSize.big.diameter / 2 + 17 - 70 / 2;

  final List<TabItem> tabs;
  final int selectedIndex;
  final ValueChanged<int> onTabTapped;
  final AppColorSet colors;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final pill = Padding(
      padding: EdgeInsets.fromLTRB(
        SpacingScale.s16,
        SpacingScale.s8 + discOverhang,
        SpacingScale.s16,
        bottomPadding > 16 ? bottomPadding - 16 : 2,
      ),
      child: Container(
        height: 70,
        padding: const EdgeInsets.all(SpacingScale.s8),
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: BorderRadius.circular(RadiusScale.r32),
          border: Border.all(color: colors.border, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withValues(alpha: isDark ? 0.30 : 0.10),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(child: _sidePlace(context, 0)),
            const SizedBox(width: 88),
            Expanded(child: _sidePlace(context, 2)),
          ],
        ),
      ),
    );

    return Stack(
      alignment: Alignment.topCenter,
      children: [
        pill,
        Positioned(
          top: SpacingScale.s8,
          child: Semantics(
            selected: selectedIndex == 1,
            child: RoundButton(
              icon: tabs[1].icon,
              semanticLabel: AppLocalizations.of(
                context,
              ).a11y_tabLabel(tabs[1].label),
              size: RoundButtonSize.big,
              tone: RoundButtonTone.record,
              onPressed: () => onTabTapped(1),
            ),
          ),
        ),
      ],
    );
  }

  Widget _sidePlace(BuildContext context, int index) {
    final tab = tabs[index];
    final isSelected = index == selectedIndex;
    final color = isSelected ? colors.primary : colors.secondary;
    void open() => onTabTapped(index);

    return Semantics(
      label: AppLocalizations.of(context).a11y_tabLabel(tab.label),
      button: true,
      selected: isSelected,
      onTap: open,
      excludeSemantics: true,
      child: Material(
        color: isSelected ? colors.surfaceAlt : AppColors.transparent,
        borderRadius: BorderRadius.circular(RadiusScale.r24),
        child: InkWell(
          onTap: open,
          borderRadius: BorderRadius.circular(RadiusScale.r24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(tab.icon, size: 20, color: color),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    tab.label,
                    maxLines: 1,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
