import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_link.dart';

const double _linkGap = 10;

class RecordingSecondaryRow extends StatelessWidget {
  const RecordingSecondaryRow({
    super.key,
    required this.classification,
    this.onChange,
  });

  final String classification;
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final l10n = AppLocalizations.of(context);
    final muted = Theme.of(
      context,
    ).textTheme.bodyMedium!.copyWith(fontSize: 15, color: colors.secondary);
    final line = l10n.recording_alsoClassifiedAsLine(classification);
    final start = line.indexOf(classification);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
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
                      TextSpan(
                        text: line.substring(start + classification.length),
                      ),
                    ],
                  ),
                  style: muted,
                ),
              ),
              if (onChange case final change?) ...[
                const SizedBox(width: _linkGap - AppLink.flushInset),
                AppLink(
                  label: l10n.recording_secondChange,
                  onPressed: change,
                  flush: true,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
