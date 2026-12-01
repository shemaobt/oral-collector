import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/recording_description.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_field.dart';
import 'save_recording_notifier.dart';
import 'save_step_frame.dart';

class WhatAboutStep extends ConsumerStatefulWidget {
  const WhatAboutStep({
    super.key,
    required this.target,
    required this.recording,
    required this.onBack,
    required this.onSave,
    required this.later,
  });

  final SaveRecordingTarget target;
  final Widget recording;
  final VoidCallback onBack;
  final VoidCallback onSave;
  final Widget later;

  @override
  ConsumerState<WhatAboutStep> createState() => _WhatAboutStepState();
}

class _WhatAboutStepState extends ConsumerState<WhatAboutStep> {
  late final _text = TextEditingController(
    text: ref.read(saveRecordingProvider(widget.target)).description,
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = saveRecordingProvider(widget.target);
    ref.listen(provider.select((s) => s.description), (_, description) {
      if (description != _text.text) _text.text = description;
    });
    final state = ref.watch(provider);
    final missing = missingDescriptionGraphemes(state.description);
    final meta = Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(color: AppColors.of(context).secondary);
    return SaveStepFrame(
      step: 2,
      onBack: widget.onBack,
      recording: widget.recording,
      title: l10n.saveForm_whatAbout,
      later: widget.later,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          AppField(
            controller: _text,
            minLines: 5,
            maxLines: 10,
            keyboardType: TextInputType.multiline,
            textCapitalization: TextCapitalization.sentences,
            onChanged: ref.read(provider.notifier).describe,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  l10n.saveForm_atLeastLetters(minDescriptionGraphemes),
                  style: meta,
                ),
                if (missing > 0)
                  Text(l10n.saveForm_lettersMissing(missing), style: meta),
              ],
            ),
          ),
        ],
      ),
      foot: AppButton(
        label: l10n.common_save,
        onPressed: state.canSave ? widget.onSave : null,
      ),
    );
  }
}
