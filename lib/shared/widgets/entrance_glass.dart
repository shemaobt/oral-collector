import 'dart:async';
import 'dart:math' show max;
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/tokens.dart';
import 'app_mark.dart';

enum EntrancePhoto {
  login('assets/hero_login.jpg'),
  xingu('assets/hero_xingu.jpg');

  const EntrancePhoto(this.asset);

  final String asset;
}

class EntranceGlass extends StatefulWidget {
  const EntranceGlass({
    super.key,
    required this.sheetTop,
    required this.children,
    this.photo = EntrancePhoto.login,
    this.photoAlignment = Alignment.center,
    this.overPhoto,
  });

  static const double photoHeight = 350;
  static const double _lowestTop = 0.6;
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

  @override
  State<EntranceGlass> createState() => _EntranceGlassState();

  static const _saturate = ColorFilter.matrix(<double>[
    1.0787, -0.0715, -0.0072, 0, 0, //
    -0.0213, 1.0285, -0.0072, 0, 0, //
    -0.0213, -0.0715, 1.0928, 0, 0, //
    0, 0, 0, 1, 0,
  ]);
}

class _EntranceGlassState extends State<EntranceGlass> {
  final _photoPlace = LayerLink();

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final media = MediaQuery.of(context);
    final keyboard = View.of(context).viewInsets.bottom > 0;
    const radius = BorderRadius.vertical(
      top: Radius.circular(EntranceGlass._corner),
    );
    final highestTop = media.padding.top + widget.sheetTop;
    final fade = max(0.0, EntranceGlass.photoHeight - highestTop);
    return LayoutBuilder(
      builder: (context, box) {
        final lowestTop = keyboard
            ? highestTop
            : max(highestTop, box.maxHeight * EntranceGlass._lowestTop);
        return Stack(
          fit: StackFit.expand,
          children: [
            Align(
              alignment: Alignment.topLeft,
              child: CompositedTransformTarget(link: _photoPlace),
            ),
            SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: box.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: highestTop,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Positioned(
                                top: 0,
                                left: 0,
                                right: 0,
                                bottom: -fade,
                                child: _photo(colors, box.maxWidth, fade),
                              ),
                              Align(
                                alignment: AlignmentDirectional.topStart,
                                child: widget.overPhoto,
                              ),
                            ],
                          ),
                        ),
                      ),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: max(0, box.maxHeight - lowestTop),
                        ),
                        child: _sheet(colors, media, radius),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _photo(AppColorSet colors, double width, double fade) {
    return CompositedTransformFollower(
      link: _photoPlace,
      child: ExcludeSemantics(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              widget.photo.asset,
              fit: BoxFit.cover,
              alignment: widget.photoAlignment,
            ),
            ColoredBox(color: colors.photoShade),
            Align(
              alignment: Alignment.bottomCenter,
              child: SizedBox(
                width: width,
                height: fade,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        colors.background.withValues(alpha: 0),
                        colors.background,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sheet(AppColorSet colors, MediaQueryData media, BorderRadius radius) {
    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.compose(
          outer: ImageFilter.blur(
            sigmaX: EntranceGlass._blur,
            sigmaY: EntranceGlass._blur,
          ),
          inner: EntranceGlass._saturate,
        ),
        child: CustomPaint(
          foregroundPainter: _TopLine(colors.glassLine, radius),
          child: ColoredBox(
            color: colors.background.withValues(alpha: EntranceGlass._page),
            child: Padding(
              padding: EntranceGlass._padding + media.padding.copyWith(top: 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: EntranceGlass._gap,
                children: widget.children,
              ),
            ),
          ),
        ),
      ),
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

class EntrancePhotoPanel extends StatelessWidget {
  const EntrancePhotoPanel({super.key, this.photo = EntrancePhoto.login});

  final EntrancePhoto photo;

  static const double _minWidth = 540;
  static const double _maxWidth = 760;
  static const double _windowShare = 0.45;
  static const double _corner = 22;
  static const double _blur = 14;
  static const double _taglineWidth = 380;
  static const double _taglineAlpha = 0.92;
  static const BorderRadius _cardShape = BorderRadius.all(
    Radius.circular(RadiusScale.r20),
  );
  static const EdgeInsets _cardPadding = EdgeInsets.symmetric(
    horizontal: SpacingScale.s20,
    vertical: 18,
  );

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    final window = MediaQuery.sizeOf(context).width;
    return SizedBox(
      width: (window * _windowShare).clamp(_minWidth, _maxWidth),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_corner),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ExcludeSemantics(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(photo.asset, fit: BoxFit.cover),
                  ColoredBox(color: colors.photoShade),
                ],
              ),
            ),
            Positioned(
              left: SpacingScale.s20,
              right: SpacingScale.s20,
              bottom: SpacingScale.s20,
              child: ClipRRect(
                borderRadius: _cardShape,
                child: BackdropFilter(
                  filter: ImageFilter.compose(
                    outer: ImageFilter.blur(sigmaX: _blur, sigmaY: _blur),
                    inner: EntranceGlass._saturate,
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.glassCard,
                      borderRadius: _cardShape,
                      border: Border.all(color: AppColors.glassRing),
                    ),
                    child: Padding(
                      padding: _cardPadding,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        spacing: 10,
                        children: [
                          Row(
                            spacing: SpacingScale.s12,
                            children: [
                              AppMark(
                                size: MarkSize.panel,
                                color: colors.onColor,
                              ),
                              Flexible(
                                child: Text(
                                  l10n.auth_oralCollector,
                                  style: text.titleLarge?.copyWith(
                                    color: colors.onColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: _taglineWidth,
                            ),
                            child: Text(
                              l10n.auth_heroTagline,
                              style: text.bodyMedium?.copyWith(
                                color: colors.onColor.withValues(
                                  alpha: _taglineAlpha,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
