// ignore_for_file: only_kit_pieces
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/hand_cut_rect.dart';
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
    this.playingSegment,
    this.excludedSegments = const {},
    this.excludedRanges = const [],
    this.allowSplit = true,
    this.playheadFraction,
    this.onPlayheadSeek,
    this.onSeekAndPlay,
    this.zoom = 1.0,
    this.panFraction = 0.0,
    this.onZoomPanChanged,
    this.maxZoom = 16.0,
    this.stretch,
  });

  final List<double> bars;
  final List<double> splitPoints;

  /// The recording's full length, used to express the minimum-segment floor in
  /// time instead of as a fraction of the file (ENG-66).
  final Duration totalDuration;
  final ValueChanged<List<double>> onSplitPointsChanged;
  final int? playingSegment;
  final Set<int> excludedSegments;
  final List<ExcludedRange> excludedRanges;
  final bool allowSplit;
  final double? playheadFraction;
  final ValueChanged<double>? onPlayheadSeek;
  final ValueChanged<double>? onSeekAndPlay;
  final double zoom;
  final double panFraction;
  final ValueChanged<({double zoom, double panFraction})>? onZoomPanChanged;
  final double maxZoom;
  final ({double start, double end})? stretch;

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
  double? _dragFocalStartX;
  double _initialPanFraction = 0.0;
  double _initialZoom = 1.0;

  List<double> get _sorted => [...widget.splitPoints]..sort();

  double _localToFull(double localX, double width) {
    return widget.panFraction + (localX / width) / widget.zoom;
  }

  double _fullToLocal(double fullFraction, double width) {
    return (fullFraction - widget.panFraction) * widget.zoom * width;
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

  void _emitZoomPan(double zoom, double panFraction) {
    final maxPan = (1.0 - 1.0 / zoom).clamp(0.0, 1.0);
    final clampedPan = panFraction.clamp(0.0, maxPan);
    widget.onZoomPanChanged?.call((zoom: zoom, panFraction: clampedPan));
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
              _dragFocalStartX = details.localFocalPoint.dx;
              _initialPanFraction = widget.panFraction;
              _initialZoom = widget.zoom;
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
              if (details.pointerCount >= 2) {
                final newZoom = (_initialZoom * details.scale).clamp(
                  1.0,
                  widget.maxZoom,
                );
                final focalX = details.localFocalPoint.dx / totalWidth;
                final fullAtFocal = _initialPanFraction + focalX / _initialZoom;
                final newPan = fullAtFocal - focalX / newZoom;
                _emitZoomPan(newZoom, newPan);
                return;
              }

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

              if (widget.zoom > 1.0 && _dragFocalStartX != null) {
                final dx = details.localFocalPoint.dx - _dragFocalStartX!;
                final panDelta = -dx / (totalWidth * _initialZoom);
                _emitZoomPan(_initialZoom, _initialPanFraction + panDelta);
              }
            },
            onScaleEnd: (_) {
              _draggingIndex = null;
              _draggingPlayhead = false;
              _dragFocalStartX = null;
            },
            child: SizedBox(
              height: totalHeight,
              width: totalWidth,
              child: CustomPaint(
                size: Size(totalWidth, totalHeight),
                painter: _SplitWaveformPainter(
                  bars: widget.bars,
                  splitPoints: _sorted,
                  playingSegment: widget.playingSegment,
                  excludedSegments: widget.excludedSegments,
                  excludedRanges: widget.excludedRanges,
                  playheadFraction: widget.playheadFraction,
                  zoom: widget.zoom,
                  panFraction: widget.panFraction,
                  stretch: widget.stretch,
                  stretchColor: colors.stretch,
                  accentColor: colors.accent,
                  barColor: isDark
                      ? colors.foreground.withValues(alpha: 0.18)
                      : colors.foreground.withValues(alpha: 0.12),
                  selectedBarColor: colors.accent,
                  errorColor: colors.error,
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
    required this.playingSegment,
    required this.excludedSegments,
    required this.excludedRanges,
    required this.playheadFraction,
    required this.zoom,
    required this.panFraction,
    required this.stretch,
    required this.stretchColor,
    required this.accentColor,
    required this.barColor,
    required this.selectedBarColor,
    required this.errorColor,
    required this.handleRadius,
    required this.waveformHeight,
    required this.isDark,
    required this.foreground,
  });

  final List<double> bars;
  final List<double> splitPoints;
  final int? playingSegment;
  final Set<int> excludedSegments;
  final List<ExcludedRange> excludedRanges;
  final double? playheadFraction;
  final double zoom;
  final double panFraction;
  final ({double start, double end})? stretch;
  final Color stretchColor;
  final Color accentColor;
  final Color barColor;
  final Color selectedBarColor;
  final Color errorColor;
  final double handleRadius;
  final double waveformHeight;
  final bool isDark;
  final Color foreground;

  double _fullToLocal(double fullFraction, double width) {
    return (fullFraction - panFraction) * zoom * width;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (bars.isEmpty) return;

    const waveTop = kTrimWaveformTop;
    final waveBottom = waveTop + waveformHeight;
    final boundaries = [0.0, ...splitPoints, 1.0];
    final segmentCount = boundaries.length - 1;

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

    _drawSegmentTints(
      canvas,
      size,
      waveTop,
      waveBottom,
      boundaries,
      segmentCount,
    );

    _drawStretch(canvas, size, waveTop);

    _drawBars(canvas, size, waveTop, waveBottom, boundaries, segmentCount);

    canvas.restore();

    for (var i = 0; i < segmentCount; i++) {
      if (!excludedSegments.contains(i)) continue;
      _drawExcludedHatch(
        canvas,
        size,
        waveTop,
        waveBottom,
        boundaries[i],
        boundaries[i + 1],
      );
    }
    for (final r in excludedRanges) {
      _drawExcludedHatch(
        canvas,
        size,
        waveTop,
        waveBottom,
        r.startFraction,
        r.endFraction,
        fill: true,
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

    if (splitPoints.isNotEmpty) {
      for (var i = 0; i < segmentCount; i++) {
        final left = _fullToLocal(boundaries[i], size.width);
        final right = _fullToLocal(boundaries[i + 1], size.width);
        final segWidth = right - left;
        if (segWidth < 28) continue;
        if (right < 0 || left > size.width) continue;

        final isExcluded = excludedSegments.contains(i);

        final label = '${i + 1}';
        final tp = TextPainter(
          text: TextSpan(
            text: label,
            style: TextStyle(
              color: isExcluded
                  ? errorColor.withValues(alpha: 0.5)
                  : accentColor.withValues(alpha: 0.6),
              fontSize: 11,
              fontWeight: FontWeight.w700,
              decoration: isExcluded
                  ? TextDecoration.lineThrough
                  : TextDecoration.none,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();

        final centerX = left + (segWidth - tp.width) / 2;
        tp.paint(
          canvas,
          Offset(
            centerX.clamp(4.0, size.width - tp.width - 4),
            waveBottom - tp.height - 6,
          ),
        );
      }
    }
  }

  void _drawExcludedHatch(
    Canvas canvas,
    Size size,
    double waveTop,
    double waveBottom,
    double startFraction,
    double endFraction, {
    bool fill = false,
  }) {
    final left = _fullToLocal(startFraction, size.width);
    final right = _fullToLocal(endFraction, size.width);
    if (right < 0 || left > size.width) return;

    final tint = Paint()
      ..color = errorColor.withValues(alpha: isDark ? 0.15 : 0.08);
    final crossPaint = Paint()
      ..color = errorColor.withValues(alpha: isDark ? 0.2 : 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.save();
    canvas.clipRect(Rect.fromLTRB(left, waveTop, right, waveBottom));
    if (fill) {
      canvas.drawRect(Rect.fromLTRB(left, waveTop, right, waveBottom), tint);
    }
    const spacing = 10.0;
    final totalSpan = (right - left) + (waveBottom - waveTop);
    for (var d = 0.0; d < totalSpan; d += spacing) {
      canvas.drawLine(
        Offset(left + d, waveTop),
        Offset(left + d - (waveBottom - waveTop), waveBottom),
        crossPaint,
      );
    }
    canvas.restore();
  }

  void _drawSegmentTints(
    Canvas canvas,
    Size size,
    double waveTop,
    double waveBottom,
    List<double> boundaries,
    int segmentCount,
  ) {
    for (var i = 0; i < segmentCount; i++) {
      final left = _fullToLocal(boundaries[i], size.width);
      final right = _fullToLocal(boundaries[i + 1], size.width);
      if (right < 0 || left > size.width) continue;

      final isExcluded = excludedSegments.contains(i);
      final isPlaying = playingSegment == i;
      final isEven = i.isEven;

      Color tint;
      if (isExcluded) {
        tint = errorColor.withValues(alpha: isDark ? 0.15 : 0.08);
      } else if (isPlaying) {
        tint = accentColor.withValues(alpha: isDark ? 0.22 : 0.14);
      } else if (isEven) {
        tint = accentColor.withValues(alpha: isDark ? 0.08 : 0.05);
      } else {
        tint = accentColor.withValues(alpha: isDark ? 0.14 : 0.09);
      }

      canvas.drawRect(
        Rect.fromLTRB(left, waveTop, right, waveBottom),
        Paint()..color = tint,
      );
    }
  }

  void _drawStretch(Canvas canvas, Size size, double waveTop) {
    final range = stretch;
    if (range == null) return;
    final left = _fullToLocal(range.start, size.width);
    final right = _fullToLocal(range.end, size.width);
    canvas.save();
    canvas.translate(left, waveTop);
    HandCutRectPainter(fill: stretchColor, radius: RadiusScale.r8).paint(
      canvas,
      Size((right - left).clamp(0.0, double.infinity), waveformHeight),
    );
    canvas.restore();
  }

  void _drawBars(
    Canvas canvas,
    Size size,
    double waveTop,
    double waveBottom,
    List<double> boundaries,
    int segmentCount,
  ) {
    final barCount = bars.length;
    if (barCount == 0) return;

    final viewportStart = panFraction;
    final viewportEnd = panFraction + 1.0 / zoom;
    final firstBar = (viewportStart * barCount).floor().clamp(0, barCount - 1);
    final lastBar = (viewportEnd * barCount).ceil().clamp(0, barCount - 1);

    final visibleSpan = viewportEnd - viewportStart;
    if (visibleSpan <= 0) return;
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

      int? segIndex;
      for (var s = 0; s < segmentCount; s++) {
        if (fractional >= boundaries[s] && fractional <= boundaries[s + 1]) {
          segIndex = s;
          break;
        }
      }

      final isExcluded =
          segIndex != null && excludedSegments.contains(segIndex);
      final isPlaying = segIndex != null && playingSegment == segIndex;

      Color barClr;
      if (isExcluded) {
        barClr = errorColor.withValues(alpha: isDark ? 0.25 : 0.2);
      } else if (isPlaying) {
        barClr = selectedBarColor;
      } else {
        barClr = barColor;
      }

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, top, barWidth, barHeight),
          Radius.circular(barWidth / 2),
        ),
        Paint()
          ..color = barClr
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
        oldDelegate.playingSegment != playingSegment ||
        oldDelegate.excludedSegments != excludedSegments ||
        oldDelegate.excludedRanges != excludedRanges ||
        oldDelegate.playheadFraction != playheadFraction ||
        oldDelegate.zoom != zoom ||
        oldDelegate.panFraction != panFraction ||
        oldDelegate.stretch != stretch ||
        oldDelegate.stretchColor != stretchColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.isDark != isDark;
  }
}
