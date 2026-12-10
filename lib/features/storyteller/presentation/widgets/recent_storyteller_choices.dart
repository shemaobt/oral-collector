import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_filter_choice.dart';
import '../../../../shared/widgets/app_link.dart';
import '../../../../shared/widgets/app_window.dart';
import '../../../../shared/widgets/big_choice.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../recording/presentation/notifiers/filter_storytellers.dart';
import '../notifiers/project_storytellers_notifier.dart';
import 'storyteller_picker.dart';

String _initials(String name) {
  final words = name.trim().split(RegExp(r'\s+'));
  if (words.first.isEmpty) return '';
  final last = words.length > 1 ? words.last.characters.first : '';
  return (words.first.characters.first + last).toUpperCase();
}

class RecentStorytellerChoices extends ConsumerWidget {
  const RecentStorytellerChoices({
    super.key,
    required this.projectId,
    required this.chosenId,
    required this.onChanged,
  });

  final String projectId;
  final String? chosenId;
  final ValueChanged<String?> onChanged;

  Future<void> _pickOther(BuildContext context) async {
    final picked = await showStorytellerPickerSheet(
      context,
      projectId: projectId,
    );
    if (picked != null && picked.id != chosenId) onChanged(picked.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recents = ref.watch(filterStorytellersProvider);
    final FilterStoryteller? picked = recents.any((s) => s.id == chosenId)
        ? null
        : ref
              .watch(projectStorytellersNotifierProvider)
              .storytellers
              .where((s) => s.id == chosenId)
              .map((s) => (id: s.id, name: s.name))
              .firstOrNull;
    if (AppWindow.contains(context)) {
      return _chips(context, [...recents, ?picked]);
    }
    BigChoice choice(FilterStoryteller s) => BigChoice.person(
      label: s.name,
      initials: _initials(s.name),
      chosen: s.id == chosenId,
      onTap: () => onChanged(s.id == chosenId ? null : s.id),
    );
    return BigChoiceRow(
      choices: [
        for (final s in recents) choice(s),
        if (picked != null)
          choice(picked)
        else
          BigChoice.person(
            label: AppLocalizations.of(context).filters_otherStoryteller,
            sign: Sign.search,
            chosen: false,
            onTap: () => _pickOther(context),
          ),
      ],
    );
  }

  Widget _chips(BuildContext context, List<FilterStoryteller> storytellers) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        Wrap(
          spacing: SpacingScale.s8,
          runSpacing: SpacingScale.s8,
          children: [
            AppFilterChoice(
              label: l10n.filters_anyStoryteller,
              chosen: chosenId == null,
              onTap: () => onChanged(null),
            ),
            for (final s in storytellers)
              AppFilterChoice(
                label: s.name,
                chosen: s.id == chosenId,
                onTap: () => onChanged(s.id),
              ),
          ],
        ),
        AppLink(
          label: l10n.filters_searchOtherStoryteller,
          sign: Sign.search,
          flush: true,
          onPressed: () => _pickOther(context),
        ),
      ],
    );
  }
}
