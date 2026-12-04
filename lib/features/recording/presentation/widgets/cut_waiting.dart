import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_disc.dart';
import '../../../../shared/widgets/app_tile.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/clay_bar.dart';
import '../../domain/entities/local_recording_entity.dart';
import 'cut_top.dart';

class CutWaitingBody extends StatelessWidget {
  const CutWaitingBody({
    super.key,
    required this.recording,
    required this.onLeave,
    required this.card,
  });

  final LocalRecordingEntity? recording;
  final VoidCallback onLeave;
  final Widget card;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 18),
      child: Column(
        spacing: 18,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: CutTop(
              title: AppLocalizations.of(context).trim_cutTitle,
              recording: recording,
              onLeave: onLeave,
            ),
          ),
          card,
        ],
      ),
    );
  }
}

class CutOpeningCard extends StatelessWidget {
  const CutOpeningCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      image: true,
      label: AppLocalizations.of(context).trim_opening,
      child: const AppTile(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        child: Column(
          spacing: 14,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClayBar(height: 56),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _ShortBar(22),
                _ShortBar(28),
                _ShortBar(18),
                SizedBox.shrink(),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ShortBar extends StatelessWidget {
  const _ShortBar(this.percent);

  final int percent;

  @override
  Widget build(BuildContext context) => Flexible(
    flex: percent,
    fit: FlexFit.tight,
    child: const ClayBar(height: 12),
  );
}

class CutNotOpenedCard extends StatelessWidget {
  const CutNotOpenedCard({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return AppTile(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
      child: Column(
        spacing: 14,
        children: [
          const AppDisc(
            size: DiscSize.sign,
            tone: DiscTone.failed,
            child: BrushSign(Sign.file, size: 30),
          ),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge!.copyWith(
              fontSize: 17,
              color: colors.foreground,
            ),
          ),
          if (onRetry != null)
            AppButton(
              label: AppLocalizations.of(context).common_retry,
              sign: Sign.again,
              tone: HandCutButtonTone.quiet,
              size: HandCutButtonSize.small,
              onPressed: onRetry,
            ),
        ],
      ),
    );
  }
}
