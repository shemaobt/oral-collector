import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/tokens.dart';
import 'app_disc.dart';
import 'brush_sign.dart';

enum EmptyTone { calm, failed }

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.description,
    this.action,
    this.tone = EmptyTone.calm,
    this.padding = _padding,
    this.titleGap = _gap,
    this.textGap = _gap,
  }) : sign = null,
       signColor = null;
  const EmptyState.sign({
    super.key,
    required Sign this.sign,
    this.signColor,
    required this.title,
    this.description,
    this.action,
    this.tone = EmptyTone.calm,
    this.padding = _padding,
    this.titleGap = _gap,
    this.textGap = _gap,
  }) : icon = null;

  final IconData? icon;
  final Sign? sign;
  final Color? signColor;
  final String title;
  final String? description;
  final Widget? action;
  final EmptyTone tone;
  final EdgeInsets padding;
  final double titleGap;
  final double textGap;
  static const _gap = 14.0;
  static const _padding = EdgeInsets.all(SpacingScale.s32);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: constraints.maxWidth,
            minHeight: constraints.hasBoundedHeight
                ? constraints.maxHeight
                : constraints.minHeight,
          ),
          child: IntrinsicHeight(
            child: Padding(
              padding: padding,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppDisc(
                    size: DiscSize.empty,
                    tone: tone == EmptyTone.failed
                        ? DiscTone.failed
                        : DiscTone.onCard,
                    child: sign == null
                        ? Icon(icon)
                        : BrushSign(sign!, color: signColor),
                  ),
                  SizedBox(height: titleGap),
                  Text(
                    title,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontSize: description == null ? 16 : 17,
                      fontWeight: description == null
                          ? FontWeight.w500
                          : FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (description != null) ...[
                    SizedBox(height: textGap),
                    Text(
                      description!,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: 15,
                        color: colors.secondary,
                        height: 1.45,
                      ),
                    ),
                  ],
                  if (action != null) ...[SizedBox(height: textGap), action!],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
