import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/content_l10n.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/row_group.dart';
import '../../domain/entities/register.dart';
import 'save_recording_notifier.dart';
import 'save_step_frame.dart';
import 'subcategory_step.dart';

class RegisterStep extends ConsumerWidget {
  const RegisterStep({
    super.key,
    required this.target,
    required this.recording,
    required this.onBack,
    required this.onChosen,
    required this.later,
  });

  final SaveRecordingTarget target;
  final Widget recording;
  final VoidCallback onBack;
  final ValueChanged<Register> onChosen;
  final Widget later;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final busy = ref.watch(
      saveRecordingProvider(target).select((s) => s.classifying),
    );
    return SaveStepFrame(
      step: 5,
      onBack: onBack,
      recording: recording,
      title: l10n.saveForm_howWasSpeech,
      later: later,
      body: RowGroup(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
        children: [
          for (final register in kRegisters)
            SaveChoiceRow(
              name: localizedRegisterName(l10n, register.name),
              onTap: busy ? null : () => onChosen(register),
            ),
        ],
      ),
    );
  }
}
