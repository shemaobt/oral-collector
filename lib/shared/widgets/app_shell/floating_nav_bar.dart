import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../brush_sign.dart';
import '../pressable.dart';
import '../round_button.dart';
import '../sound_strokes.dart';
import 'tab_item.dart';

class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onTabTapped,
    required this.colors,
    this.recordOff = false,
    this.recording = false,
    this.wrapRecord,
  }) : assert(tabs.length == 3);

  static const double height = 72;
  static const double _sideMargin = 14;
  static const double _placeHeight = 56;
  static const double _discColumn = 88;
  static const double _discRaise = 17;
  static final double discOverhang =
      RoundButtonSize.big.diameter / 2 + _discRaise - height / 2;
  static const _signs = [Sign.home, Sign.mic, Sign.layers];

  static const double _gapAboveSolidBar = 24;

  static bool hasSolidBarBelow(MediaQueryData media) =>
      defaultTargetPlatform == TargetPlatform.android &&
      media.systemGestureInsets.left == 0 &&
      media.systemGestureInsets.right == 0;

  static double bottomGap(MediaQueryData media) {
    final inset = media.viewPadding.bottom;
    return hasSolidBarBelow(media)
        ? inset + _gapAboveSolidBar
        : math.max(24, inset - 10);
  }

  final List<TabItem> tabs;
  final int selectedIndex;
  final ValueChanged<int> onTabTapped;
  final AppColorSet colors;
  final bool recordOff;
  final bool recording;
  final Widget Function(Widget disc)? wrapRecord;

  @override
  Widget build(BuildContext context) {
    final disc = RoundButton.sign(
      sign: _signs[1],
      signSize: 32,
      semanticLabel: _discLabel(AppLocalizations.of(context)),
      size: RoundButtonSize.big,
      tone: RoundButtonTone.record,
      onPressed: recordOff ? null : () => onTabTapped(1),
    );
    final pill = Padding(
      padding: EdgeInsets.fromLTRB(
        _sideMargin,
        discOverhang,
        _sideMargin,
        bottomGap(MediaQuery.of(context)),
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
            const SizedBox(width: _discColumn),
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
          top: 0,
          child: Semantics(
            selected: selectedIndex == 1,
            child: SoundStrokes(
              diameter: RoundButtonSize.big.diameter,
              color: colors.mic,
              sounding: recording,
              child: wrapRecord?.call(disc) ?? disc,
            ),
          ),
        ),
      ],
    );
  }

  String _discLabel(AppLocalizations l10n) {
    if (recording) return l10n.nav_recordingDiscSpoken;
    if (recordOff) return l10n.nav_recordOffNoProject;
    return l10n.a11y_tabLabel(tabs[1].label);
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
