import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../../shared/widgets/app_mark.dart';
import '../../shared/widgets/entrance_glass.dart';
import '../auth/auth_notifier.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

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
class StartupSplash extends StatelessWidget {
  const StartupSplash({super.key});

  @override
  Widget build(BuildContext context) {
    return MediaQuery.fromView(
      view: View.of(context),
      child: Builder(
        builder: (context) {
          final dark =
              MediaQuery.platformBrightnessOf(context) == Brightness.dark;
          final theme = dark ? AppTheme.darkTheme : AppTheme.lightTheme;
          return Directionality(
            textDirection: TextDirection.ltr,
            child: Theme(
              data: theme,
              child: Localizations(
                locale: const Locale('en'),
                delegates: const [
                  DefaultWidgetsLocalizations.delegate,
                  AppLocalizations.delegate,
                ],
                child: Material(
                  color: theme.scaffoldBackgroundColor,
                  child: const _OpeningMark(),
                ),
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
            ExcludeSemantics(
              child: Text(
                AppLocalizations.of(context).appTitle,
                style: AppTheme.innerTitle(foreground),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
