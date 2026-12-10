import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import 'app_shell.dart';
import 'brush_sign.dart';
import 'hand_cut_rect.dart';
import 'pressable.dart';

const double _lift = 10;
const double _minHeight = 52;
const double _signGap = 10;
const double _actionHeight = 44;
const double _actionEnd = 6;
const double _cardMaxWidth = 480;

enum QuickNoticeTone { calm, failed }

class QuickNoticeAction {
  const QuickNoticeAction(String this.word, this.onTap);
  const QuickNoticeAction.undo(this.onTap) : word = null;

  final String? word;
  final VoidCallback onTap;
}

final _stages = Expando<_Stage>('quickNotice');
final _floors = Expando<ValueNotifier<double>>('quickNoticeFloor');

final _owners = Expando<Object>('quickNoticeFloorOwner');
final _menus = Expando<ValueNotifier<double>>('quickNoticeMenu');

ValueNotifier<double> _floorOf(OverlayState overlay) =>
    _floors[overlay] ??= ValueNotifier(0);

ValueNotifier<double> _menuOf(OverlayState overlay) =>
    _menus[overlay] ??= ValueNotifier(0);

void showQuickNotice(
  BuildContext context,
  String sentence, {
  QuickNoticeTone tone = QuickNoticeTone.calm,
  Sign? sign,
  QuickNoticeAction? action,
  VoidCallback? onGone,
  Object? key,
  bool uncut = false,
}) => quickNoticeOf(context).show(
  sentence,
  tone: tone,
  sign: sign,
  action: action,
  onGone: onGone,
  key: key,
  uncut: uncut,
);

QuickNotice quickNoticeOf(BuildContext context) =>
    QuickNotice._(Overlay.of(context, rootOverlay: true));

QuickNotice quickNoticeOn(OverlayState overlay) => QuickNotice._(overlay);

class QuickNotice {
  const QuickNotice._(this._overlay);

  final OverlayState _overlay;

  void show(
    String sentence, {
    QuickNoticeTone tone = QuickNoticeTone.calm,
    Sign? sign,
    QuickNoticeAction? action,
    VoidCallback? onGone,
    Object? key,
    bool uncut = false,
  }) => _ask(
    _overlay,
    _Request(
      sentence,
      tone,
      sign,
      action,
      onGone,
      key,
      uncut: uncut || action != null,
    ),
  );

  void drop(Object key) {
    final stage = _stages[_overlay];
    if (stage == null) return;
    final at = stage.waiting.indexWhere((r) => r.key == key);
    if (at >= 0) stage.waiting.removeAt(at).onGone?.call();
    if (stage.request?.key == key) _takeDown(_overlay, stage);
  }
}

class _Request {
  const _Request(
    this.sentence,
    this.tone,
    this.sign,
    this.action,
    this.onGone,
    this.key, {
    required this.uncut,
  });

  final String sentence;
  final QuickNoticeTone tone;
  final Sign? sign;
  final QuickNoticeAction? action;
  final VoidCallback? onGone;
  final Object? key;
  final bool uncut;
}

class _Stage {
  OverlayEntry? entry;
  _Request? request;
  bool leaving = false;
  final waiting = <_Request>[];

  bool get holdsNewcomers =>
      waiting.isNotEmpty || ((request?.uncut ?? false) && !leaving);
}

void _ask(OverlayState overlay, _Request ask) {
  final stage = _stages[overlay] ??= _Stage();
  final key = ask.key;
  final waitingAt = key == null
      ? -1
      : stage.waiting.indexWhere((r) => r.key == key);
  if (key != null && stage.request?.key == key) {
    _present(overlay, stage, ask);
  } else if (waitingAt >= 0) {
    final dropped = stage.waiting[waitingAt];
    stage.waiting[waitingAt] = ask;
    dropped.onGone?.call();
  } else if (stage.entry == null || !stage.holdsNewcomers) {
    _present(overlay, stage, ask);
  } else {
    if (!ask.uncut) {
      final at = stage.waiting.lastIndexWhere((r) => !r.uncut);
      if (at >= 0) stage.waiting.removeAt(at).onGone?.call();
    }
    stage.waiting.add(ask);
  }
}

