import 'package:flutter/widgets.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_selector.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../domain/volume_step.dart';

class VolumeSection extends StatelessWidget {
  const VolumeSection({super.key, required this.step, required this.onChanged});

  final VolumeStep step;
  final ValueChanged<VolumeStep> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: l10n.trim_volume),
        const SizedBox(height: 6),
        AppSelector(
          labels: [
            l10n.trim_volumeQuieter,
            l10n.trim_volumeNormal,
            l10n.trim_volumeLouder,
          ],
          selectedIndex: step.index,
          onChanged: (index) => onChanged(VolumeStep.values[index]),
        ),
      ],
    );
  }
}
