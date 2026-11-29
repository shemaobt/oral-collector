import 'dart:async';
import 'dart:math' show max;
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
    this.overPhoto,
  });

  static const double photoHeight = 350;
  static const double _corner = 30;
  static const double _blur = 16;
  static const double _page = 0.74;
  static const double _gap = 18;
  static const EdgeInsets _padding = EdgeInsets.fromLTRB(16, 22, 16, 40);

  final double sheetTop;
  final List<Widget> children;
  final EntrancePhoto photo;
  final Alignment photoAlignment;
  final Widget? overPhoto;

  static Future<void> precache() {
    final decoded = Completer<void>();
    final stream = AssetImage(
      EntrancePhoto.login.asset,
    ).resolve(ImageConfiguration.empty);
    final listener = ImageStreamListener(
      (_, _) => decoded.complete(),
      onError: (_, _) => decoded.complete(),
    );
    stream.addListener(listener);
    return decoded.future.whenComplete(() => stream.removeListener(listener));
  }

  static const _saturate = ColorFilter.matrix(<double>[
    1.0787, -0.0715, -0.0072, 0, 0, //
    -0.0213, 1.0285, -0.0072, 0, 0, //
    -0.0213, -0.0715, 1.0928, 0, 0, //
    0, 0, 0, 1, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final media = MediaQuery.of(context);
    const radius = BorderRadius.vertical(top: Radius.circular(_corner));
    final top = media.padding.top + sheetTop;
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
                SizedBox(
                  height: top,
                  child: Align(
                    alignment: AlignmentDirectional.topStart,
                    child: overPhoto,
                  ),
                ),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: max(0, box.maxHeight - top),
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
                            padding: _padding + media.padding.copyWith(top: 0),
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