void _takeDown(OverlayState overlay, _Stage stage) {
  final request = stage.request;
  stage.entry!
    ..remove()
    ..dispose();
  stage
    ..entry = null
    ..request = null;
  request?.onGone?.call();
  if (stage.waiting.isNotEmpty) {
    _present(overlay, stage, stage.waiting.removeAt(0));
  }
}

void _present(OverlayState overlay, _Stage stage, _Request ask) {
  final context = overlay.context;
  final colors = AppColors.of(context);
  final motion = context.motion;
  final failed = ask.tone == QuickNoticeTone.failed;
  final dark = Theme.of(context).brightness == Brightness.dark;
  final actionInk = dark
      ? colors.pale
      : failed
      ? colors.onPrimary
      : colors.sand;
  final action = ask.action;
  final word = action == null
      ? null
      : action.word ?? AppLocalizations.of(context).common_undo;
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _QuickNotice(
      sentence: ask.sentence,
      sign: ask.sign ?? (failed ? Sign.info : Sign.check),
      fill: failed ? colors.error : colors.primary,
      ink: colors.onPrimary,
      actionInk: actionInk,
      word: word,
      onAct: action?.onTap,
      motion: motion,
      floor: _floorOf(overlay),
      menu: _menuOf(overlay),
      onLeaving: () {
        if (stage.entry == entry) stage.leaving = true;
      },
      onGone: () {
        if (stage.entry == entry) _takeDown(overlay, stage);
      },
    ),
  );
  final previous = stage.entry;
  final previousRequest = stage.request;
  if (previous != null) {
    previous
      ..remove()
      ..dispose();
    previousRequest?.onGone?.call();
  }
  stage
    ..entry = entry
    ..request = ask
    ..leaving = false;
  overlay.insert(entry);
}

class QuickNoticeFloor extends StatefulWidget {
  const QuickNoticeFloor({super.key, required this.child, this.menuWidth = 0});

  final Widget child;
  final double menuWidth;

  @override
  State<QuickNoticeFloor> createState() => _QuickNoticeFloorState();
}

class _QuickNoticeFloorState extends State<QuickNoticeFloor> {
  late ValueNotifier<double> _floor;
  late ValueNotifier<double> _menu;
  late OverlayState _overlay;

