import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../../core/theme/app_spacing.dart';

const double _minName = SpacingScale.s48;
const double _gap = SpacingScale.s16;

class NameAndState extends StatelessWidget {
  const NameAndState({
    super.key,
    required this.name,
    this.state,
    this.adjacent = false,
    this.stackReserve,
  });

  final Widget name;
  final Widget? state;
  final bool adjacent;
  final double? stackReserve;

  @override
  Widget build(BuildContext context) => _Slots(adjacent, stackReserve, {
    _Slot.name: DefaultTextStyle.merge(
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      child: name,
    ),
    if (state case final state?)
      _Slot.state: DefaultTextStyle.merge(
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
        child: state,
      ),
  });
}

enum _Slot { name, state }

class _Slots extends SlottedMultiChildRenderObjectWidget<_Slot, RenderBox> {
  const _Slots(this.adjacent, this.stackReserve, this.children);

  final bool adjacent;
  final double? stackReserve;
  final Map<_Slot, Widget> children;

  @override
  Iterable<_Slot> get slots => _Slot.values;

  @override
  Widget? childForSlot(_Slot slot) => children[slot];

  @override
  _RenderSlots createRenderObject(BuildContext context) =>
      _RenderSlots(Directionality.of(context), adjacent, stackReserve);

  @override
  void updateRenderObject(BuildContext context, _RenderSlots render) => render
    ..direction = Directionality.of(context)
    ..adjacent = adjacent
    ..stackReserve = stackReserve;
}

class _RenderSlots extends RenderBox
    with SlottedContainerRenderObjectMixin<_Slot, RenderBox> {
  _RenderSlots(this._direction, this._adjacent, this._stackReserve);
  TextDirection _direction;
  bool _adjacent;
  double? _stackReserve;
  set stackReserve(double? value) {
    if (value == _stackReserve) return;
    _stackReserve = value;
    markNeedsLayout();
  }

  set adjacent(bool value) {
    if (value == _adjacent) return;
    _adjacent = value;
    markNeedsLayout();
  }

  double get _min => _adjacent ? 0 : _minName;
  double get _between => _adjacent ? 0 : _gap;

  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  RenderBox get _name => childForSlot(_Slot.name)!;
  RenderBox? get _state => childForSlot(_Slot.state);
  bool _stacked(double width) {
    final reserve = _stackReserve;
    if (reserve == null || _state == null) return false;
    final state = _state!.getMaxIntrinsicWidth(double.infinity);
    return state > width / 2 - _gap || state + _gap + reserve > width;
  }

  double _stateWidth(double width) => _state == null
      ? 0
      : math.min(
          _state!.getMaxIntrinsicWidth(double.infinity),
          math.max(0, width - _min - _between),
        );

  double _nameWidth(double width) => _state == null
      ? width
      : math.max(0, width - _stateWidth(width) - _between);

  @override
  double computeMinIntrinsicWidth(double height) =>
      _state == null ? _name.getMinIntrinsicWidth(height) : _minName + _gap;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      math.max(_name.getMaxIntrinsicWidth(height), _minName) +
      (_state == null ? 0 : _gap + _state!.getMaxIntrinsicWidth(height));

  @override
  double computeMinIntrinsicHeight(double width) =>
      computeMaxIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _stacked(width)
      ? _name.getMaxIntrinsicHeight(width) +
            _state!.getMaxIntrinsicHeight(width)
      : math.max(
          _name.getMaxIntrinsicHeight(_nameWidth(width)),
          _state?.getMaxIntrinsicHeight(_stateWidth(width)) ?? 0,
        );

  Size _measure(BoxConstraints c, ChildLayouter layout) {
    final width = c.hasBoundedWidth
        ? c.maxWidth
        : c.constrainWidth(getMaxIntrinsicWidth(double.infinity));
    if (_stacked(width)) {
      final name = layout(_name, BoxConstraints.tightFor(width: width));
      final state = layout(_state!, BoxConstraints(maxWidth: width));
      return c.constrain(Size(width, name.height + state.height));
    }
    final state = _state == null
        ? Size.zero
        : layout(_state!, BoxConstraints(maxWidth: _stateWidth(width)));
    final nameWidth = _nameWidth(width);
    final name = layout(
      _name,
      _adjacent
          ? BoxConstraints(maxWidth: nameWidth)
          : BoxConstraints.tightFor(width: nameWidth),
    );
    return c.constrain(Size(width, math.max(name.height, state.height)));
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _measure(constraints, ChildLayoutHelper.dryLayoutChild);

  Offset _offset(RenderBox box) => (box.parentData! as BoxParentData).offset;

  @override
  void performLayout() {
    size = _measure(constraints, ChildLayoutHelper.layoutChild);
    if (_stacked(size.width)) {
      final ltr = _direction == TextDirection.ltr;
      var top = 0.0;
      for (final box in [_name, _state!]) {
        (box.parentData! as BoxParentData).offset = Offset(
          ltr ? 0 : size.width - box.size.width,
          top,
        );
        top += box.size.height;
      }
      return;
    }
    for (final box in children) {
      final ltr = _direction == TextDirection.ltr;
      final before = box == _name || !_adjacent ? 0.0 : _name.size.width;
      final atStart = (box == _name) == ltr;
      final start = _adjacent ? ltr : atStart;
      (box.parentData! as BoxParentData).offset = Offset(
        start ? before : size.width - before - box.size.width,
        (size.height - box.size.height) / 2,
      );
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final box in children) {
      context.paintChild(box, _offset(box) + offset);
    }
  }

  @override
  bool hitTestSelf(Offset position) => true;

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      children.any(
        (box) => result.addWithPaintOffset(
          offset: _offset(box),
          position: position,
          hitTest: (result, position) =>
              box.hitTest(result, position: position),
        ),
      );
}
