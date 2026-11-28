import 'package:flutter/widgets.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/slab_card.dart';

class FaltaFazer extends StatelessWidget {
  const FaltaFazer({
    super.key,
    required this.unsavedCount,
    required this.incompleteCount,
    required this.onSave,
    required this.onComplete,
    this.padding = EdgeInsets.zero,
  });

  final int unsavedCount;
  final int incompleteCount;
  final VoidCallback onSave;
  final VoidCallback onComplete;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rows = [
      if (unsavedCount > 0)
        SlabRow(
          count: unsavedCount,
          label: l10n.home_toSave,
          action: l10n.common_save,
          onTap: onSave,
        ),
      if (incompleteCount > 0)
        SlabRow(
          count: incompleteCount,
          label: l10n.home_incomplete,
          action: l10n.home_complete,
          onTap: onComplete,
        ),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: padding,
      child: SlabCard(title: l10n.home_needsDoing, rows: rows),
    );
  }
}
