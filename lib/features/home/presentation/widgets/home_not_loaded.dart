import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_disc.dart';
import '../../../../shared/widgets/app_tile.dart';
import '../../../../shared/widgets/brush_sign.dart';

const double _gap = 14;

class HomeNotLoaded extends StatelessWidget {
  const HomeNotLoaded({super.key, required this.onRetry, this.message});

  final VoidCallback onRetry;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppTile(
      padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(
            child: AppDisc(
              size: DiscSize.sign,
              tone: DiscTone.failed,
              child: BrushSign(Sign.offline),
            ),
          ),
          const SizedBox(height: _gap),
          Text(
            message ?? l10n.home_loadFailed,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppColors.of(context).foreground,
            ),
          ),
          const SizedBox(height: _gap),
          Center(
            child: AppButton(
              label: l10n.common_retry,
              sign: Sign.again,
              tone: HandCutButtonTone.quietOnCard,
              size: HandCutButtonSize.small,
              onPressed: onRetry,
            ),
          ),
        ],
      ),
    );
  }
}
