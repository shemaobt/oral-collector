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
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(saveRecordingProvider(widget.target));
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
          DescriptionField(target: widget.target, minLines: 5),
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

class DescriptionField extends ConsumerStatefulWidget {
  const DescriptionField({
    super.key,
    required this.target,
    required this.minLines,
    this.semanticLabel,
  });

  final SaveRecordingTarget target;
  final int minLines;
  final String? semanticLabel;

  @override
  ConsumerState<DescriptionField> createState() => _DescriptionFieldState();
}

class _DescriptionFieldState extends ConsumerState<DescriptionField> {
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
    final provider = saveRecordingProvider(widget.target);
    ref.listen(provider.select((s) => s.description), (_, description) {
      if (description != _text.text) _text.text = description;
    });
    final field = AppField(
      controller: _text,
      minLines: widget.minLines,
      maxLines: 10,
      keyboardType: TextInputType.multiline,
      textCapitalization: TextCapitalization.sentences,
      onChanged: ref.read(provider.notifier).describe,
    );
    final label = widget.semanticLabel;
    return label == null ? field : Semantics(label: label, child: field);
  }
}
