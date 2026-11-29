import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_theme.dart';

class AppField extends StatelessWidget {
  const AppField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.helper,
    this.prefixIcon,
    this.suffixIcon,
    this.validator,
    this.errorText,
    this.errorMaxLines,
    this.onChanged,
    this.onFieldSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofocus = false,
    this.autocorrect = true,
    this.obscureText = false,
    this.enabled = true,
    this.minLines,
    this.maxLines = 1,
    this.onCard = false,
  });

  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final String? helper;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final FormFieldValidator<String>? validator;
  final String? errorText;
  final int? errorMaxLines;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final bool autofocus;
  final bool autocorrect;
  final bool obscureText;
  final bool enabled;
  final int? minLines;
  final int maxLines;
  final bool onCard;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Theme(
      data: onCard
          ? theme.copyWith(
              inputDecorationTheme: AppTheme.fieldTheme(
                AppColors.of(context),
                ShadowTints.of(context),
                theme.textTheme,
                onCard: true,
              ),
            )
          : theme,
      child: TextFormField(
        controller: controller,
        validator: validator,
        onChanged: onChanged,
        onFieldSubmitted: onFieldSubmitted,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        textCapitalization: textCapitalization,
        autofocus: autofocus,
        autocorrect: autocorrect,
        obscureText: obscureText,
        enabled: enabled,
        minLines: minLines,
        maxLines: maxLines,
        errorBuilder: (_, message) =>
            _FlushSentence(message, error: true, maxLines: errorMaxLines),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          helper: helper == null ? null : _FlushSentence(helper!),
          error: errorText == null
              ? null
              : _FlushSentence(
                  errorText!,
                  error: true,
                  maxLines: errorMaxLines,
                ),
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
        ),
      ),
    );
  }
}

class _FlushSentence extends StatelessWidget {
  const _FlushSentence(this.text, {this.error = false, this.maxLines});

  final String text;
  final bool error;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final decoration = Theme.of(context).inputDecorationTheme;
    final direction = Directionality.of(context);
    final gap = switch (decoration.border) {
      final OutlineInputBorder border => border.gapPadding,
      _ => 0.0,
    };
    final indent =
        (decoration.contentPadding?.resolve(direction).left ?? 0) + gap;
    final sign = direction == TextDirection.ltr ? -1 : 1;
    return LayoutBuilder(
      builder: (_, box) => OverflowBox(
        minWidth: box.maxWidth + indent,
        maxWidth: box.maxWidth + indent,
        fit: OverflowBoxFit.deferToChild,
        alignment: AlignmentDirectional.topStart,
        child: Transform.translate(
          offset: Offset(sign * indent, 0),
          child: Text(
            text,
            maxLines: maxLines,
            overflow: maxLines == null ? null : TextOverflow.ellipsis,
            style: error ? decoration.errorStyle : decoration.helperStyle,
          ),
        ),
      ),
    );
  }
}
