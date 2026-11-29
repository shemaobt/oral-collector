import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/tokens.dart';
import 'app_field.dart';
import 'brush_sign.dart';
import 'pressable.dart';

class AppPasswordField extends StatefulWidget {
  const AppPasswordField({
    super.key,
    required this.hint,
    required this.controller,
    required this.validator,
    this.sign = Sign.lock,
    this.textInputAction,
    this.onFieldSubmitted,
    this.scrollPadding = const EdgeInsets.all(20),
  });

  final String hint;
  final TextEditingController controller;
  final FormFieldValidator<String> validator;
  final Sign sign;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;
  final EdgeInsets scrollPadding;

  @override
  State<AppPasswordField> createState() => _AppPasswordFieldState();
}

class _AppPasswordFieldState extends State<AppPasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final secondary = AppColors.of(context).secondary;
    return AppField(
      controller: widget.controller,
      hint: widget.hint,
      prefixIcon: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: BrushSign(widget.sign, size: 18),
      ),
      validator: widget.validator,
      obscureText: _hidden,
      textInputAction: widget.textInputAction,
      onFieldSubmitted: widget.onFieldSubmitted,
      scrollPadding: widget.scrollPadding,
      suffixIcon: Pressable(
        onTap: () => setState(() => _hidden = !_hidden),
        label: _hidden
            ? l10n.auth_showPasswordLabel
            : l10n.auth_hidePasswordLabel,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44, maxWidth: 120),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(end: SpacingScale.s12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                BrushSign(
                  _hidden ? Sign.eye : Sign.eyeOff,
                  size: 18,
                  color: secondary,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: ExcludeSemantics(
                    child: Text(
                      _hidden ? l10n.auth_showPassword : l10n.auth_hidePassword,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: secondary,
                      ),
                    ),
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
