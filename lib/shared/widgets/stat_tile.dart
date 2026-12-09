import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import 'app_tile.dart';
import 'brush_number.dart';
import 'brush_sign.dart';
import 'pressable.dart';
import 'shrink_to_widest_word.dart';

const double _radius = 18;
const double _minWidth = 108;
const double _numberHeight = 34;
final _digits = RegExp(r'[\d:]+');

class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.value,
    required this.label,
    this.hot = false,
    this.semanticLabel,
    this.opens = false,
    this.padding,
    this.onTap,
    this.oneLine = false,
  });

  final String value;
  final String label;
  final bool hot;
  final String? semanticLabel;
  final bool opens;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final bool oneLine;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final small = Theme.of(context).textTheme.bodySmall!.copyWith(
      fontSize: 13,
      fontWeight: FontWeight.w500,
      color: colors.secondary,
    );
    final ink = hot ? colors.accent : colors.foreground;
    final spoken = semanticLabel ?? '$value $label';
    final caption = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 3,
      children: [
        Flexible(
          child: ShrinkToWidestWord(child: Text(label, style: small)),
        ),
        if (opens) BrushSign(Sign.next, size: 14, color: colors.secondary),
      ],
    );
    final body = ConstrainedBox(
      constraints: const BoxConstraints(minWidth: _minWidth),
      child: AppTile(
        radius: _radius,
        padding:
            padding ??
            EdgeInsetsDirectional.fromSTEB(14, 14, opens ? 10 : 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _Fit(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final run in _runs(value))
                    run.digits
                        ? BrushNumber(
                            run.text,
                            height: _numberHeight,
                            color: ink,
                          )
                        : Text(run.text, style: small),
                ],
              ),
            ),
            const SizedBox(height: SpacingScale.s8),
            if (oneLine) _Fit(child: caption) else caption,
          ],
        ),
      ),
    );
    final tap = onTap;
    if (tap == null) {
      return Semantics(
        container: true,
        label: spoken,
        excludeSemantics: true,
        child: body,
      );
    }
    return Pressable(
      onTap: tap,
      label: spoken,
      customBorder: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_radius),
      ),
      child: ExcludeSemantics(child: body),
    );
  }
}

class _Fit extends StatelessWidget {
  const _Fit({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: child,
  );
}

typedef _Run = ({String text, bool digits});

List<_Run> _runs(String value) {
  final runs = <_Run>[];
  var at = 0;
  for (final m in _digits.allMatches(value)) {
    if (m.start > at) {
      runs.add((text: value.substring(at, m.start), digits: false));
    }
    runs.add((text: m.group(0)!, digits: true));
    at = m.end;
  }
  if (at < value.length) {
    runs.add((text: value.substring(at), digits: false));
  }
  return runs;
}
