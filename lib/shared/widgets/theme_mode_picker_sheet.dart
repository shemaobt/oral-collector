import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/theme_mode_provider.dart';
import '../../l10n/app_localizations.dart';
import 'app_window.dart';
import 'locale_picker_sheet.dart';

String themeModeLabel(AppLocalizations l10n, ThemeMode mode) => switch (mode) {
  ThemeMode.system => l10n.profile_appearanceDevice,
  ThemeMode.light => l10n.profile_appearanceLight,
  ThemeMode.dark => l10n.profile_appearanceDark,
};

class ThemeModePickerSheet extends ConsumerWidget {
  const ThemeModePickerSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final current = ref.watch(themeModeProvider);
    final window = AppWindow.contains(context);
    return SafeArea(
      top: false,
      minimum: EdgeInsets.only(bottom: window ? 0 : 54),
      child: Padding(
        padding: window
            ? EdgeInsets.zero
            : const EdgeInsets.fromLTRB(
                SpacingScale.s20,
                SpacingScale.s24,
                SpacingScale.s20,
                0,
              ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            PickerTitle(title: l10n.profile_appearance, closable: !window),
            for (final mode in ThemeMode.values)
              PickerRow(
                label: themeModeLabel(l10n, mode),
                chosen: mode == current,
                last: mode == ThemeMode.values.last,
                onTap: () {
                  ref.read(themeModeProvider.notifier).setThemeMode(mode);
                  Navigator.pop(context);
                },
              ),
          ],
        ),
      ),
    );
  }
}
