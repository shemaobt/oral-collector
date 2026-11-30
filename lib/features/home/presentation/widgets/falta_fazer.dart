import 'package:flutter/widgets.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/slab_card.dart';

class FaltaFazer extends StatelessWidget {
  const FaltaFazer({
    super.key,
    required this.unsavedCount,
    required this.notSentCount,
    this.notFinishedCount = 0,
    required this.incompleteCount,
    required this.onSave,
    required this.onResolve,
    required this.onComplete,
    required this.onContinue,
    this.padding = EdgeInsets.zero,
  });

  final int unsavedCount;
  final int notSentCount;
  final int notFinishedCount;
  final int incompleteCount;
  final VoidCallback onSave;
  final VoidCallback onResolve;
  final VoidCallback onComplete;
  final VoidCallback onContinue;
  final EdgeInsetsGeometry padding;

  bool get isEmpty =>
      unsavedCount + notSentCount + notFinishedCount + incompleteCount == 0;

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
      if (notSentCount > 0)
        SlabRow(
          count: notSentCount,
          label: l10n.home_notSent,
          action: l10n.home_resolve,
          onTap: onResolve,
        ),
      if (notFinishedCount > 0)
        SlabRow(
          count: notFinishedCount,
          label: l10n.home_notFinished,
          action: l10n.common_continue,
          onTap: onContinue,
        ),
      if (incompleteCount > 0)
        SlabRow(
          count: incompleteCount,
          label: l10n.home_incomplete,
          action: l10n.home_complete,
          onTap: onComplete,
        ),
    ];
    if (isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: padding,
      child: SlabCard(title: l10n.home_needsDoing, rows: rows),
    );
  }
}
