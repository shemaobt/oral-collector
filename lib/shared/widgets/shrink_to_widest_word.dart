import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

class ShrinkToWidestWord extends SingleChildRenderObjectWidget {
  const ShrinkToWidestWord({super.key, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderShrinkToWidestWord();
}

class _RenderShrinkToWidestWord extends RenderProxyBox {
  double _scale = 1;

  double _scaleFor(double width) {
    final widest = child!.getMinIntrinsicWidth(double.infinity);
    return widest > width ? width / widest : 1;
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    final scale = _scaleFor(width);
    return child!.getMaxIntrinsicHeight(width / scale) * scale;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final scale = _scaleFor(constraints.maxWidth);
    return child!.getDryLayout(
          constraints.copyWith(maxWidth: constraints.maxWidth / scale),
        ) *
        scale;
  }

  @override
  void performLayout() {
    _scale = _scaleFor(constraints.maxWidth);
    child!.layout(
      constraints.copyWith(maxWidth: constraints.maxWidth / _scale),
      parentUsesSize: true,
    );
    size = child!.size * _scale;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_scale == 1) return super.paint(context, offset);
    context.pushTransform(
      needsCompositing,
      offset,
      Matrix4.diagonal3Values(_scale, _scale, 1),
      super.paint,
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) =>
      transform.scaleByDouble(_scale, _scale, 1, 1);
}
