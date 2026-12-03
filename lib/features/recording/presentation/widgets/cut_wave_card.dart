import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/widgets/app_selector.dart';
import '../../../../shared/widgets/app_tile.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/waveform_visualizer.dart';

const _zooms = [1, 2, 4];
const _bandHeight = 72.0;
const _waveHeight = 56.0;
const _waveOpacity = 0.75;
const _playheadWidth = 2.0;
const _playheadReach = 4.0;
const _barPitch = 6.0;
const _seekStep = 0.05;
const _selectorWidth = 200.0;

List<double> _peaksForWidth(List<double> bars, double width) {
  final count = math.min(bars.length, (width / _barPitch).floor());
  if (count <= 0) return const [];
  return [
    for (var i = 0; i < count; i++)
      bars
          .sublist(i * bars.length ~/ count, (i + 1) * bars.length ~/ count)
          .reduce(math.max),
  ];
}

String _percent(double f) => '${(f.clamp(0.0, 1.0) * 100).round()}%';

class CutWaveCard extends StatefulWidget {
  const CutWaveCard({
    super.key,
    required this.bars,
    required this.playheadFraction,
    required this.onSeek,
    required this.total,
    required this.start,
    required this.end,
    required this.kept,
  });

  final List<double> bars;
  final double playheadFraction;
  final ValueChanged<double> onSeek;
  final Duration total;
  final double start;
  final double end;
  final Duration kept;

  @override
  State<CutWaveCard> createState() => _CutWaveCardState();
}

class _CutWaveCardState extends State<CutWaveCard> {
  final _scroll = ScrollController();
  int _zoomIndex = 0;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _keepPlayheadInView(double viewport) {
    if (!_scroll.hasClients) return;
    final content = viewport * _zooms[_zoomIndex];
    final x = widget.playheadFraction * content;
    if (x >= _scroll.offset && x <= _scroll.offset + viewport) return;
    _scroll.jumpTo((x - viewport / 2).clamp(0.0, content - viewport));
  }

  void _seekBy(double step) =>
      widget.onSeek((widget.playheadFraction + step).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final meta = Theme.of(
      context,
    ).textTheme.bodyMedium!.copyWith(color: colors.secondary);
    final clock = Theme.of(context).textTheme.bodySmall!.copyWith(
      color: colors.secondary,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    Duration at(double f) =>
        Duration(milliseconds: (f * widget.total.inMilliseconds).round());
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final lookCloser = Row(
      spacing: 8,
      children: [
        BrushSign(Sign.search, size: 15, color: colors.secondary),
        Flexible(child: Text(l10n.trim_lookCloser, style: meta)),
      ],
    );
    final selector = Semantics(
      container: true,
      label: l10n.trim_lookCloserGroup,
      child: AppSelector(
        compact: true,
        labels: [for (final z in _zooms) l10n.trim_zoomLevel(z)],
        selectedIndex: _zoomIndex,
        onChanged: (index) => setState(() => _zoomIndex = index),
      ),
    );

    return AppTile(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
      child: Column(
        spacing: 14,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            container: true,
            slider: true,
            value: _percent(widget.playheadFraction),
            increasedValue: _percent(widget.playheadFraction + _seekStep),
            decreasedValue: _percent(widget.playheadFraction - _seekStep),
            onIncrease: () => _seekBy(_seekStep),
            onDecrease: () => _seekBy(-_seekStep),
            excludeSemantics: true,
            child: SizedBox(
              height: _bandHeight,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final viewport = constraints.maxWidth;
                  final content = viewport * _zooms[_zoomIndex];
                  final peaks = _peaksForWidth(widget.bars, content);
                  final shown = rtl ? peaks.reversed.toList() : peaks;
                  WidgetsBinding.instance.addPostFrameCallback(
                    (_) => _keepPlayheadInView(viewport),
                  );
                  return SingleChildScrollView(
                    controller: _scroll,
                    scrollDirection: Axis.horizontal,
                    physics: const NeverScrollableScrollPhysics(),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapUp: (details) {
                        final fromStart = details.localPosition.dx / content;
                        widget.onSeek(rtl ? 1 - fromStart : fromStart);
                      },
                      child: SizedBox(
                        width: content,
                        height: _bandHeight,
                        child: Stack(
                          children: [
                            Positioned(
                              top: (_bandHeight - _waveHeight) / 2,
                              left: 0,
                              right: 0,
                              child: Opacity(
                                opacity: _waveOpacity,
                                child: WaveformVisualizer(
                                  amplitudes: shown,
                                  fillWidth: true,
                                  height: _waveHeight,
                                  barColor: colors.primary,
                                ),
                              ),
                            ),
                            PositionedDirectional(
                              start:
                                  widget.playheadFraction * content -
                                  _playheadWidth / 2,
                              top:
                                  (_bandHeight - _waveHeight) / 2 -
                                  _playheadReach,
                              bottom:
                                  (_bandHeight - _waveHeight) / 2 -
                                  _playheadReach,
                              width: _playheadWidth,
                              child: ColoredBox(color: colors.primary),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 18),
            child: Row(
              spacing: 8,
              children: [
                Expanded(
                  child: Text(
                    l10n.trim_cutStart(formatClock(at(widget.start))),
                    style: clock,
                  ),
                ),
                Flexible(
                  child: Text(
                    l10n.trim_cutKeeps(formatClock(widget.kept)),
                    style: clock.copyWith(
                      color: colors.foreground,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                Expanded(
                  child: Text(
                    l10n.trim_cutEnd(formatClock(at(widget.end))),
                    style: clock,
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Row(
              spacing: 8,
              children: [
                Flexible(child: lookCloser),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: _selectorWidth,
                      ),
                      child: selector,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
