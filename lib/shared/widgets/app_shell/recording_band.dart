import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../l10n/app_localizations.dart';
import '../../utils/format.dart';
import '../brush_sign.dart';
import '../hand_cut_button_style.dart';

class RecordingBand extends StatelessWidget {
  const RecordingBand({super.key, required this.elapsed, required this.onTap});

  final Duration elapsed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const size = HandCutButtonSize.band;
    return Semantics(
      label: l10n.nav_recordingBandSpoken(
        elapsed.inHours,
        elapsed.inMinutes.remainder(60),
        elapsed.inSeconds.remainder(60),
      ),
      button: true,
      excludeSemantics: true,
      onTap: onTap,
      child: SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: onTap,
          style: handCutButtonStyle(
            AppColors.of(context),
            PrintedShadows.of(context),
            HandCutButtonTone.record,
            Theme.of(context).textTheme.labelLarge,
            size: size,
            dark: Theme.of(context).brightness == Brightness.dark,
          ),
          child: Row(
            children: [
              BrushSign(Sign.mic, size: size.signSize),
              SizedBox(width: size.signGap),
              Expanded(
                child: Text(
                  l10n.nav_recordingBand(formatClock(elapsed)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(l10n.common_back),
            ],
          ),
        ),
      ),
    );
  }
}
