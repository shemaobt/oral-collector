import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/l10n/supported_locales.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/theme_mode_provider.dart';
import '../../../../shared/widgets/app_row.dart';
import '../../../../shared/widgets/app_sheet.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/locale_picker_sheet.dart';
import '../../../../shared/widgets/pressable.dart';
import '../../../../shared/widgets/row_group.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../../shared/widgets/theme_mode_picker_sheet.dart';
import '../../../recording/presentation/notifiers/input_device_notifier.dart';
import '../../../recording/presentation/notifiers/recording_session_notifier.dart';
import '../../../recording/presentation/widgets/input_device_picker_sheet.dart';
import '../../../screen_tips/presentation/seen_tips_notifier.dart';

const double _headerGap = 6;
const double _nextSize = 14;
const double _windowWidth = 480;

class DeviceGroup extends ConsumerStatefulWidget {
  const DeviceGroup({super.key});

  @override
  ConsumerState<DeviceGroup> createState() => _DeviceGroupState();
}

class _DeviceGroupState extends ConsumerState<DeviceGroup> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      ref.read(inputDeviceNotifierProvider.notifier).refresh();
    });
  }

  void _open(VoidCallback sheet, Widget content, {bool scrollable = false}) {
    if (MediaQuery.sizeOf(context).width < AppShell.wideBreakpoint) {
      return sheet();
    }
    showAppChoiceSheet<void>(
      context: context,
      windowWidth: _windowWidth,
      scrollable: scrollable,
      builder: (_) => content,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final input = ref.watch(inputDeviceNotifierProvider).selectedDevice?.label;
    final mode = ref.watch(themeModeProvider);
    final next = BrushSign(
      Sign.next,
      size: _nextSize,
      color: AppColors.of(context).secondary,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: l10n.profile_device),
        const SizedBox(height: _headerGap),
        RowGroup(
          children: [
            Pressable(
              onTap: () => _open(
                () => showAppSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  useSafeArea: true,
                  scrollable: false,
                  constraints: const BoxConstraints(maxWidth: 600),
                  builder: (_) => const LocalePickerSheet(),
                ),
                const LocalePickerSheet(),
              ),
              child: AppRow(
                kind: AppRowKind.status,
                lead: const BrushSign(Sign.globe),
                title: l10n.profile_language,
                detail: localeNativeNames[l10n.localeName],
                state: next,
              ),
            ),
            Pressable(
              onTap: () => _open(
                () => showAppSheet<void>(
                  context: context,
                  builder: (_) => const ThemeModePickerSheet(),
                ),
                const ThemeModePickerSheet(),
              ),
              child: AppRow(
                kind: AppRowKind.status,
                lead: const BrushSign(Sign.eye),
                title: l10n.profile_appearance,
                detail: themeModeLabel(l10n, mode),
                state: next,
              ),
            ),
            Pressable(
              onTap: () => _open(
                () => showAppSheet<void>(
                  context: context,
                  builder: (_) => const InputDevicePickerSheet(),
                ),
                const InputDevicePickerSheet(),
                scrollable: true,
              ),
              child: AppRow(
                kind: AppRowKind.status,
                lead: const BrushSign(Sign.mic),
                title: l10n.profile_defaultMicrophone,
                detail: input == null || input.isEmpty
                    ? ref.watch(isWebPlatformProvider)
                          ? l10n.profile_browserDefault
                          : l10n.profile_systemDefault
                    : input,
                state: next,
              ),
            ),
            if (!ref.watch(isWebPlatformProvider))
              Pressable(
                onTap: () => ref.read(seenTipsProvider.notifier).showAgain(),
                child: AppRow(
                  kind: AppRowKind.status,
                  lead: const BrushSign(Sign.again),
                  title: l10n.tips_showAgain,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
