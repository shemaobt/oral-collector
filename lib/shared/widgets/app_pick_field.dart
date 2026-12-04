import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/field_border.dart';
import 'brush_sign.dart';
import 'pressable.dart';

const double _minHeight = 48;
const double _signSize = 18;
const double _textSize = 17;

class AppPickField extends StatelessWidget {
  const AppPickField({
    super.key,
    required this.placeholder,
    required this.onTap,
    this.value,
    this.sign,
    this.semanticLabel,
    this.onCard = false,
    this.wraps = false,
  });

  final String placeholder;
  final String? value;
  final VoidCallback? onTap;
  final Sign? sign;
  final String? semanticLabel;
  final bool onCard;
  final bool wraps;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final shown = value ?? placeholder;
    final field = InputDecorator(
      isEmpty: false,
      decoration: InputDecoration(
        enabled: onTap != null,
        prefixIcon: sign == null
            ? null
            : Center(
                widthFactor: 1,
                child: BrushSign(
                  sign!,
                  size: _signSize,
                  color: colors.secondary,
                ),
              ),
        suffixIcon: Center(
          widthFactor: 1,
          child: BrushSign(
            Sign.next,
            size: _signSize,
            turns: 0.25,
            color: colors.secondary,
          ),
        ),
      ),
      child: Text(
        shown,
        maxLines: wraps ? null : 1,
        overflow: wraps ? null : TextOverflow.ellipsis,
        style: theme.textTheme.bodyLarge?.copyWith(
          fontSize: _textSize,
          fontWeight: FontWeight.w500,
          color: value == null ? colors.secondary : colors.foreground,
        ),
      ),
    );
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: semanticLabel ?? shown,
      excludeSemantics: true,
      onTap: onTap,
      child: Pressable(
        onTap: onTap,
        customBorder: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(FieldBorder.radius)),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: _minHeight),
          child: onCard
              ? Theme(
                  data: theme.copyWith(
                    inputDecorationTheme: AppTheme.fieldTheme(
                      colors,
                      ShadowTints.of(context),
                      theme.textTheme,
                      onCard: true,
                    ),
                  ),
                  child: field,
                )
              : field,
        ),
      ),
    );
  }
}
