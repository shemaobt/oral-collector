import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/widgets/app_selector.dart';
import '../../../../shared/widgets/app_tile.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/waveform_visualizer.dart';
import '../exclude_range_draft.dart';
import '../excluded_range.dart';
import '../trim_edit_decision.dart';
import 'exclude_range_handles.dart';

const Key kCutStartDiscKey = Key('cut_start_disc');
const Key kCutEndDiscKey = Key('cut_end_disc');
const Key kStretchStartDiscKey = Key('stretch_start_disc');
const Key kStretchEndDiscKey = Key('stretch_end_disc');

const waveZooms = [1, 2, 4];
const _bandHeight = 72.0;
const _waveHeight = 56.0;
const _waveOpacity = 0.75;
const _playheadWidth = 2.0;
const _playheadReach = 4.0;
const _barPitch = 6.0;
const _seekStep = 0.05;
const _selectorWidth = 200.0;
const _inset = 16.0;
const _screenMargin = 16.0;
const _lineReach = 4.0;
const _discBelow = 18.0;
const _dimOpacity = 0.72;
const _areaHeight = _lineReach + _bandHeight + _discBelow;
const _discGap = kRangeDiscSize + 2;
const _dashWidth = 2.0;
const _dash = 4.0;
const _edgeScrollSpeed = 600.0;
const _backStrip = 24.0;

typedef _DiscSpot = ({double centre, double left, double width});
typedef WavePart = ({double start, double end, bool out});

class _GrabbingDrag extends HorizontalDragGestureRecognizer {
  double screenWidth = 0;

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    final x = event.position.dx;
    if (x < _backStrip || x > screenWidth - _backStrip) {
      resolve(GestureDisposition.accepted);
    }
  }
}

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
    this.kept = Duration.zero,
    this.onStartChanged,
    this.onEndChanged,
    this.marking,
    this.markedLength = Duration.zero,
    this.onMarkingChanged,
    this.takenOut = const [],
    this.parts = const [],
  });

  final List<double> bars;
  final double playheadFraction;
  final ValueChanged<double> onSeek;
  final Duration total;
  final double start;
  final double end;
  final Duration kept;
  final ValueChanged<double>? onStartChanged;
  final ValueChanged<double>? onEndChanged;
  final ExcludeRangeDraft? marking;
  final Duration markedLength;
  final ValueChanged<ExcludeRangeDraft>? onMarkingChanged;
  final List<ExcludedRange> takenOut;
  final List<WavePart> parts;

  @override
  State<CutWaveCard> createState() => _CutWaveCardState();
}

