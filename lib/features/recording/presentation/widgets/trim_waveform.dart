import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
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
            child: _wave(colors, totalWidth),
          );
        },
      ),
    );
  }

  Widget _wave(AppColorSet colors, double width) {
    final boundaries = [0.0, ..._sorted, 1.0];
    final playhead = widget.playheadFraction;
    Widget line(double fraction, Widget child) => Positioned(
      left: _fullToLocal(fraction, width) - _lineWidth / 2,
      width: _lineWidth,
      top: 0,
      bottom: 0,
      child: child,
    );

    return SizedBox(
      width: width,
      height: _bandHeight + 2 * _lineReach,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: _lineReach + (_bandHeight - _waveHeight) / 2,
            child: Opacity(
              opacity: _waveOpacity,
              child: WaveformVisualizer(
                amplitudes: peaksForWidth(widget.bars, width),
                fillWidth: true,
                height: _waveHeight,
                barColor: colors.foreground,
              ),
            ),
          ),
          for (final i in widget.excludedSegments)
            if (i < boundaries.length - 1)
              Positioned(
                left: _fullToLocal(boundaries[i], width),
                width: _fullToLocal(boundaries[i + 1] - boundaries[i], width),
                top: _lineReach,
                height: _bandHeight,
                child: ColoredBox(
                  color: colors.card.withValues(alpha: _dimOpacity),
                ),
              ),
          for (final point in _sorted)
            line(point, CustomPaint(painter: DashPainter(colors.foreground))),
          if (playhead != null)
            line(playhead, ColoredBox(color: colors.foreground)),
        ],
      ),
    );
  }
}
