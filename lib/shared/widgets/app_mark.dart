import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';

enum MarkSize {
  sheet(37, 30),
  opening(80, 64);

  const MarkSize(this.width, this.height);

  final double width;
  final double height;
}

class AppMark extends StatelessWidget {
  const AppMark({super.key, this.size = MarkSize.sheet, this.color});

  final MarkSize size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final single =
        color ??
        (theme.brightness == Brightness.dark
            ? AppColors.of(context).foreground
            : null);
    Widget mark = Image.asset(
      'assets/logo.png',
      width: size.width,
      height: size.height,
      fit: BoxFit.contain,
      excludeFromSemantics: true,
    );
    if (single != null) {
      mark = ColorFiltered(
        colorFilter: ColorFilter.mode(single, BlendMode.srcIn),
        child: mark,
      );
    }
    return Semantics(
      label: AppLocalizations.of(context).appTitle,
      image: true,
      excludeSemantics: true,
      child: mark,
    );
  }
}
