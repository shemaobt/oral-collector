// ignore_for_file: only_kit_pieces
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../excluded_range.dart';
import '../trim_edit_decision.dart';

const double kTrimWaveformTop = 28.0;

class TrimWaveform extends StatefulWidget {
  const TrimWaveform({
    super.key,
    required this.bars,
    required this.splitPoints,
    required this.totalDuration,
    required this.onSplitPointsChanged,
    this.excludedSegments = const {},
    this.excludedRanges = const [],
    this.allowSplit = true,
    this.playheadFraction,
    this.onPlayheadSeek,
    this.onSeekAndPlay,
  });

  final List<double> bars;
  final List<double> splitPoints;

  /// The recording's full length, used to express the minimum-segment floor in
  /// time instead of as a fraction of the file (ENG-66).
  final Duration totalDuration;
  final ValueChanged<List<double>> onSplitPointsChanged;
  final Set<int> excludedSegments;
  final List<ExcludedRange> excludedRanges;
  final bool allowSplit;
  final double? playheadFraction;
  final ValueChanged<double>? onPlayheadSeek;
  final ValueChanged<double>? onSeekAndPlay;

  @override
  State<TrimWaveform> createState() => _TrimWaveformState();
}

class _TrimWaveformState extends State<TrimWaveform> {
  static const double _waveformHeight = 160.0;
  static const double _handleRadius = 12.0;
  static const double _handleHitSlop = 24.0;

  double get _minSplitGap => minSplitGapFraction(widget.totalDuration);

  int? _draggingIndex;
  bool _draggingPlayhead = false;

  List<double> get _sorted => [...widget.splitPoints]..sort();

  double _localToFull(double localX, double width) {
    return localX / width;
  }

  double _fullToLocal(double fullFraction, double width) {
    return fullFraction * width;
  }

  int? _hitTestMarker(double localX, double width) {
    final sorted = _sorted;
    for (var i = 0; i < sorted.length; i++) {
      final markerX = _fullToLocal(sorted[i], width);
      if (markerX < -_handleHitSlop || markerX > width + _handleHitSlop) {
        continue;
      }
      if ((localX - markerX).abs() <= _handleRadius + _handleHitSlop) return i;
    }
    return null;
  }

  bool _hitTestPlayhead(double localX, double width) {
    final f = widget.playheadFraction;
    if (f == null) return false;
    final phX = _fullToLocal(f, width);
    if (phX < -16 || phX > width + 16) return false;
    return (localX - phX).abs() <= 16;
  }

  void _addSplitAt(double fraction) {
    final minGap = _minSplitGap;
    if (fraction <= minGap || fraction >= 1.0 - minGap) return;
    for (final p in widget.splitPoints) {
      if ((fraction - p).abs() < minGap) return;
    }
    if (isNearRangeEdge(fraction, widget.excludedRanges, minGap)) return;
    HapticFeedback.lightImpact();
    widget.onSplitPointsChanged([...widget.splitPoints, fraction]);
  }

  void _moveSplit(int sortedIndex, double newFraction) {
    final sorted = _sorted;
    final oldValue = sorted[sortedIndex];

    final minGap = _minSplitGap;
    final minVal = sortedIndex == 0 ? minGap : sorted[sortedIndex - 1] + minGap;
    final maxVal = sortedIndex == sorted.length - 1
        ? 1.0 - minGap
        : sorted[sortedIndex + 1] - minGap;
    // On a recording shorter than twice the floor there is no legal position at
    // all, and `clamp` throws on inverted bounds. Hold the handle silently.
    if (maxVal < minVal) return;
    final clamped = keepClearOfRangeEdges(
      newFraction.clamp(minVal, maxVal),
      oldValue,
      widget.excludedRanges,
      minGap,
    );
    if (clamped < minVal || clamped > maxVal) return;

    final updated = [...widget.splitPoints];
    final idx = updated.indexOf(oldValue);
    if (idx >= 0) updated[idx] = clamped;
    widget.onSplitPointsChanged(updated);
  }

