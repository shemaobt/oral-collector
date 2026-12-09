import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import 'name_and_state.dart';

enum AppRowKind {
  recording(height: 44, leadWidth: 44, pad: 11),
  needsYou(height: 44, leadWidth: 44, pad: 0),
  setting(height: 40, leadWidth: 28, pad: 9),
  compact(height: 38, leadWidth: 28, pad: 8),
  choice(height: 40, leadWidth: 28, pad: 8, detailGap: 2, detailLines: 2),
  door(height: 40, leadWidth: 28, pad: 9, detailGap: 1, titleLines: 2),
  status(
    height: 40,
    leadWidth: 28,
    pad: 9,
    detailGap: 2,
    detailLines: 2,
    titleLines: 3,
    belowPad: 10,
  );

  const AppRowKind({
    required this.height,
    required this.leadWidth,
    required this.pad,
    this.detailGap = 0,
    this.detailLines = 1,
    this.titleLines = 1,
    this.belowPad = 12,
  });

  final double height;
  final double leadWidth;
  final double pad;
  final double detailGap;
  final int detailLines;
  final int titleLines;
  final double belowPad;
}

const double _gap = 14;
const double _padBottomWithBelow = 8;

class AppRow extends StatelessWidget {
  const AppRow({
    super.key,
    required this.title,
    this.kind = AppRowKind.recording,
    this.lead,
    this.detailLead,
    this.detail,
    this.state,
    this.below,
    this.detailWraps = false,
    this.stacksWideState = false,
    this.destructive = false,
    this.muted = false,
  });

  final String title;
  final AppRowKind kind;
  final Widget? lead;
  final String? detailLead;
  final String? detail;
  final Widget? state;
  final Widget? below;
  final bool detailWraps;
  final bool stacksWideState;
  final bool destructive;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final ink = destructive ? colors.error : colors.foreground;
    final row = Row(
      spacing: _gap,
      children: [
        if (lead != null)
          SizedBox(
            width: kind.leadWidth,
            child: IconTheme.merge(
              data: IconThemeData(color: ink),
              child: lead!,
            ),
          ),
        Expanded(
          child: NameAndState(
            stackReserve:
                stacksWideState && MediaQuery.textScalerOf(context).scale(1) > 1
                ? (detailWraps ? 0 : _figuresWidth(context, text))
                : null,
            name: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              spacing: kind.detailGap,
              children: [
                Text(
                  title,
                  maxLines: kind.titleLines,
                  style: text.bodyLarge?.copyWith(
                    color: muted ? colors.secondary : ink,
                    fontSize: 17,
                    height: 1.25,
                  ),
                ),
                if (detail != null || detailLead != null)
                  DefaultTextStyle.merge(
                    style: text.bodySmall?.copyWith(color: colors.secondary),
                    maxLines: kind.detailLines,
                    child: detailWraps
                        ? _Unlimited(
                            child: _Detail(lead: detailLead, rest: detail),
                          )
                        : _Detail(lead: detailLead, rest: detail),
                  ),
              ],
            ),
            state: state,
          ),
        ),
      ],
    );
    return Padding(
      padding: EdgeInsetsDirectional.only(
        top: kind.pad,
        bottom: below != null ? kind.belowPad : kind.pad,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: below == null
                  ? kind.height
                  : kind.height + kind.pad - _padBottomWithBelow,
            ),
            child: row,
          ),
          if (below != null)
            Padding(
              padding: EdgeInsetsDirectional.only(
                start: kind.leadWidth + _gap,
                top: _padBottomWithBelow,
              ),
              child: below,
            ),
        ],
      ),
    );
  }
}

extension on AppRow {
  double _figuresWidth(BuildContext context, TextTheme text) {
    final painter = TextPainter(
      text: TextSpan(text: detail ?? '', style: text.bodySmall),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.lead, required this.rest});

  final String? lead;
  final String? rest;

  @override
  Widget build(BuildContext context) {
    final rest = this.rest;
    final lead = this.lead;
    if (lead == null || rest == null) return Text(lead ?? rest!);
    return LayoutBuilder(
      builder: (context, box) {
        final style = DefaultTextStyle.of(context).style;
        final figures = TextPainter(
          text: TextSpan(text: ' · $rest', style: style),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout();
        final lead3 = TextPainter(
          text: TextSpan(
            text: lead.characters.length > 3
                ? '${lead.characters.take(3)}…'
                : lead,
            style: style,
          ),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: 1,
        )..layout();
        final fits = figures.width + lead3.width <= box.maxWidth;
        figures.dispose();
        lead3.dispose();
        if (fits) {
          return NameAndState(
            adjacent: true,
            name: Text(lead),
            state: Text(' · $rest'),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(lead, maxLines: 1, overflow: TextOverflow.ellipsis),
            _Unlimited(child: Text(rest)),
          ],
        );
      },
    );
  }
}

class _Unlimited extends StatelessWidget {
  const _Unlimited({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context);
    return DefaultTextStyle(
      style: style.style,
      textAlign: style.textAlign,
      child: child,
    );
  }
}
