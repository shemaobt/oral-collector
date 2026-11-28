import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

enum EntrancePhoto {
  login('assets/hero_login.jpg'),
  xingu('assets/hero_xingu.jpg');

  const EntrancePhoto(this.asset);

  final String asset;
}

class EntranceGlass extends StatelessWidget {
  const EntranceGlass({
    super.key,
    required this.sheetTop,
    required this.children,
    this.photo = EntrancePhoto.login,
    this.photoAlignment = Alignment.center,
  });

  static const double photoHeight = 350;
  static const double _corner = 30;
  static const double _blur = 16;
  static const double _saturation = 1.1;
  static const double _page = 0.74;
  static const double _gap = 18;
  static const EdgeInsets _padding = EdgeInsets.fromLTRB(16, 22, 16, 40);

  final double sheetTop;
  final List<Widget> children;
  final EntrancePhoto photo;
  final Alignment photoAlignment;

  static Future<void> precache() {
    final decoded = Completer<void>();
    final stream = AssetImage(
      EntrancePhoto.login.asset,
    ).resolve(ImageConfiguration.empty);
    late final ImageStreamListener listener;
    void finish() {
      stream.removeListener(listener);
      decoded.complete();
    }

    listener = ImageStreamListener(
      (_, _) => finish(),
      onError: (_, _) => finish(),
    );
    stream.addListener(listener);
    return decoded.future;
  }

  static const _saturate = ColorFilter.matrix(<double>[
    0.213 + 0.787 * _saturation,
    0.715 - 0.715 * _saturation,
    0.072 - 0.072 * _saturation,
    0,
    0,
    0.213 - 0.213 * _saturation,
    0.715 + 0.285 * _saturation,
    0.072 - 0.072 * _saturation,
    0,
    0,
    0.213 - 0.213 * _saturation,
    0.715 - 0.715 * _saturation,
    0.072 + 0.928 * _saturation,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
  ]);

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final media = MediaQuery.of(context);
    const radius = BorderRadius.vertical(top: Radius.circular(_corner));
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: photoHeight,
          child: ExcludeSemantics(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  photo.asset,
                  fit: BoxFit.cover,
                  alignment: photoAlignment,
                ),
                ColoredBox(color: colors.photoShade),
              ],
            ),
          ),
        ),
        LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: Column(
              children: [
                SizedBox(height: media.padding.top + sheetTop),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: box.maxHeight - media.padding.top - sheetTop,
                  ),
                  child: ClipRRect(
                    borderRadius: radius,
                    child: BackdropFilter(
                      filter: ImageFilter.compose(
                        outer: ImageFilter.blur(sigmaX: _blur, sigmaY: _blur),
                        inner: _saturate,
                      ),
                      child: CustomPaint(
                        foregroundPainter: _TopLine(colors.glassLine, radius),
                        child: ColoredBox(
                          color: colors.background.withValues(alpha: _page),
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              _padding.left + media.padding.left,
                              _padding.top,
                              _padding.right + media.padding.right,
                              _padding.bottom + media.padding.bottom,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: _gap,
                              children: children,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TopLine extends CustomPainter {
  const _TopLine(this.color, this.radius);

  final Color color;
  final BorderRadius radius;

  @override
  void paint(Canvas canvas, Size size) {
    final shape = radius.toRRect(Offset.zero & size);
    final line = Path.combine(
      PathOperation.difference,
      Path()..addRRect(shape),
      Path()..addRRect(shape.shift(const Offset(0, 1))),
    );
    canvas.drawPath(line, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_TopLine old) => old.color != color;
}
