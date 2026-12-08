import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_tile.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/clay_bar.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/still_rows.dart';

class HoursLead extends StatelessWidget {
  const HoursLead({super.key});

  @override
  Widget build(BuildContext context) => Text(
    AppLocalizations.of(context).projectHours_lead,
    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
      fontSize: 15,
      height: 1.45,
      color: AppColors.of(context).secondary,
    ),
  );
}

class HoursOffline extends StatelessWidget {
  const HoursOffline({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return EmptyState.sign(
      sign: Sign.offline,
      tone: EmptyTone.failed,
      title: l10n.projectSettings_noInternet,
      description: l10n.projectHours_noInternetDescription,
      padding: const EdgeInsets.fromLTRB(26, 0, 26, 60),
      titleGap: 20,
      action: AppButton(
        label: l10n.common_retry,
        sign: Sign.again,
        tone: HandCutButtonTone.quiet,
        size: HandCutButtonSize.small,
        onPressed: onRetry,
      ),
    );
  }
}

class StillHourSections extends StatelessWidget {
  const StillHourSections({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 18,
      children: [
        for (var i = 0; i < 2; i++)
          const Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 6,
            children: [
              Padding(
                padding: EdgeInsets.all(SpacingScale.s4),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: ClayBar(width: 150, height: 26),
                ),
              ),
              AppTile(padding: EdgeInsets.all(18), child: StillRows()),
            ],
          ),
      ],
    );
  }
}
