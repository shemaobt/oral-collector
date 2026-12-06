import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/widgets/waveform_visualizer.dart';
import '../excluded_range.dart';
import '../trim_edit_decision.dart';
import 'cut_wave_card.dart' show DashPainter, peaksForWidth;

const _bandHeight = 96.0;
const _waveHeight = 76.0;
const _waveOpacity = 0.75;
const _dimOpacity = 0.72;
const _lineReach = 6.0;
const _lineWidth = 2.0;
const _areaWidth = 22.0;
const _labelHeight = 18.0;
const _timeWidth = 60.0;
const _timeGap = 4.0;
const _bandTop = _labelHeight + 10;
const _height = _bandTop + _bandHeight + 10 + _labelHeight;

class TrimWaveform extends StatefulWidget {
  const TrimWaveform({
    super.key,
    required this.bars,
    required this.splitPoints,
    required this.totalDuration,
    required this.onSplitPointsChanged,
    this.excludedSegments = const {},
    this.excludedRanges = const [],
    this.playheadFraction,
    this.onPlayheadSeek,
    this.onSeekAndPlay,
    this.chosenPart,
  });

  final List<double> bars;
  final List<double> splitPoints;

  /// The recording's full length, used to express the minimum-segment floor in
  /// time instead of as a fraction of the file (ENG-66).
  final Duration totalDuration;
  final ValueChanged<List<double>> onSplitPointsChanged;
  final Set<int> excludedSegments;
  final List<ExcludedRange> excludedRanges;
  final double? playheadFraction;
  final ValueChanged<double>? onPlayheadSeek;
  final ValueChanged<double>? onSeekAndPlay;
  final int? chosenPart;

  @override
  State<TrimWaveform> createState() => _TrimWaveformState();
}

class _TrimWaveformState extends State<TrimWaveform> {
  double get _minSplitGap => minSplitGapFraction(widget.totalDuration);

  int? _draggingIndex;
  bool _draggingPlayhead = false;

  List<double> get _sorted => [...widget.splitPoints]..sort();

  bool get _rtl => Directionality.of(context) == TextDirection.rtl;

  double _along(double x, double width) => _rtl ? width - x : x;

  double _localToFull(double localX, double width) {
    return localX / width;
  }

  double _fullToLocal(double fullFraction, double width) {
    return fullFraction * width;
  }

