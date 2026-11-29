import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../brush_sign.dart';
import '../pressable.dart';
import '../round_button.dart';
import 'tab_item.dart';

const double _maxWordTextScale = 1.3;

class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onTabTapped,
    required this.colors,
    required this.bottomPadding,
  }) : assert(tabs.length == 3);

  static const double height = 72;
  static const double _sideMargin = 14;
  static const double _placeHeight = 56;
  static const _signs = [Sign.home, Sign.mic, Sign.layers];

  static double bottomGap(double inset) => math.max(24, inset - 10);

  final List<TabItem> tabs;
  final int selectedIndex;
  final ValueChanged<int> onTabTapped;
  final AppColorSet colors;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        _sideMargin,
        0,
        _sideMargin,
        bottomGap(bottomPadding),
      ),
      child: Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: SpacingScale.s8),
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: BorderRadius.circular(height / 2),
          boxShadow: ShadowTints.of(context).pill,
        ),
        child: Row(
          children: [
            Expanded(child: _sidePlace(context, 0)),
            Semantics(
              selected: selectedIndex == 1,
              child: RoundButton.sign(
                sign: _signs[1],
                signSize: 32,
                semanticLabel: AppLocalizations.of(
                  context,
                ).a11y_tabLabel(tabs[1].label),
                size: RoundButtonSize.big,
                tone: RoundButtonTone.record,
                onPressed: () => onTabTapped(1),
              ),
            ),
            Expanded(child: _sidePlace(context, 2)),
          ],
        ),
      ),
    );
  }

  Widget _sidePlace(BuildContext context, int index) {
    final tab = tabs[index];
    final isSelected = index == selectedIndex;
    final color = isSelected ? colors.foreground : colors.secondary;
    void open() => onTabTapped(index);

    return Semantics(
      label: AppLocalizations.of(context).a11y_tabLabel(tab.label),
      button: true,
      selected: isSelected,
      onTap: open,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: SpacingScale.s4),
        child: SizedBox(
          height: _placeHeight,
          child: Pressable(
            onTap: open,
            customBorder: const StadiumBorder(),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: isSelected ? colors.pale : AppColors.transparent,
                borderRadius: BorderRadius.circular(_placeHeight / 2),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  BrushSign(_signs[index], size: 30, color: color),
                  const SizedBox(height: 1),
                  Flexible(
                    child: MediaQuery.withClampedTextScaling(
                      maxScaleFactor: _maxWordTextScale,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          tab.label,
                          maxLines: 1,
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                fontSize: 13,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: color,
                              ),
                        ),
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
