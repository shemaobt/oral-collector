import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/context_tokens.dart';
import 'app_disc.dart';

const double _width = 340;
const double _gap = 10;

Future<T?> showAppQuestion<T>({
  required BuildContext context,
  required String title,
  String? message,
  Widget? body,
  required List<Widget> Function(BuildContext) actionsBuilder,
  bool isDismissible = true,
}) => showAppDialog<T>(
  context: context,
  isDismissible: isDismissible,
  builder: (c) =>
      _card(c, title, body ?? _message(c, message!), actionsBuilder),
);

Widget _message(BuildContext context, String message) => Text(
  message,
  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
    fontSize: 15,
    color: AppColors.of(context).secondary,
  ),
);

Future<T?> showAppDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isDismissible = true,
}) {
  final NavigatorState navigator = Navigator.of(context, rootNavigator: true);
  return navigator.push(
    _AppQuestionRoute<T>(
      builder: builder,
      motion: context.motion,
      themes: InheritedTheme.capture(from: context, to: navigator.context),
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      isDismissible: isDismissible,
      routerDelegate: isDismissible
          ? GoRouter.maybeOf(context)?.routerDelegate
          : null,
    ),
  );
}

mixin LeavesWithItsPage<T> on PopupRoute<T> {
  GoRouterDelegate? get routerDelegate;
  late final String? _openedOn;

  String? get _page => routerDelegate?.currentConfiguration.uri.path;

  @override
  void install() {
    super.install();
    _openedOn = _page;
    routerDelegate?.addListener(_leaveWithThePage);
  }

  @override
  void dispose() {
    routerDelegate?.removeListener(_leaveWithThePage);
    super.dispose();
  }

  void _leaveWithThePage() {
    if (isActive && _page != _openedOn) navigator!.removeRoute(this);
  }
}

class _AppQuestionRoute<T> extends PopupRoute<T> with LeavesWithItsPage<T> {
  _AppQuestionRoute({
    required this.builder,
    required this.motion,
    required this.themes,
    required this.barrierLabel,
    required this.isDismissible,
    required this.routerDelegate,
  });

  final WidgetBuilder builder;
  final AppMotion motion;
  final CapturedThemes themes;
  final bool isDismissible;
  @override
  final GoRouterDelegate? routerDelegate;
  bool? _entering;

  @override
  final String barrierLabel;

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => isDismissible;

  @override
  Duration get transitionDuration => motion.base;

  @override
  Duration get reverseTransitionDuration => motion.fast;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final Widget child = Builder(builder: builder);
    return themes.wrap(
      Semantics(
        scopesRoute: true,
        namesRoute: true,
        label: switch (Theme.of(context).platform) {
          TargetPlatform.iOS || TargetPlatform.macOS => '',
          _ => MaterialLocalizations.of(context).dialogLabel,
        },
        explicitChildNodes: true,
        child: AnimatedBuilder(
          animation: animation,
          child: child,
          builder: (context, child) {
            _entering = animation.isAnimating
                ? _entering ?? animation.status == AnimationStatus.forward
                : null;
            final bool entering = _entering ?? true;
            final double v = (entering ? motion.enter : motion.leave.flipped)
                .transform(animation.value);
            return Stack(
              fit: StackFit.expand,
              children: [
                IgnorePointer(
                  child: Opacity(
                    opacity: v,
                    child: const ColoredBox(color: MotionScale.scrim),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.viewInsetsOf(context).bottom,
                  ),
                  child: MediaQuery.removeViewInsets(
                    context: context,
                    removeBottom: true,
                    child: SafeArea(
                      child: Center(
                        child: Opacity(
                          opacity: v,
                          child: Transform.translate(
                            offset: Offset(
                              0,
                              entering ? motion.rise * (1 - v) : 0,
                            ),
                            child: child,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

Widget _card(
  BuildContext context,
  String title,
  Widget body,
  List<Widget> Function(BuildContext) actionsBuilder,
) => _frame(
  context,
  child: SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(22, 24, 22, 18),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.headlineLarge?.copyWith(fontSize: 30),
        ),
        const SizedBox(height: _gap),
        body,
        const SizedBox(height: _gap * 2),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: _gap,
          runSpacing: _gap,
          children: actionsBuilder(context),
        ),
      ],
    ),
  ),
);

Widget _frame(BuildContext context, {double top = 0, required Widget child}) =>
    Padding(
      padding: EdgeInsets.fromLTRB(SpacingScale.s16, top, SpacingScale.s16, 0),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _width),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.of(context).card,
            borderRadius: BorderRadius.circular(RadiusScale.r24),
            boxShadow: QuestionShadows.of(context),
          ),
          child: Material(type: MaterialType.transparency, child: child),
        ),
      ),
    );

const double _crestRing = 8;
const double _crestToTitle = 22;
const double _buttonsToEdge = 14;
const double _buttonsGap = 2;

Future<T?> showAppCrestedQuestion<T>({
  required BuildContext context,
  required AppDisc crest,
  required String title,
  required String message,
  required List<Widget> Function(BuildContext) actionsBuilder,
}) => showAppDialog<T>(
  context: context,
  builder: (c) => _crestedCard(c, crest, title, message, actionsBuilder),
);

Widget _crestedCard(
  BuildContext context,
  AppDisc crest,
  String title,
  String message,
  List<Widget> Function(BuildContext) actionsBuilder,
) {
  final AppColorSet colors = AppColors.of(context);
  final TextTheme text = Theme.of(context).textTheme;
  return _frame(
    context,
    top: crest.size.diameter / 2,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.bottomCenter,
          heightFactor: 0.5,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: colors.card, spreadRadius: _crestRing),
              ],
            ),
            child: crest,
          ),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              SpacingScale.s24,
              _crestToTitle,
              SpacingScale.s24,
              _buttonsToEdge,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: text.headlineLarge?.copyWith(
                    fontSize: 38,
                    height: 0.95,
                  ),
                ),
                const SizedBox(height: SpacingScale.s8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: text.bodyMedium?.copyWith(
                    fontSize: 17,
                    height: 1.35,
                    color: colors.secondary,
                  ),
                ),
                const SizedBox(height: SpacingScale.s20),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: _buttonsGap,
                  children: actionsBuilder(context),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