  int? _hitTestMarker(double localX, double width) {
    final sorted = _sorted;
    double distance(int i) => (localX - _fullToLocal(sorted[i], width)).abs();
    int? nearest;
    for (var i = 0; i < sorted.length; i++) {
      if (distance(i) <= _areaWidth / 2 &&
          (nearest == null || distance(i) < distance(nearest))) {
        nearest = i;
      }
    }
    return nearest;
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

    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = constraints.maxWidth;
        double at(Offset local) => _along(local.dx, totalWidth);

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          dragStartBehavior: DragStartBehavior.down,
          onTapUp: (details) {
            final x = at(details.localPosition);
            if (_hitTestMarker(x, totalWidth) != null) return;
            final fraction = _localToFull(x, totalWidth).clamp(0.0, 1.0);
            if (widget.onSeekAndPlay != null) {
              widget.onSeekAndPlay!(fraction);
            } else if (widget.onPlayheadSeek != null) {
              widget.onPlayheadSeek!(fraction);
            }
          },
          onLongPressStart: (details) {
            final x = at(details.localPosition);
            final hit = _hitTestMarker(x, totalWidth);
            if (hit != null) {
              _removeSplit(hit);
            } else {
              _addSplitAt(_localToFull(x, totalWidth));
            }
          },
          onHorizontalDragStart: (details) {
            final x = at(details.localPosition);
            setState(() => _draggingIndex = _hitTestMarker(x, totalWidth));
            _draggingPlayhead =
                _draggingIndex == null &&
                widget.onPlayheadSeek != null &&
                _hitTestPlayhead(x, totalWidth);
            if (_draggingIndex != null || _draggingPlayhead) {
              HapticFeedback.selectionClick();
            }
          },
          onHorizontalDragUpdate: (details) {
            final fraction = _localToFull(
              at(details.localPosition).clamp(0.0, totalWidth),
              totalWidth,
            );
            if (_draggingIndex != null) {
              _moveSplit(_draggingIndex!, fraction);
            } else if (_draggingPlayhead) {
              widget.onPlayheadSeek!(fraction);
            }
          },
          onHorizontalDragEnd: (_) {
            setState(() => _draggingIndex = null);
            _draggingPlayhead = false;
          },
          child: _wave(colors, totalWidth),
        );
      },
    );
  }

  Set<double> _timesThatFit(
    double width,
    TextStyle style,
    String Function(double) clock,
  ) {
    (double, double) span(double point) {
      final painter = TextPainter(
        text: TextSpan(text: clock(point), style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final half = painter.width / 2;
      painter.dispose();
      final centre =
          (_fullToLocal(point, width) - _timeWidth / 2).clamp(
            0.0,
            width - _timeWidth,
          ) +
          _timeWidth / 2;
      return (centre - half, centre + half);
    }

    final dragged = _draggingIndex;
    final held = dragged == null ? null : _sorted.elementAtOrNull(dragged);
    final taken = <double, (double, double)>{};
    for (final point in [?held, ..._sorted.where((p) => p != held)]) {
      final (left, right) = span(point);
      final fits = taken.values.every(
        (t) => right + _timeGap <= t.$1 || left >= t.$2 + _timeGap,
      );
      if (fits) taken[point] = (left, right);
    }
    return taken.keys.toSet();
  }

  Widget _wave(AppColorSet colors, double width) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final sorted = _sorted;
    final boundaries = [0.0, ...sorted, 1.0];
    final playhead = widget.playheadFraction;
    final peaks = peaksForWidth(widget.bars, width);
    String clock(double fraction) =>
        formatClock(widget.totalDuration * fraction);
    final timeStyle = text.bodySmall!.copyWith(
      color: colors.foreground,
      fontWeight: FontWeight.w600,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final timed = _timesThatFit(width, timeStyle, clock);
    final chosen = widget.chosenPart;
    Widget over(double fraction, double itemWidth, Widget child) =>
        PositionedDirectional(
          start: _fullToLocal(fraction, width) - itemWidth / 2,
          width: itemWidth,
          top: _bandTop - _lineReach,
          height: _bandHeight + 2 * _lineReach,
          child: child,
        );

    return SizedBox(
      width: width,
      height: _height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (chosen != null && chosen < boundaries.length - 1)
            PositionedDirectional(
              start: _fullToLocal(boundaries[chosen], width),
              width: _fullToLocal(
                boundaries[chosen + 1] - boundaries[chosen],
                width,
              ),
              top: _bandTop,
              height: _bandHeight,
              child: ColoredBox(color: colors.stretch),
            ),
          Positioned(
            left: 0,
            right: 0,
            top: _bandTop + (_bandHeight - _waveHeight) / 2,
            child: Opacity(
              opacity: _waveOpacity,
              child: WaveformVisualizer(
                amplitudes: _rtl ? peaks.reversed.toList() : peaks,
                fillWidth: true,
                height: _waveHeight,
                barColor: colors.foreground,
              ),
            ),
          ),
          for (final i in widget.excludedSegments)
            if (i < boundaries.length - 1)
              PositionedDirectional(
                start: _fullToLocal(boundaries[i], width),
                width: _fullToLocal(boundaries[i + 1] - boundaries[i], width),
                top: _bandTop,
                height: _bandHeight,
                child: ColoredBox(
                  color: colors.card.withValues(alpha: _dimOpacity),
                ),
              ),
          for (final point in sorted) ...[
            if (timed.contains(point))
              PositionedDirectional(
                start: (_fullToLocal(point, width) - _timeWidth / 2).clamp(
                  0.0,
                  width - _timeWidth,
                ),
                width: _timeWidth,
                top: 0,
                height: _labelHeight,
                child: ExcludeSemantics(
                  child: Text(
                    clock(point),
                    textAlign: TextAlign.center,
                    style: timeStyle,
                  ),
                ),
              ),
            over(
              point,
              _areaWidth,
              Semantics(
                container: true,
                label: l10n.trim_divisionDrag(clock(point)),
                child: Center(
                  child: SizedBox(
                    width: _lineWidth,
                    height: double.infinity,
                    child: CustomPaint(painter: DashPainter(colors.foreground)),
                  ),
                ),
              ),
            ),
          ],
          if (sorted.isNotEmpty)
            for (var i = 0; i < boundaries.length - 1; i++)
              PositionedDirectional(
                start: _fullToLocal(boundaries[i], width),
                width: _fullToLocal(boundaries[i + 1] - boundaries[i], width),
                bottom: 0,
                height: _labelHeight,
                child: Text(
                  widget.excludedSegments.contains(i)
                      ? l10n.trim_partNumberOut(i + 1)
                      : l10n.trim_partNumber(i + 1),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: text.bodyMedium!.copyWith(
                    color: i == chosen ? colors.foreground : colors.secondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          if (playhead != null)
            over(playhead, _lineWidth, ColoredBox(color: colors.foreground)),
        ],
      ),
    );
  }
}
