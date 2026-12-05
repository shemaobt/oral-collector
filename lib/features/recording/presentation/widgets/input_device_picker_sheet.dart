import 'package:flutter/material.dart' show Theme;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_choice.dart';
import '../../../../shared/widgets/app_rule.dart';
import '../../../../shared/widgets/app_selector.dart';
import '../../../../shared/widgets/app_window.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/needs_you_block.dart';
import '../../../../shared/widgets/pressable.dart';
import '../../../../shared/widgets/quiet_line.dart';
import '../../../../shared/widgets/round_button.dart';
import '../../../../shared/widgets/still_rows.dart';
import '../notifiers/input_device_notifier.dart';
import '../notifiers/recording_session_notifier.dart';
import '../notifiers/recording_session_state.dart';

class InputDevicePickerSheet extends ConsumerStatefulWidget {
  const InputDevicePickerSheet({super.key});

  @override
  ConsumerState<InputDevicePickerSheet> createState() =>
      _InputDevicePickerSheetState();
}

class _InputDevicePickerSheetState
    extends ConsumerState<InputDevicePickerSheet> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(inputDeviceNotifierProvider.notifier).refresh(),
    );
  }

  Future<void> _choose(String? id) async {
    await ref.read(inputDeviceNotifierProvider.notifier).setSelected(id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(inputDeviceNotifierProvider);
    final sensitivity =
        ref.watch(noiseSensitivityProvider).value ?? NoiseSensitivity.medium;
    final window = AppWindow.contains(context);
    final devices = [
      for (final device in state.availableDevices)
        if (device.label.isNotEmpty) device,
    ];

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
            const _Title(),
            if (state.isEnumerating)
              const StillRows()
            else ...[
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  children: [
                    _DeviceRow(
                      label: ref.watch(isWebPlatformProvider)
                          ? l10n.profile_browserDefault
                          : l10n.recording_builtInMicrophone,
                      chosen: state.selectedDeviceId == null,
                      last: devices.isEmpty,
                      onTap: () => _choose(null),
                    ),
                    for (final (index, device) in devices.indexed)
                      _DeviceRow(
                        label: device.label,
                        chosen: device.id == state.selectedDeviceId,
                        last: index == devices.length - 1,
                        onTap: () => _choose(device.id),
                      ),
                  ],
                ),
              ),
              if (state.permissionDenied)
                NeedsYouBlock(
                  title: l10n.sendState_needsYou,
                  text: l10n.recording_micPermissionDenied,
                )
              else if (state.permissionNotYetGranted)
                NeedsYouBlock(
                  title: l10n.sendState_needsYou,
                  text: l10n.recording_micPermissionNeeded,
                  action: AppButton(
                    label: l10n.recording_micPermissionButton,
                    onPressed: () => ref
                        .read(inputDeviceNotifierProvider.notifier)
                        .requestPermissionThenRefresh(),
                  ),
                )
              else if (devices.isEmpty)
                QuietLine(
                  sign: Sign.micOff,
                  text: l10n.recording_noDevicesFound,
                  fill: true,
                ),
            ],
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                l10n.recording_sensitivity,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 13,
                  color: AppColors.of(context).secondary,
                ),
              ),
            ),
            AppSelector(
              labels: [
                l10n.recording_sensitivityLow,
                l10n.recording_sensitivityMed,
                l10n.recording_sensitivityHigh,
              ],
              selectedIndex: sensitivity.index,
              onChanged: (index) => ref
                  .read(noiseSensitivityProvider.notifier)
                  .choose(NoiseSensitivity.values[index]),
            ),
          ],
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.recording_selectMicrophone,
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                fontSize: AppWindow.contains(context) ? 30 : 32,
                height: 1.1,
              ),
            ),
          ),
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

class _DeviceRow extends StatelessWidget {
  const _DeviceRow({
    required this.label,
    required this.chosen,
    required this.last,
    required this.onTap,
  });

  final String label;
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
