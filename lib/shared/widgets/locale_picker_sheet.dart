import 'package:flutter/material.dart' show Theme;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/locale_provider.dart';
import '../../core/l10n/supported_locales.dart';
import '../../core/theme/app_spacing.dart';
import '../../l10n/app_localizations.dart';
import 'app_choice.dart';
import 'app_rule.dart';
import 'app_window.dart';
import 'brush_sign.dart';
import 'pressable.dart';
import 'round_button.dart';

class LocalePickerSheet extends ConsumerWidget {
  const LocalePickerSheet({super.key, this.closable = true});

  final bool closable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentCode =
        ref.watch(localeProvider)?.languageCode ??
        AppLocalizations.of(context).localeName;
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
            PickerTitle(
              title: AppLocalizations.of(context).locale_selectLanguage,
              closable: closable,
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                children: [
                  for (final (index, locale) in supportedLocales.indexed)
                    PickerRow(
                      label:
                          localeNativeNames[locale.languageCode] ??
                          locale.languageCode,
                      locale: locale,
                      chosen: locale.languageCode == currentCode,
                      last: index == supportedLocales.length - 1,
                      onTap: () {
                        ref.read(localeProvider.notifier).setLocale(locale);
                        Navigator.pop(context);
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PickerTitle extends StatelessWidget {
  const PickerTitle({super.key, required this.title, this.closable = true});

  final String title;
  final bool closable;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                fontSize: AppWindow.contains(context) ? 30 : 32,
                height: 1.1,
              ),
            ),
          ),
          if (closable)
            RoundButton.sign(
              sign: Sign.plus,
              size: RoundButtonSize.small,
              turns: 0.125,
              tone: RoundButtonTone.onCard,
              semanticLabel: l10n.common_close,
              onPressed: () => Navigator.pop(context),
            ),
        ],
      ),
    );
  }
}

class PickerRow extends StatelessWidget {
  const PickerRow({
    super.key,
    required this.label,
    this.locale,
    required this.chosen,
    required this.last,
    required this.onTap,
  });

  final String label;
  final Locale? locale;
  final bool chosen;
  final bool last;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      selected: chosen,
      inMutuallyExclusiveGroup: true,
      localeForSubtree: locale,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: Pressable(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              constraints: const BoxConstraints(minHeight: 54),
              padding: const EdgeInsets.symmetric(vertical: SpacingScale.s8),
              child: Row(
                spacing: 14,
                children: [
                  AppChoice(chosen: chosen, onChosen: onTap),
                  Expanded(
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontSize: 17,
                        height: 1.25,
                        fontWeight: chosen ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (!last) const AppRule(),
          ],
        ),
      ),
    );
  }
}
