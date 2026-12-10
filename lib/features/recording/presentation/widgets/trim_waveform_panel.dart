import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/widgets/app_tile.dart';
import '../excluded_range.dart';
import 'cut_wave_card.dart' show LookCloser, WaveTimes, waveZooms;
import 'trim_waveform.dart';

class TrimWaveformPanel extends StatefulWidget {
  const TrimWaveformPanel({
    super.key,
    required this.waveformBars,
    required this.splitPoints,
    required this.totalDuration,
    required this.keptDuration,
    required this.onSplitPointsChanged,
    required this.excludedSegments,
    this.excludedRanges = const [],
    this.playheadFraction,
    this.onPlayheadSeek,
    this.onSeekAndPlay,
    this.chosenPart,
  });

  final List<double> waveformBars;
  final List<double> splitPoints;
  final Duration totalDuration;
  final Duration keptDuration;
  final ValueChanged<List<double>> onSplitPointsChanged;
  final Set<int> excludedSegments;
  final List<ExcludedRange> excludedRanges;
  final double? playheadFraction;
  final ValueChanged<double>? onPlayheadSeek;
  final ValueChanged<double>? onSeekAndPlay;
  final int? chosenPart;

  @override
  State<TrimWaveformPanel> createState() => _TrimWaveformPanelState();
}

class _TrimWaveformPanelState extends State<TrimWaveformPanel> {
  final _scroll = ScrollController();
  int _zoomIndex = 0;
  bool _held = false;

  @override
  void didUpdateWidget(TrimWaveformPanel old) {
    super.didUpdateWidget(old);
    if (old.playheadFraction != widget.playheadFraction) _followPlayhead();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _followPlayhead() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final playhead = widget.playheadFraction;
    if (_held || playhead == null || !_scroll.hasClients) return;
    final position = _scroll.position;
    final viewport = position.viewportDimension;
    final x = playhead * (position.maxScrollExtent + viewport);
    if (x >= position.pixels && x <= position.pixels + viewport) return;
    _scroll.jumpTo((x - viewport / 2).clamp(0.0, position.maxScrollExtent));
  });

  @override
  Widget build(BuildContext context) {
    final total = formatClock(widget.totalDuration);
    return AppTile(
      padding: const EdgeInsets.fromLTRB(18, SpacingScale.s16, 18, 14),
      child: Column(
        spacing: 10,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              controller: _scroll,
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              child: Listener(
                onPointerDown: (_) => _held = true,
                onPointerUp: (_) => _held = false,
                onPointerCancel: (_) => _held = false,
                child: SizedBox(
                  width: constraints.maxWidth * waveZooms[_zoomIndex],
                  child: TrimWaveform(
                    bars: widget.waveformBars,
                    splitPoints: widget.splitPoints,
                    totalDuration: widget.totalDuration,
                    onSplitPointsChanged: widget.onSplitPointsChanged,
                    excludedSegments: widget.excludedSegments,
                    excludedRanges: widget.excludedRanges,
                    playheadFraction: widget.playheadFraction,
                    onPlayheadSeek: widget.onPlayheadSeek,
                    onSeekAndPlay: widget.onSeekAndPlay,
                    chosenPart: widget.chosenPart,
                  ),
                ),
              ),
            ),
          ),
          WaveTimes(
            start: formatClock(Duration.zero),
            middle: AppLocalizations.of(
              context,
            ).trim_keptOfTotal(formatClock(widget.keptDuration), total),
            end: total,
            inset: 0,
          ),
          Padding(
            padding: const EdgeInsets.only(top: SpacingScale.s4),
            child: LookCloser(
              selected: _zoomIndex,
              onChanged: (index) {
                setState(() => _zoomIndex = index);
                _followPlayhead();
              },
            ),
          ),
        ],
      ),
    );
  }
}
