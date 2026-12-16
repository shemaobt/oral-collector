import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import 'brush_sign.dart';
import 'round_button.dart';

const double _maxHeaderTextScale = 1.3;
const double _air = 6;
const double _rowHeight = 48;
const double _edge = 20;
const double _discInset = 2;
const double _actionsGap = 10;
const double _titleGap = 10;

class ScreenHeader extends StatelessWidget implements PreferredSizeWidget {
  const ScreenHeader({
    super.key,
    required this.title,
    this.actions,
    this.onBack,
    this.onClose,
    this.titleLines = 1,
  }) : assert(onBack == null || onClose == null);

  final String title;
  final int titleLines;
  final List<Widget>? actions;
  final VoidCallback? onBack;
  final VoidCallback? onClose;

  @override
  Size get preferredSize => Size.fromHeight(
    _height(onBack != null || onClose != null, null, titleLines),
  );

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: preferredSize.height,
      automaticallyImplyLeading: false,
      titleSpacing: 0,
      shape: const Border(),
      title: _ScreenTop(
        title: title,
        actions: actions,
        onBack: onBack,
        onClose: onClose,
        titleLines: titleLines,
      ),
    );
  }
}

int headerTitleLines(BuildContext context, String title) {
  final painter = TextPainter(
    text: TextSpan(
      text: title,
      style: Theme.of(context).textTheme.displayMedium,
    ),
    textScaler: MediaQuery.textScalerOf(
      context,
    ).clamp(maxScaleFactor: _maxHeaderTextScale),
    textDirection: Directionality.of(context),
  )..layout();
  final width = painter.width;
  painter.dispose();
  final room = MediaQuery.sizeOf(context).width - 2 * _edge;
  return width > room ? 2 : 1;
}

class ScreenHeaderSliver extends StatelessWidget {
  const ScreenHeaderSliver({
    super.key,
    required this.title,
    this.actions,
    this.onBack,
    this.floating = true,
    this.snap = true,
    this.pinned = true,
  });

  final String title;
  final List<Widget>? actions;
  final VoidCallback? onBack;
  final bool floating;
  final bool snap;
  final bool pinned;

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      toolbarHeight: _height(onBack != null, MediaQuery.textScalerOf(context)),
      floating: floating,
      snap: snap,
      pinned: pinned,
      automaticallyImplyLeading: false,
      titleSpacing: 0,
      shape: const Border(),
      title: _ScreenTop(title: title, actions: actions, onBack: onBack),
    );
  }
}

double _height(bool discRow, [TextScaler? scaler, int lines = 1]) {
  const line = AppTheme.titleSize * AppTheme.titleHeight;
  final title = math.min(
    (scaler ??
            TextScaler.linear(
              WidgetsBinding.instance.platformDispatcher.textScaleFactor,
            ))
        .scale(line),
    line * _maxHeaderTextScale,
  );
  final titleBlock = title * lines;
  return 2 * _air +
      (discRow
          ? _rowHeight + _titleGap + titleBlock
          : math.max(_rowHeight, titleBlock));
}

class _ScreenTop extends StatelessWidget {
  const _ScreenTop({
    required this.title,
    this.actions,
    this.onBack,
    this.onClose,
    this.titleLines = 1,
  });

  final String title;
  final List<Widget>? actions;
  final VoidCallback? onBack;
  final VoidCallback? onClose;
  final int titleLines;

  @override
  Widget build(BuildContext context) {
    final back = onBack;
    final close = onClose;
    final titleBelow = back != null || close != null;
    final titleText = _HeaderTitle(title: title, lines: titleLines);
    final trailing = [
      for (final (i, action) in (actions ?? const <Widget>[]).indexed) ...[
        if (i > 0) const SizedBox(width: _actionsGap - 2 * _discInset),
        Semantics(container: true, child: action),
      ],
      if (close != null)
        Semantics(
          container: true,
          child: RoundButton.sign(
            sign: Sign.plus,
            turns: 0.125,
            semanticLabel: MaterialLocalizations.of(context).closeButtonTooltip,
            onPressed: close,
            size: RoundButtonSize.small,
            tone: RoundButtonTone.resting,
          ),
        ),
    ];

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: _maxHeaderTextScale,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: _air),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: _rowHeight),
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  start: back == null ? _edge : _edge - _discInset,
                  end: trailing.isEmpty ? _edge : _edge - _discInset,
                ),
                child: Row(
                  children: [
                    if (!titleBelow)
                      Expanded(child: titleText)
                    else if (back == null)
                      const Spacer()
                    else ...[
                      Semantics(
                        container: true,
                        child: RoundButton.sign(
                          sign: Sign.back,
                          semanticLabel: MaterialLocalizations.of(
                            context,
                          ).backButtonTooltip,
                          onPressed: back,
                          size: RoundButtonSize.small,
                          tone: RoundButtonTone.resting,
                        ),
                      ),
                      const Spacer(),
                    ],
                    ...trailing,
                  ],
                ),
              ),
            ),
            if (titleBelow) ...[
              const SizedBox(height: _titleGap),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: _edge),
                child: titleText,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _HeaderTitle extends StatelessWidget {
  const _HeaderTitle({required this.title, required this.lines});

  final String title;
  final int lines;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.displayMedium?.copyWith(
        color: AppColors.of(context).foreground,
      ),
      maxLines: lines,
      overflow: TextOverflow.ellipsis,
    );
  }
}
