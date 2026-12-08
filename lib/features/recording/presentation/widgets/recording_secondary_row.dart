import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';

class RecordingSecondaryRow extends StatelessWidget {
  const RecordingSecondaryRow({super.key, required this.classification});

  final String classification;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final muted = Theme.of(
      context,
    ).textTheme.bodyMedium!.copyWith(fontSize: 15, color: colors.secondary);
    final line = AppLocalizations.of(
      context,
    ).recording_alsoClassifiedAsLine(classification);
    final start = line.indexOf(classification);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: line.substring(0, start)),
                TextSpan(
                  text: classification,
                  style: muted.copyWith(
                    color: colors.foreground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextSpan(text: line.substring(start + classification.length)),
              ],
            ),
            style: muted,
          ),
        ),
      ),
    );
  }
}
