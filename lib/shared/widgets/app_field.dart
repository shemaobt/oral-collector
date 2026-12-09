import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_theme.dart';

class AppField extends StatelessWidget {
  const AppField({
    super.key,
    this.controller,
    this.focusNode,
    this.canRequestFocus = true,
    this.label,
    this.hint,
    this.helper,
    this.prefixIcon,
    this.suffixIcon,
    this.validator,
    this.errorText,
    this.errorMaxLines,
    this.errorGap = 0,
    this.onChanged,
    this.onFieldSubmitted,
    this.keyboardType,
    this.inputFormatters,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofocus = false,
    this.autocorrect = true,
    this.obscureText = false,
    this.enabled = true,
    this.minLines,
    this.maxLines = 1,
    this.onCard = false,
    this.lineHeight,
    this.visualDensity,
    this.scrollPadding = const EdgeInsets.all(20),
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final bool canRequestFocus;
  final String? label;
  final String? hint;
  final String? helper;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final FormFieldValidator<String>? validator;
  final String? errorText;
  final int? errorMaxLines;
  final double errorGap;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final bool autofocus;
  final bool autocorrect;
  final bool obscureText;
  final bool enabled;
  final int? minLines;
  final int maxLines;
  final bool onCard;
  final double? lineHeight;
  final VisualDensity? visualDensity;
  final EdgeInsets scrollPadding;

  Widget _error(String message) => Padding(
    padding: EdgeInsets.only(top: errorGap),
    child: _FlushSentence(message, error: true, maxLines: errorMaxLines),
  );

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
        focusNode: focusNode,
        canRequestFocus: canRequestFocus,
        style: lineHeight == null ? null : TextStyle(height: lineHeight),
        validator: validator,
        onChanged: onChanged,
        onFieldSubmitted: onFieldSubmitted,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        textInputAction: textInputAction,
        textCapitalization: textCapitalization,
        autofocus: autofocus,
        autocorrect: autocorrect,
        obscureText: obscureText,
        enabled: enabled,
        minLines: minLines,
        maxLines: maxLines,
        scrollPadding: scrollPadding,
        errorBuilder: (_, message) => _error(message),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          helper: helper == null ? null : _FlushSentence(helper!),
          error: errorText == null ? null : _error(errorText!),
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
          visualDensity: visualDensity,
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
    final padding = decoration.contentPadding?.resolve(direction);
    final start = direction == TextDirection.ltr
        ? padding?.left
        : padding?.right;
    final indent = (start ?? 0) + gap;
    final sign = direction == TextDirection.ltr ? -1 : 1;
    return Transform.translate(
      offset: Offset(sign * indent, 0),
      child: Text(
        text,
        maxLines: maxLines,
        overflow: maxLines == null ? null : TextOverflow.ellipsis,
        style: error ? decoration.errorStyle : decoration.helperStyle,
      ),
    );
  }
}
