import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_row.dart';
import '../../../../shared/widgets/app_switch.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/progress_beads.dart';
import '../../../../shared/widgets/row_group.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../sync/presentation/notifiers/sync_state.dart';

const double _headerGap = 6;

class SendGroup extends StatelessWidget {
  const SendGroup({
    super.key,
    required this.syncState,
    required this.onSendNow,
    required this.onWifiOnlyChanged,
  });

  final SyncState syncState;
  final VoidCallback onSendNow;
  final ValueChanged<bool> onWifiOnlyChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: l10n.profile_send),
        const SizedBox(height: _headerGap),
        RowGroup(
          children: [
            MergeSemantics(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTap: () => onWifiOnlyChanged(!syncState.autoUploadWifiOnly),
                child: AppRow(
                  kind: AppRowKind.status,
                  lead: const BrushSign(Sign.up),
                  title: l10n.profile_wifiOnly,
                  state: AppSwitch(
                    on: syncState.autoUploadWifiOnly,
                    onChanged: onWifiOnlyChanged,
                  ),
                ),
              ),
            ),
            _status(context, l10n),
          ],
        ),
      ],
    );
  }

  Widget _status(BuildContext context, AppLocalizations l10n) {
    final count = syncState.pendingCount;
    if (count > 0 && syncState.uploadingId != null) {
      return _sending(context, l10n);
    }
    if (syncState.webSendingCount > 0) {
      return AppRow(
        kind: AppRowKind.status,
        lead: const BrushSign(Sign.up),
        title: l10n.profile_sendingCount(syncState.webSendingCount),
      );
    }
    final lastSend = syncState.lastSentAt;
    final online = syncState.isOnline;
    final stopped = count == 0 ? syncState.stoppedCount : 0;
    return AppRow(
      kind: AppRowKind.status,
      lead: stopped > 0
          ? BrushSign(Sign.info, color: AppColors.of(context).error)
          : BrushSign(switch (count) {
              0 => Sign.check,
              _ => online ? Sign.up : Sign.offline,
            }),
      title: switch (count) {
        0 when stopped > 0 => l10n.profile_stoppedSending(stopped),
        0 => l10n.profile_allSent,
        _ when online => l10n.profile_waitingToSend(count),
        _ => l10n.home_waitingInternet(count),
      },
      detail: lastSend == null
          ? null
          : l10n.profile_lastSync(
              formatWhen(
                lastSend,
                now: DateTime.now(),
                locale: l10n.localeName,
                l10n: l10n,
              ),
            ),
      state: count == 0
          ? null
          : AppButton(
              label: l10n.profile_syncNow,
              tone: HandCutButtonTone.quietOnCard,
              size: HandCutButtonSize.small,
              onPressed: online ? onSendNow : null,
            ),
    );
  }

  Widget _sending(BuildContext context, AppLocalizations l10n) {
    final percent = syncState.syncProgress;
    return AppRow(
      kind: AppRowKind.status,
      lead: const BrushSign(Sign.up),
      title: l10n.profile_sendingCount(syncState.pendingCount),
      state: Text(
        formatPercent(percent, l10n.localeName),
        style: Theme.of(
          context,
        ).textTheme.labelMedium?.copyWith(color: AppColors.of(context).deep),
      ),
      below: ProgressBeads(percent: percent),
    );
  }
}
