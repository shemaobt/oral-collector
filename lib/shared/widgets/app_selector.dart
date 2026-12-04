import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import 'hand_cut_rect.dart';
import 'pressable.dart';
import 'printed_shadow_scope.dart';

const int _maxParts = 3;
const double _minHeight = 48;
const double _compactHeight = 40;
const double _trackPad = 4;
const double _trackRadius = 14;
const double _partRadius = 10;
const double _partPadX = 8;

class AppSelector extends StatelessWidget {
  AppSelector({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
    this.compact = false,
  }) : assert(
         labels.isNotEmpty && labels.length <= _maxParts,
         'The selector takes one to three parts.',
       ),
       assert(
         selectedIndex == null ||
             (selectedIndex >= 0 && selectedIndex < labels.length),
       );

  final List<String> labels;
  final int? selectedIndex;
  final ValueChanged<int> onChanged;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final shadow = PrintedShadows.of(context).paper;
    final text = Theme.of(context).textTheme.bodyMedium!.copyWith(fontSize: 15);

    return LayoutBuilder(
      builder: (context, constraints) => _track(
        colors: colors,
        dark: dark,
        shadow: shadow,
        text: text,
        widths: _partWidths(
          context,
          text.copyWith(fontWeight: FontWeight.w600),
          constraints.maxWidth - 2 * _trackPad,
        ),
      ),
    );
  }

  List<double?> _partWidths(
    BuildContext context,
    TextStyle chosen,
    double track,
  ) {
    final needed = [
      for (final label in labels) _labelWidth(context, label, chosen),
    ];
    final fixed = List<double?>.filled(labels.length, null);
    if (!track.isFinite || needed.reduce((a, b) => a + b) > track) return fixed;
    var settled = false;
    while (!settled) {
      settled = true;
      final free = [
        for (var i = 0; i < labels.length; i++)
          if (fixed[i] == null) i,
      ];
      final taken = fixed.whereType<double>().fold(0.0, (a, b) => a + b);
      final share = (track - taken) / free.length;
      for (final i in free) {
        if (needed[i] > share) {
          fixed[i] = needed[i];
          settled = false;
        }
      }
    }
    return fixed;
  }

  double _labelWidth(BuildContext context, String label, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: label, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width.ceilToDouble() + 2 * _partPadX;
    painter.dispose();
    return width;
  }

  Widget _track({
    required AppColorSet colors,
    required bool dark,
    required Color shadow,
    required TextStyle text,
    required List<double?> widths,
  }) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.tint,
        borderRadius: BorderRadius.circular(_trackRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(_trackPad),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: (compact ? _compactHeight : _minHeight) - 2 * _trackPad,
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < labels.length; i++)
                  _sized(
                    widths[i],
                    _Part(
                      label: labels[i],
                      selected: i == selectedIndex,
                      fill: dark ? colors.pale : colors.card,
                      shadow: shadow,
                      style: text.copyWith(
                        fontWeight: i == selectedIndex
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: i == selectedIndex
                            ? colors.foreground
                            : colors.secondary,
                      ),
                      onTap: () => onChanged(i),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void _stay() {}

Widget _sized(double? width, Widget part) =>
    width == null ? Expanded(child: part) : SizedBox(width: width, child: part);

class _Part extends StatelessWidget {
  const _Part({
    required this.label,
    required this.selected,
    required this.fill,
    required this.shadow,
    required this.style,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color fill;
  final Color shadow;
  final TextStyle style;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final part = Pressable(
      onTap: selected ? _stay : onTap,
      still: selected,
      customBorder: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_partRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: _partPadX),
        child: Center(
          child: Text(label, style: style, textAlign: TextAlign.center),
        ),
      ),
    );
    return Semantics(
      checked: selected,
      inMutuallyExclusiveGroup: true,
      onTap: onTap,
      excludeSemantics: true,
      label: label,
      child: PrintedShadowScope(
        child: CustomPaint(
          painter: selected
              ? HandCutRectPainter(
                  fill: fill,
                  radius: _partRadius,
                  shadow: shadow,
                  shadowOffset: markShadowOffset,
                )
              : null,
          child: part,
        ),
      ),
    );
  }
}
