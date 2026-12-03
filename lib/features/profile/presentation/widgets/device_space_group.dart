import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/widgets/app_row.dart';
import '../../../../shared/widgets/app_switch.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/clay_bar.dart';
import '../../../../shared/widgets/pressable.dart';
import '../../../../shared/widgets/row_group.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../recording/presentation/notifiers/recording_session_notifier.dart';
import '../notifiers/profile_notifier.dart';

const double _headerGap = 6;
const double _leadGap = 14;
const double _barGap = 8;
const double _nextSize = 14;

class DeviceSpaceGroup extends ConsumerWidget {
  const DeviceSpaceGroup({
    super.key,
    required this.autoRemove,
    required this.onAutoRemoveChanged,
    required this.onFreeUp,
  });

  final bool autoRemove;
  final ValueChanged<bool> onAutoRemoveChanged;
  final VoidCallback onFreeUp;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: l10n.profile_deviceSpace),
        const SizedBox(height: _headerGap),
        RowGroup(
          children: [
            MergeSemantics(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTap: () => onAutoRemoveChanged(!autoRemove),
                child: AppRow(
                  kind: AppRowKind.status,
                  lead: const BrushSign(Sign.trash),
                  title: l10n.profile_autoRemove,
                  state: AppSwitch(
                    on: autoRemove,
                    onChanged: onAutoRemoveChanged,
                  ),
                ),
              ),
            ),
            if (!ref.watch(isWebPlatformProvider)) ...[
              _space(context, l10n, ref),
              Pressable(
                onTap: onFreeUp,
                child: AppRow(
                  kind: AppRowKind.status,
                  lead: const BrushSign(Sign.eraser),
                  title: l10n.profile_clearCache,
                  state: BrushSign(
                    Sign.next,
                    size: _nextSize,
                    color: AppColors.of(context).secondary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _space(BuildContext context, AppLocalizations l10n, WidgetRef ref) {
    final unmeasurable = AppRow(
      kind: AppRowKind.status,
      lead: const BrushSign(Sign.device),
      title: l10n.profile_freeSpaceUnknown,
      detail: l10n.profile_cannotMeasure,
    );
    String size(int bytes) => formatFileSize(bytes, locale: l10n.localeName);
    return ref
        .watch(deviceSpaceProvider)
        .when(
          loading: () => const _Measuring(),
          error: (_, _) => unmeasurable,
          data: (space) => space.totalBytes <= 0
              ? unmeasurable
              : AppRow(
                  kind: AppRowKind.status,
                  lead: const BrushSign(Sign.device),
                  title: l10n.profile_freeSpace(size(space.freeBytes)),
                  detail: l10n.profile_recordingsUse(size(space.usedBytes)),
                ),
        );
  }
}

class _Measuring extends StatelessWidget {
  const _Measuring();

  @override
  Widget build(BuildContext context) {
    const kind = AppRowKind.status;
    return Semantics(
      image: true,
      label: AppLocalizations.of(context).common_loading,
      excludeSemantics: true,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: kind.pad),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: kind.height),
          child: Row(
            spacing: _leadGap,
            children: [
              SizedBox(
                width: kind.leadWidth,
                child: BrushSign(
                  Sign.device,
                  color: AppColors.of(context).foreground,
                ),
              ),
              const Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: _barGap,
                  children: [
                    FractionallySizedBox(widthFactor: 0.46, child: ClayBar()),
                    FractionallySizedBox(
                      widthFactor: 0.64,
                      child: ClayBar(height: 10),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
