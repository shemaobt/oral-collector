import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/big_choice.dart';
import '../../../project/presentation/notifiers/project_notifier.dart';
import '../../../storyteller/domain/entities/storyteller.dart';
import '../../../storyteller/presentation/notifiers/project_storytellers_notifier.dart';
import '../../../storyteller/presentation/notifiers/recent_storytellers.dart';
import '../../../storyteller/presentation/widgets/storyteller_picker.dart';
import 'save_recording_notifier.dart';
import 'save_step_frame.dart';

class WhoToldStep extends ConsumerWidget {
  const WhoToldStep({
    super.key,
    required this.target,
    required this.recording,
    required this.onChosen,
    required this.later,
    required this.foot,
  });

  final SaveRecordingTarget target;
  final Widget recording;
  final VoidCallback onChosen;
  final Widget later;
  final Widget foot;

  @override
  Widget build(BuildContext context, WidgetRef ref) => SaveStepFrame(
    step: 1,
    recording: recording,
    title: AppLocalizations.of(context).saveForm_whoTold,
    later: later,
    foot: foot,
    body: WhoToldChoices(target: target, onChosen: onChosen),
  );
}

class WhoToldChoices extends ConsumerWidget {
  const WhoToldChoices({
    super.key,
    required this.target,
    required this.onChosen,
  });

  final SaveRecordingTarget target;
  final VoidCallback onChosen;

  @override
  Widget build(BuildContext context, WidgetRef ref) => StorytellerChoices(
    projectId: ref.watch(
      projectNotifierProvider.select((s) => s.activeProject?.id),
    ),
    chosenId: ref.watch(
      saveRecordingProvider(target).select((s) => s.storytellerId),
    ),
    onChosen: (storyteller) {
      ref.read(saveRecordingProvider(target).notifier).choose(storyteller.id);
      onChosen();
    },
  );
}

class StorytellerChoices extends ConsumerStatefulWidget {
  const StorytellerChoices({
    super.key,
    required this.projectId,
    required this.chosenId,
    required this.onChosen,
  });

  final String? projectId;
  final String? chosenId;
  final ValueChanged<Storyteller> onChosen;

  @override
  ConsumerState<StorytellerChoices> createState() => _StorytellerChoicesState();
}

class _StorytellerChoicesState extends ConsumerState<StorytellerChoices> {
  Storyteller? _picked;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final chosen = widget.chosenId;
    final recent = [
      for (final s
          in ref.watch(recentStorytellersProvider).valueOrNull ??
              const <Storyteller>[])
        if (s.projectId == widget.projectId) s,
    ];
    final shown = _withChosen(recent, chosen);

    Future<void> chooseAnother() async {
      final projectId = widget.projectId;
      if (projectId == null) return;
      final picked = await showStorytellerPickerSheet(
        context,
        projectId: projectId,
        showAddNew: true,
        chosenId: chosen,
      );
      if (picked == null || !mounted) return;
      setState(() => _picked = picked);
      widget.onChosen(picked);
    }

    return BigChoiceRow(
      choices: [
        for (final storyteller in shown)
          BigChoice.person(
            label: storyteller.name,
            initials: _initials(storyteller.name),
            chosen: storyteller.id == chosen,
            onTap: () => widget.onChosen(storyteller),
          ),
        BigChoice.person(
          label: l10n.saveForm_other,
          semanticLabel: l10n.saveForm_otherPerson,
          chosen: false,
          onTap: chooseAnother,
        ),
      ],
    );
  }

  List<Storyteller> _withChosen(List<Storyteller> recent, String? chosen) {
    if (chosen == null || recent.any((s) => s.id == chosen)) return recent;
    final picked = _picked;
    final storyteller = picked?.id == chosen
        ? picked
        : ref
              .watch(projectStorytellersNotifierProvider)
              .storytellers
              .where((s) => s.id == chosen)
              .firstOrNull;
    if (storyteller == null) return recent;
    return [storyteller, ...recent.take(recentStorytellerCount - 1)];
  }
}

String _initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  return [
    parts.first,
    if (parts.length > 1) parts.last,
  ].map((part) => part.characters.take(1)).join().toUpperCase();
}