  void _set(double height, double menu) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _floor.value = height;
        _menu.value = menu;
      });

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _overlay = Overlay.of(context, rootOverlay: true);
    _owners[_overlay] = this;
    _floor = _floorOf(_overlay);
    _menu = _menuOf(_overlay);
    final current = ModalRoute.isCurrentOf(context) ?? true;
    _set(
      current ? MediaQuery.paddingOf(context).bottom : 0,
      current ? widget.menuWidth : 0,
    );
  }

  @override
  void dispose() {
    if (_owners[_overlay] == this) _set(0, 0);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

Duration _stayFor(String sentence, bool acts) {
  final extra = math.max(
    0,
    sentence.characters.length - MotionScale.noticeShortLength,
  );
  final read =
      MotionScale.noticeStay + MotionScale.noticeStayPerCharacter * extra;
  final capped = read > MotionScale.noticeStayMax
      ? MotionScale.noticeStayMax
      : read;
  return acts && capped < MotionScale.noticeStayAction
      ? MotionScale.noticeStayAction
      : capped;
}

class _QuickNotice extends StatefulWidget {
  const _QuickNotice({
    required this.sentence,
    required this.sign,
    required this.fill,
    required this.ink,
    required this.actionInk,
    required this.word,
    required this.onAct,
    required this.motion,
    required this.floor,
    required this.menu,
    required this.onLeaving,
    required this.onGone,
  });

  final String sentence;
  final Sign sign;
  final Color fill;
  final Color ink;
  final Color actionInk;
  final String? word;
  final VoidCallback? onAct;
  final AppMotion motion;
  final ValueListenable<double> floor;
  final ValueListenable<double> menu;
  final VoidCallback onLeaving;
  final VoidCallback onGone;

  @override
  State<_QuickNotice> createState() => _QuickNoticeState();
}

class _QuickNoticeState extends State<_QuickNotice>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.motion.base,
    reverseDuration: widget.motion.fast,
  );
  Timer? _stay;
  bool _leaving = false;
  double _drag = 0;

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener(_onStatus);
    _controller.forward();
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _stay = Timer(_stayFor(widget.sentence, widget.onAct != null), _leave);
    } else if (status == AnimationStatus.dismissed) {
      widget.onGone();
    }
  }

  void _leave() {
    if (_leaving) return;
    _leaving = true;
    widget.onLeaving();
    _stay?.cancel();
    _controller.reverse();
  }

  void _act() {
    if (_leaving) return;
    widget.onAct!();
    _leave();
  }

  @override
  void dispose() {
    _stay?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(
      context,
    ).textTheme.bodyMedium!.copyWith(fontSize: 15, color: widget.ink);

    final wide = MediaQuery.sizeOf(context).width >= AppShell.wideBreakpoint;

    return ListenableBuilder(
      listenable: Listenable.merge([widget.floor, widget.menu]),
      builder: (context, child) => Positioned(
        left: wide ? widget.menu.value : 0,
        right: 0,
        bottom:
            [
              widget.floor.value,
              MediaQuery.paddingOf(context).bottom,
              MediaQuery.viewInsetsOf(context).bottom,
            ].reduce(math.max) +
            _lift,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: SpacingScale.s16),
          child: wide
              ? Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: _cardMaxWidth),
                    child: IntrinsicWidth(child: child!),
                  ),
                )
              : child,
        ),
      ),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final double dy, opacity;
          if (_leaving) {
            final eased = widget.motion.leave.transform(1 - _controller.value);
            dy = widget.motion.rise * eased;
            opacity = 1 - eased;
          } else {
            final eased = MotionScale.noticeJump.transform(_controller.value);
            dy = MotionScale.noticeDrop * (1 - eased);
            opacity = eased;
          }
          return Opacity(
            opacity: opacity.clamp(0.0, 1.0),
            child: Transform.translate(offset: Offset(0, dy), child: child),
          );
        },
        child: GestureDetector(
          onVerticalDragStart: (_) => _drag = 0,
          onVerticalDragUpdate: (details) => _drag += details.delta.dy,
          onVerticalDragEnd: (details) {
            final velocity = details.primaryVelocity ?? 0;
            if (velocity > 0 || (velocity == 0 && _drag > 0)) _leave();
          },
          child: CustomPaint(
            painter: HandCutRectPainter(
              fill: widget.fill,
              radius: RadiusScale.r16,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: _minHeight),
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  start: SpacingScale.s16,
                  end: widget.word == null ? SpacingScale.s16 : _actionEnd,
                ),
                child: Row(
                  children: [
                    BrushSign(widget.sign, size: 18, color: widget.ink),
                    const SizedBox(width: _signGap),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: SpacingScale.s12,
                        ),
                        child: Semantics(
                          liveRegion: true,
                          label: widget.sentence,
                          excludeSemantics: true,
                          child: Text(widget.sentence, style: style),
                        ),
                      ),
                    ),
                    if (widget.word case final word?)
                      _Action(
                        word: word,
                        style: style.copyWith(
                          color: widget.actionInk,
                          fontWeight: FontWeight.w600,
                        ),
                        onTap: _act,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.word, required this.style, required this.onTap});

  final String word;
  final TextStyle style;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _actionHeight),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: SpacingScale.s12),
        child: Center(child: Text(word, style: style)),
      ),
    ),
  );
}
