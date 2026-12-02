import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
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

List<double> peaksForWidth(List<double> bars, double width) {
  final count = math.min(bars.length, (width / _barPitch).floor());
  if (count <= 0) return const [];
  return [
    for (var i = 0; i < count; i++)
      bars
          .sublist(i * bars.length ~/ count, (i + 1) * bars.length ~/ count)
          .reduce(math.max),
  ];
}

class CutWaveCard extends StatefulWidget {
  const CutWaveCard({
    super.key,
    required this.bars,
    required this.playheadFraction,
    required this.onSeek,
  });

  final List<double> bars;
  final double playheadFraction;
  final ValueChanged<double> onSeek;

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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final meta = Theme.of(
      context,
    ).textTheme.bodyMedium!.copyWith(fontSize: 15, color: colors.secondary);

    return AppTile(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
      child: Column(
        spacing: 14,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: _bandHeight,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final viewport = constraints.maxWidth;
                final content = viewport * _zooms[_zoomIndex];
                WidgetsBinding.instance.addPostFrameCallback(
                  (_) => _keepPlayheadInView(viewport),
                );
                return SingleChildScrollView(
                  controller: _scroll,
                  scrollDirection: Axis.horizontal,
                  physics: const NeverScrollableScrollPhysics(),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (details) =>
                        widget.onSeek(details.localPosition.dx / content),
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
                                amplitudes: peaksForWidth(widget.bars, content),
                                fillWidth: true,
                                height: _waveHeight,
                                barColor: colors.primary,
                              ),
                            ),
                          ),
                          Positioned(
                            left:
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
          Row(
            spacing: 8,
            children: [
              BrushSign(Sign.search, size: 15, color: colors.secondary),
              Text(l10n.trim_lookCloser, style: meta),
              const SizedBox(width: 6),
              Expanded(
                child: Semantics(
                  container: true,
                  label: l10n.trim_lookCloserGroup,
                  child: AppSelector(
                    labels: [for (final z in _zooms) l10n.trim_zoomLevel(z)],
                    selectedIndex: _zoomIndex,
                    onChanged: (index) => setState(() => _zoomIndex = index),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