class _CutWaveCardState extends State<CutWaveCard>
    with SingleTickerProviderStateMixin {
  final _scroll = ScrollController();
  final _content = GlobalKey();
  final _viewport = GlobalKey();
  late final Ticker _edgeScroll = createTicker(_scrollAtEdge);
  Duration _lastTick = Duration.zero;
  Offset _finger = Offset.zero;
  VoidCallback? _followFinger;
  bool _pinned = false;
  Key? _activeDisc;
  double _activeFraction = 0;
  int _zoomIndex = 0;
  double _grab = 0;
  bool _framed = false;

  @override
  void dispose() {
    _edgeScroll.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _keepPlayheadInView(double viewport) {
    if (!_scroll.hasClients || _edgeScroll.isActive) return;
    final content = viewport * waveZooms[_zoomIndex];
    final marking = widget.marking;
    if (marking == null) _framed = false;
    if (marking != null && !_framed) {
      _framed = true;
      _frame(marking, content, viewport);
    }
    if (marking != null) return;
    final x = widget.playheadFraction * content;
    final seen = x >= _scroll.offset && x <= _scroll.offset + viewport;
    if (seen) _pinned = false;
    if (seen || _pinned) return;
    _scroll.jumpTo((x - viewport / 2).clamp(0.0, content - viewport));
  }

  void _frame(ExcludeRangeDraft m, double content, double viewport) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final offset = _scroll.offset;
    final a = _lineX(m.start, content, viewport, rtl, offset);
    final b = _lineX(m.end, content, viewport, rtl, offset);
    final near = _inset + kRangeTouchSize;
    final far = _inset + viewport - kRangeTouchSize;
    final double shift;
    if ((a - b).abs() > far - near) {
      shift = (rtl ? far : near) - a;
    } else if (math.min(a, b) >= near && math.max(a, b) <= far) {
      shift = 0;
    } else {
      shift = _inset + viewport / 2 - (a + b) / 2;
    }
    _scroll.jumpTo(
      (offset + (rtl ? shift : -shift)).clamp(0.0, content - viewport),
    );
    setState(() {});
  }

  double _lineX(
    double fraction,
    double content,
    double viewport,
    bool rtl, [
    double? offset,
  ]) {
    final fromStart =
        fraction * content -
        (offset ?? (_scroll.hasClients ? _scroll.offset : 0.0));
    return (rtl ? viewport - fromStart : fromStart) + _inset;
  }

  double _fractionAt(Offset global, bool rtl) {
    final box = _content.currentContext!.findRenderObject()! as RenderBox;
    final view = _viewport.currentContext!.findRenderObject()! as RenderBox;
    final left = view.localToGlobal(Offset.zero).dx;
    final x = global.dx.clamp(left, left + view.size.width);
    final f = box.globalToLocal(Offset(x, global.dy)).dx / box.size.width;
    return rtl ? 1 - f : f;
  }

  void _scrollAtEdge(Duration elapsed) {
    final seconds = (elapsed - _lastTick).inMicroseconds / 1e6;
    _lastTick = elapsed;
    final box = _viewport.currentContext!.findRenderObject()! as RenderBox;
    final left = box.localToGlobal(Offset.zero).dx;
    final x = _finger.dx - left;
    final zone = kRangeTouchSize;
    final push = x > box.size.width - zone
        ? (x - (box.size.width - zone)) / zone
        : x < zone
        ? (x - zone) / zone
        : 0.0;
    if (push == 0) return;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final width = box.size.width;
    final line =
        _lineX(_activeFraction, width * waveZooms[_zoomIndex], width, rtl) -
        _inset;
    if (push > 0 ? line < width - 2 * zone : line > 2 * zone) return;
    final delta = push.clamp(-1.0, 1.0) * _edgeScrollSpeed * seconds;
    _scroll.jumpTo(
      (_scroll.offset + (rtl ? -delta : delta)).clamp(
        0.0,
        _scroll.position.maxScrollExtent,
      ),
    );
    _followFinger?.call();
  }

  void _startFollowing(Offset finger, VoidCallback follow) {
    _finger = finger;
    _followFinger = follow;
    _lastTick = Duration.zero;
    _edgeScroll.start();
  }

  void _stopFollowing() {
    _edgeScroll.stop();
    _followFinger = null;
    _pinned = true;
  }

  Widget _disc({
    required Key key,
    required String label,
    required double fraction,
    required bool isStart,
    required double content,
    required double viewport,
    required _DiscSpot spot,
    required ValueChanged<double>? onChanged,
  }) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final offset = _scroll.hasClients ? _scroll.offset : 0.0;
    final fromStart = fraction * content - offset;
    final inView = fromStart >= 0 && fromStart <= viewport;
    if (_activeDisc == key) _activeFraction = fraction;
    void moveDisc() =>
        onChanged?.call((_fractionAt(_finger, rtl) - _grab).clamp(0.0, 1.0));
    return Positioned(
      left: spot.left,
      bottom: 0,
      width: spot.width,
      height: kRangeTouchSize,
      child: Visibility(
        visible: inView,
        maintainState: true,
        maintainAnimation: true,
        maintainSize: true,
        child: Semantics(
          container: true,
          label: label,
          child: RawGestureDetector(
            behavior: HitTestBehavior.opaque,
            gestures: {
              _GrabbingDrag:
                  GestureRecognizerFactoryWithHandlers<_GrabbingDrag>(
                    _GrabbingDrag.new,
                    (r) => r
                      ..screenWidth = MediaQuery.sizeOf(context).width
                      ..dragStartBehavior = DragStartBehavior.down
                      ..onStart = (d) {
                        HapticFeedback.selectionClick();
                        _grab = _fractionAt(d.globalPosition, rtl) - fraction;
                        _activeDisc = key;
                        _activeFraction = fraction;
                        _startFollowing(d.globalPosition, moveDisc);
                      }
                      ..onUpdate = (d) {
                        _finger = d.globalPosition;
                        moveDisc();
                      }
                      ..onEnd = ((_) => _stopFollowing())
                      ..onCancel = _stopFollowing,
                  ),
            },
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: spot.centre - spot.left - kRangeDiscSize / 2,
                  bottom: 0,
                  child: RangeDisc(key: key, turns: isStart != rtl ? 0.5 : 0),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  ({_DiscSpot start, _DiscSpot end}) _discSpots(
    double startFraction,
    double endFraction,
    double content,
    double viewport,
    bool rtl,
  ) {
    final width = viewport + 2 * _inset;
    const half = kRangeDiscSize / 2;
    final offset = _scroll.hasClients ? _scroll.offset : 0.0;
    double lineAt(double f) => f * content - offset + _inset;
    var start = math.max(half, lineAt(startFraction) - half);
    var end = math.min(width - half, lineAt(endFraction) + half);
    if (end - start < _discGap) {
      start = ((start + end) / 2 - _discGap / 2).clamp(
        half,
        width - half - _discGap,
      );
      end = start + _discGap;
    }
    final middle = (start + end) / 2;
    _DiscSpot spot(double centre, double from, double to) => (
      centre: rtl ? width - centre : centre,
      left: rtl ? width - to : from,
      width: to - from,
    );
    double boxAt(double centre) =>
        (centre - kRangeTouchSize / 2).clamp(0.0, width - kRangeTouchSize);
    final startBox = boxAt(start);
    final endBox = boxAt(end);
    return (
      start: spot(
        start,
        startBox,
        math.min(startBox + kRangeTouchSize, middle),
      ),
      end: spot(end, math.max(endBox, middle), endBox + kRangeTouchSize),
    );
  }

  Widget _dashedLine({
    required String label,
    required Color color,
    required double fraction,
    required double content,
    required double viewport,
    required bool rtl,
  }) {
    final offset = _scroll.hasClients ? _scroll.offset : 0.0;
    final fromStart = fraction * content - offset;
    final x = (rtl ? viewport - fromStart : fromStart) + _inset;
    return Positioned(
      left: x - _dashWidth / 2,
      top: 0,
      width: _dashWidth,
      height: _bandHeight + 2 * _lineReach,
      child: Visibility(
        visible: fromStart >= 0 && fromStart <= viewport,
        child: Semantics(
          image: true,
          label: label,
          child: IgnorePointer(child: CustomPaint(painter: DashPainter(color))),
        ),
      ),
    );
  }

  Widget _partNames({
    required TextStyle style,
    required double content,
    required double viewport,
    required bool rtl,
  }) {
    final l10n = AppLocalizations.of(context);
    final offset = _scroll.hasClients ? _scroll.offset : 0.0;
    double centre(WavePart part) {
      final fromStart = (part.start + part.end) / 2 * content - offset;
      return rtl ? viewport - fromStart : fromStart;
    }

    return Positioned(
      left: _inset,
      right: _inset,
      bottom: 0,
      height: _discBelow,
      child: ClipRect(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            for (final (i, part) in widget.parts.indexed)
              Positioned(
                left: centre(part) - (part.end - part.start) * content / 2,
                width: (part.end - part.start) * content,
                top: 0,
                bottom: 0,
                child: Text(
                  l10n.trim_partNumber(i + 1),
                  style: style,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _moveMarking({double? start, double? end}) {
    final m = widget.marking!;
    final gap = minSplitGapFraction(widget.total);
    widget.onMarkingChanged?.call((
      start: start == null
          ? m.start
          : start.clamp(widget.start, math.max(widget.start, m.end - gap)),
      end: end == null
          ? m.end
          : end.clamp(math.min(widget.end, m.start + gap), widget.end),
    ));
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
    Duration at(double f) =>
        Duration(milliseconds: (f * widget.total.inMilliseconds).round());
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final marking = widget.marking;
    final dividing = widget.parts.isNotEmpty;
    final gestures = MediaQuery.systemGestureInsetsOf(context);
    double clear(double strip) =>
        dividing ? 0 : math.max(0, strip - _screenMargin);
    return AppTile(
      padding: const EdgeInsets.fromLTRB(0, 18 - _lineReach, 0, 14),
      child: Column(
        spacing: 14,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.only(
              left: clear(gestures.left),
              right: clear(gestures.right),
            ),
            child: SizedBox(
              height: _areaHeight,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final viewport = constraints.maxWidth - 2 * _inset;
                  final content = viewport * waveZooms[_zoomIndex];
                  final peaks = peaksForWidth(widget.bars, content);
                  final shown = rtl ? peaks.reversed.toList() : peaks;
                  WidgetsBinding.instance.addPostFrameCallback(
                    (_) => _keepPlayheadInView(viewport),
                  );
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        top: 0,
                        left: _inset,
                        right: _inset,
                        height: _bandHeight + 2 * _lineReach,
                        child: Semantics(
                          container: true,
                          slider: true,
                          value: _percent(widget.playheadFraction),
                          increasedValue: _percent(
                            widget.playheadFraction + _seekStep,
                          ),
                          decreasedValue: _percent(
                            widget.playheadFraction - _seekStep,
                          ),
                          onIncrease: () => _seekBy(_seekStep),
                          onDecrease: () => _seekBy(-_seekStep),
                          excludeSemantics: true,
                          child: SingleChildScrollView(
                            key: _viewport,
                            controller: _scroll,
                            scrollDirection: Axis.horizontal,
                            physics: const NeverScrollableScrollPhysics(),
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTapUp: (details) {
                                final fromStart =
                                    details.localPosition.dx / content;
                                widget.onSeek(rtl ? 1 - fromStart : fromStart);
                              },
                              child: SizedBox(
                                key: _content,
                                width: content,
                                child: Stack(
                                  children: [
                                    Positioned(
                                      top: _lineReach,
                                      left: 0,
                                      right: 0,
                                      height: _bandHeight,
                                      child: Stack(
                                        children: [
                                          if (marking != null)
                                            PositionedDirectional(
                                              start: marking.start * content,
                                              width:
                                                  (marking.end -
                                                      marking.start) *
                                                  content,
                                              top: 0,
                                              bottom: 0,
                                              child: ColoredBox(
                                                color: colors.stretch,
                                              ),
                                            ),
                                          Positioned(
                                            top:
                                                (_bandHeight - _waveHeight) / 2,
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
                                                widget.playheadFraction *
                                                    content -
                                                _playheadWidth / 2,
                                            top:
                                                (_bandHeight - _waveHeight) /
                                                    2 -
                                                _playheadReach,
                                            bottom:
                                                (_bandHeight - _waveHeight) /
                                                    2 -
                                                _playheadReach,
                                            width: _playheadWidth,
                                            child: ColoredBox(
                                              color: colors.primary,
                                            ),
                                          ),
                                          for (final (from, to) in [
                                            (0.0, widget.start),
                                            (widget.end, 1.0),
                                            for (final r in widget.takenOut)
                                              (r.startFraction, r.endFraction),
                                            for (final p in widget.parts)
                                              if (p.out) (p.start, p.end),
                                          ])
                                            if (to > from)
                                              PositionedDirectional(
                                                start: from * content,
                                                width: (to - from) * content,
                                                top: 0,
                                                bottom: 0,
                                                child: ColoredBox(
                                                  color: colors.card.withValues(
                                                    alpha: _dimOpacity,
                                                  ),
                                                ),
                                              ),
                                        ],
                                      ),
                                    ),
                                    for (final f
                                        in dividing
                                            ? const <double>[]
                                            : marking == null
                                            ? [widget.start, widget.end]
                                            : [marking.start, marking.end])
                                      PositionedDirectional(
                                        start: f * content - 1,
                                        width: kRangeLineWidth,
                                        top: 0,
                                        bottom: 0,
                                        child: ColoredBox(color: colors.accent),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: ListenableBuilder(
                          listenable: _scroll,
                          builder: (context, _) {
                            final spots = _discSpots(
                              marking?.start ?? widget.start,
                              marking?.end ?? widget.end,
                              content,
                              viewport,
                              rtl,
                            );
                            return Stack(
                              clipBehavior: Clip.none,
                              children: [
                                for (final r in widget.takenOut)
                                  _dashedLine(
                                    label: l10n.trim_stretchTakenHere,
                                    color: colors.foreground,
                                    fraction: r.startFraction,
                                    content: content,
                                    viewport: viewport,
                                    rtl: rtl,
                                  ),
                                for (final (a, b) in [
                                  for (var i = 1; i < widget.parts.length; i++)
                                    (widget.parts[i - 1], widget.parts[i]),
                                ])
                                  if (a.end == b.start)
                                    _dashedLine(
                                      label: l10n.trim_divisionAt(
                                        formatClock(at(b.start)),
                                      ),
                                      color: colors.foreground,
                                      fraction: b.start,
                                      content: content,
                                      viewport: viewport,
                                      rtl: rtl,
                                    ),
                                if (dividing)
                                  _partNames(
                                    style: meta.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                    content: content,
                                    viewport: viewport,
                                    rtl: rtl,
                                  )
                                else ...[
                                  _disc(
                                    key: marking == null
                                        ? kCutStartDiscKey
                                        : kStretchStartDiscKey,
                                    label: marking == null
                                        ? l10n.trim_cutStartDisc
                                        : l10n.trim_stretchStartDisc,
                                    fraction: marking?.start ?? widget.start,
                                    isStart: true,
                                    content: content,
                                    viewport: viewport,
                                    spot: spots.start,
                                    onChanged: marking == null
                                        ? widget.onStartChanged
                                        : (f) => _moveMarking(start: f),
                                  ),
                                  _disc(
                                    key: marking == null
                                        ? kCutEndDiscKey
                                        : kStretchEndDiscKey,
                                    label: marking == null
                                        ? l10n.trim_cutEndDisc
                                        : l10n.trim_stretchEndDisc,
                                    fraction: marking?.end ?? widget.end,
                                    isStart: false,
                                    content: content,
                                    viewport: viewport,
                                    spot: spots.end,
                                    onChanged: marking == null
                                        ? widget.onEndChanged
                                        : (f) => _moveMarking(end: f),
                                  ),
                                ],
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          if (!dividing)
            WaveTimes(
              start: marking == null
                  ? l10n.trim_cutStart(formatClock(at(widget.start)))
                  : l10n.trim_stretchStarts(formatClock(at(marking.start))),
              middle: marking == null
                  ? l10n.trim_cutKeeps(formatClock(widget.kept))
                  : l10n.trim_stretchLength(formatClock(widget.markedLength)),
              end: marking == null
                  ? l10n.trim_cutEnd(formatClock(at(widget.end)))
                  : l10n.trim_stretchEnds(formatClock(at(marking.end))),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(_inset, 2, _inset, 0),
            child: LookCloser(
              selected: _zoomIndex,
              onChanged: (index) => setState(() {
                _zoomIndex = index;
                _framed = false;
                _pinned = false;
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class LookCloser extends StatelessWidget {
  const LookCloser({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final meta = Theme.of(
      context,
    ).textTheme.bodyMedium!.copyWith(color: colors.secondary);

    return Row(
      spacing: 8,
      children: [
        Flexible(
          child: Row(
            spacing: 8,
            children: [
              BrushSign(Sign.search, size: 15, color: colors.secondary),
              Flexible(child: Text(l10n.trim_lookCloser, style: meta)),
            ],
          ),
        ),
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _selectorWidth),
              child: Semantics(
                container: true,
                label: l10n.trim_lookCloserGroup,
                child: AppSelector(
                  compact: true,
                  labels: [for (final z in waveZooms) l10n.trim_zoomLevel(z)],
                  selectedIndex: selected,
                  onChanged: onChanged,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class WaveTimes extends StatelessWidget {
  const WaveTimes({
    super.key,
    required this.start,
    required this.middle,
    required this.end,
    this.inset = _inset,
  });

  final String start;
  final String middle;
  final String end;
  final double inset;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final clock = Theme.of(context).textTheme.bodySmall!.copyWith(
      color: colors.secondary,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: inset),
      child: Row(
        spacing: 8,
        children: [
          Expanded(child: Text(start, style: clock)),
          Expanded(
            child: Text(
              middle,
              style: clock.copyWith(
                color: colors.foreground,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            child: Text(end, style: clock, textAlign: TextAlign.end),
          ),
        ],
      ),
    );
  }
}

class DashPainter extends CustomPainter {
  const DashPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var y = 0.0; y < size.height; y += 2 * _dash) {
      canvas.drawRect(
        Rect.fromLTWH(0, y, size.width, math.min(_dash, size.height - y)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(DashPainter old) => old.color != color;
}
