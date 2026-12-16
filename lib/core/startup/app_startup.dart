import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/screen_tips/presentation/seen_tips_notifier.dart';
import '../../shared/widgets/app_mark.dart';
import '../../shared/widgets/entrance_glass.dart';
import '../auth/auth_notifier.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/theme_mode_provider.dart';

/// Awaits the must-finish-before-first-frame work — currently the local session
/// restore — so the router redirects on settled auth state instead of flashing
/// the login screen on cold start. The network refresh is intentionally NOT
/// awaited here; it runs after the gate resolves.
final appStartupProvider = FutureProvider<void>((ref) async {
  await Future.wait([
    ref.read(authNotifierProvider.notifier).restoreSession(),
    EntranceGlass.precache(),
  ]);
});

/// Minimal themed splash shown while [appStartupProvider] resolves. It brings
/// its own Directionality/theme because the router's app does not exist yet.
///
/// It must not be a [MaterialApp]: that app's root Navigator reports its `/`
/// route to the engine, which on web rewrites the address bar before the router
/// reads it, so every opened link (the password-reset link first) became `/`.
class StartupSplash extends ConsumerWidget {
  const StartupSplash({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    return MediaQuery.fromView(
      view: View.of(context),
      child: Builder(
        builder: (context) {
          final dark =
              mode == ThemeMode.dark ||
              mode == ThemeMode.system &&
                  MediaQuery.platformBrightnessOf(context) == Brightness.dark;
          final theme = dark ? AppTheme.darkTheme : AppTheme.lightTheme;
          return Directionality(
            textDirection: TextDirection.ltr,
            child: Theme(
              data: theme,
              child: Material(
                color: theme.scaffoldBackgroundColor,
                child: const _OpeningMark(),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _OpeningMark extends StatelessWidget {
  const _OpeningMark();

  @override
  Widget build(BuildContext context) {
    final foreground = AppColors.of(context).foreground;
    return Padding(
      padding: const EdgeInsets.only(bottom: 60),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 18,
          children: [
            const AppMark(size: MarkSize.opening),
            Text('Oral Collector', style: AppTheme.innerTitle(foreground)),
          ],
        ),
      ),
    );
  }
}

Future<void> runAppWithSavedTheme(
  ProviderContainer container,
  Widget app,
) async {
  await container.read(themeModeProvider.notifier).restore();
  await container.read(seenTipsProvider.notifier).restore();
  runApp(UncontrolledProviderScope(container: container, child: app));
}

Future<void> startApp(
  ProviderContainer container,
  Widget app, {
  required Future<void> Function() afterFirstFrame,
}) async {
  await runAppWithSavedTheme(container, app);
  await WidgetsBinding.instance.endOfFrame;
  await afterFirstFrame();
}