  void _removeSplit(int sortedIndex) {
    final sorted = _sorted;
    if (sortedIndex < 0 || sortedIndex >= sorted.length) return;
    HapticFeedback.mediumImpact();
    final val = sorted[sortedIndex];
    final updated = [...widget.splitPoints];
    updated.remove(val);
    widget.onSplitPointsChanged(updated);
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final totalHeight = _waveformHeight + kTrimWaveformTop;

    return Semantics(
      label: AppLocalizations.of(context).a11y_splitWaveform,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final totalWidth = constraints.maxWidth;

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (details) {
              final x = details.localPosition.dx;
              if (_hitTestMarker(x, totalWidth) != null) return;
              final fraction = _localToFull(x, totalWidth).clamp(0.0, 1.0);
              if (widget.onSeekAndPlay != null) {
                widget.onSeekAndPlay!(fraction);
              } else if (widget.onPlayheadSeek != null) {
                widget.onPlayheadSeek!(fraction);
              }
            },
            onLongPressStart: (details) {
              if (!widget.allowSplit) return;
              final x = details.localPosition.dx;
              final hit = _hitTestMarker(x, totalWidth);
              if (hit != null) {
                _removeSplit(hit);
              } else {
                _addSplitAt(_localToFull(x, totalWidth));
              }
            },
            onScaleStart: (details) {
              if (details.pointerCount == 1) {
                _draggingIndex = _hitTestMarker(
                  details.localFocalPoint.dx,
                  totalWidth,
                );
                if (_draggingIndex != null) {
                  HapticFeedback.selectionClick();
                } else if (widget.onPlayheadSeek != null &&
                    _hitTestPlayhead(details.localFocalPoint.dx, totalWidth)) {
                  _draggingPlayhead = true;
                  HapticFeedback.selectionClick();
                }
              } else {
                _draggingIndex = null;
                _draggingPlayhead = false;
              }
            },
            onScaleUpdate: (details) {
              if (_draggingIndex != null) {
                final fullFraction = _localToFull(
                  details.localFocalPoint.dx.clamp(0.0, totalWidth),
                  totalWidth,
                );
                _moveSplit(_draggingIndex!, fullFraction.clamp(0.0, 1.0));
                return;
              }

              if (_draggingPlayhead && widget.onPlayheadSeek != null) {
                final fullFraction = _localToFull(
                  details.localFocalPoint.dx.clamp(0.0, totalWidth),
                  totalWidth,
                );
                widget.onPlayheadSeek!(fullFraction.clamp(0.0, 1.0));
                return;
              }
            },
            onScaleEnd: (_) {
              _draggingIndex = null;
              _draggingPlayhead = false;
            },
            child: SizedBox(
              height: totalHeight,
              width: totalWidth,
              child: CustomPaint(
                size: Size(totalWidth, totalHeight),
                painter: _SplitWaveformPainter(
                  bars: widget.bars,
                  splitPoints: _sorted,
                  excludedSegments: widget.excludedSegments,
                  playheadFraction: widget.playheadFraction,
                  dimColor: colors.card.withValues(alpha: 0.72),
                  accentColor: colors.accent,
                  barColor: isDark
                      ? colors.foreground.withValues(alpha: 0.18)
                      : colors.foreground.withValues(alpha: 0.12),
                  handleRadius: _handleRadius,
                  waveformHeight: _waveformHeight,
                  isDark: isDark,
                  foreground: colors.foreground,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SplitWaveformPainter extends CustomPainter {
  _SplitWaveformPainter({
    required this.bars,
    required this.splitPoints,
    required this.excludedSegments,
    required this.playheadFraction,
    required this.dimColor,
    required this.accentColor,
    required this.barColor,
    required this.handleRadius,
    required this.waveformHeight,
    required this.isDark,
    required this.foreground,
  });

  final List<double> bars;
  final List<double> splitPoints;
  final Set<int> excludedSegments;
  final double? playheadFraction;
  final Color dimColor;
  final Color accentColor;
  final Color barColor;
  final double handleRadius;
  final double waveformHeight;
  final bool isDark;
  final Color foreground;

  double _fullToLocal(double fullFraction, double width) {
    return fullFraction * width;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (bars.isEmpty) return;

    const waveTop = kTrimWaveformTop;
    final waveBottom = waveTop + waveformHeight;
    final boundaries = [0.0, ...splitPoints, 1.0];

    final waveRect = RRect.fromRectAndRadius(
      Rect.fromLTRB(0, waveTop, size.width, waveBottom),
      const Radius.circular(RadiusScale.r12),
    );
    canvas.save();
    canvas.clipRRect(waveRect);

    final bgPaint = Paint()
      ..color = (isDark ? AppColors.white : AppColors.black).withValues(
        alpha: 0.04,
      )
      ..style = PaintingStyle.fill;
    canvas.drawRect(Rect.fromLTRB(0, waveTop, size.width, waveBottom), bgPaint);

    _drawBars(canvas, size, waveTop);

    canvas.restore();

    for (var i = 0; i < boundaries.length - 1; i++) {
      if (!excludedSegments.contains(i)) continue;
      canvas.drawRect(
        Rect.fromLTRB(
          _fullToLocal(boundaries[i], size.width),
          waveTop,
          _fullToLocal(boundaries[i + 1], size.width),
          waveBottom,
        ),
        Paint()..color = dimColor,
      );
    }

    for (var i = 0; i < splitPoints.length; i++) {
      final x = _fullToLocal(splitPoints[i], size.width);
      if (x < -handleRadius || x > size.width + handleRadius) continue;
      _drawSplitMarker(canvas, x, waveTop, waveBottom);
    }

    final ph = playheadFraction;
    if (ph != null && ph >= 0 && ph <= 1) {
      final x = _fullToLocal(ph, size.width);
      if (x >= -2 && x <= size.width + 2) {
        _drawPlayhead(canvas, x, waveTop, waveBottom);
      }
    }
  }

  void _drawBars(Canvas canvas, Size size, double waveTop) {
    final barCount = bars.length;
    if (barCount == 0) return;

    const firstBar = 0;
    final lastBar = barCount - 1;
    final stepWidth =
        size.width / ((lastBar - firstBar + 1).clamp(1, barCount));
    final barWidth = stepWidth * 0.6;

    final centerY = waveTop + waveformHeight / 2;
    const minBarHeight = 3.0;
    final maxBarHeight = waveformHeight - 12;

    for (var i = firstBar; i <= lastBar; i++) {
      final amplitude = bars[i].clamp(0.0, 1.0);
      final barHeight = minBarHeight + amplitude * maxBarHeight;
      final fractional = (i + 0.5) / barCount;
      final cx = _fullToLocal(fractional, size.width);
      final x = cx - barWidth / 2;
      final top = centerY - barHeight / 2;

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, top, barWidth, barHeight),
          Radius.circular(barWidth / 2),
        ),
        Paint()
          ..color = barColor
          ..style = PaintingStyle.fill,
      );
    }
  }

  void _drawSplitMarker(
    Canvas canvas,
    double x,
    double waveTop,
    double waveBottom,
  ) {
    final linePaint = Paint()
      ..color = (isDark ? AppColors.white : foreground).withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    const dashHeight = 4.0;
    const gapHeight = 3.0;
    var y = waveTop;
    while (y < waveBottom) {
      final end = (y + dashHeight).clamp(y, waveBottom);
      canvas.drawLine(Offset(x, y), Offset(x, end), linePaint);
      y += dashHeight + gapHeight;
    }

    final handleCenter = Offset(x, handleRadius);
    canvas.drawCircle(handleCenter, handleRadius, Paint()..color = accentColor);

    final gripPaint = Paint()
      ..color = (isDark ? AppColors.black : AppColors.white).withValues(
        alpha: 0.8,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(x - 3, handleRadius - 4),
      Offset(x - 3, handleRadius + 4),
      gripPaint,
    );
    canvas.drawLine(
      Offset(x + 3, handleRadius - 4),
      Offset(x + 3, handleRadius + 4),
      gripPaint,
    );
  }

  void _drawPlayhead(
    Canvas canvas,
    double x,
    double waveTop,
    double waveBottom,
  ) {
    final linePaint = Paint()
      ..color = foreground.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawLine(Offset(x, waveTop - 2), Offset(x, waveBottom), linePaint);

    final handleFill = Paint()
      ..color = foreground.withValues(alpha: 0.95)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(x, waveTop - 6), 5, handleFill);

    final handleStroke = Paint()
      ..color = (isDark ? AppColors.black : AppColors.white).withValues(
        alpha: 0.9,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(Offset(x, waveTop - 6), 5, handleStroke);
  }

  @override
  bool shouldRepaint(covariant _SplitWaveformPainter oldDelegate) {
    return oldDelegate.bars != bars ||
        oldDelegate.splitPoints != splitPoints ||
        oldDelegate.excludedSegments != excludedSegments ||
        oldDelegate.playheadFraction != playheadFraction ||
        oldDelegate.dimColor != dimColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.isDark != isDark;
  }
}
