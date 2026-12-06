import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/recording_description.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_rule.dart';
import '../../../../shared/widgets/app_word_button.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/section_header.dart';
import '../notifiers/recording_player_notifier.dart';
import '../notifiers/recording_session_notifier.dart';
import '../widgets/recording_player_controls.dart';
import 'save_recording_notifier.dart';
import 'web_classification.dart';
import 'web_title_field.dart';
import 'what_about_step.dart';
import 'who_told_step.dart';

const _twoColumns = 720.0;

class SaveRecordingWebPage extends ConsumerWidget {
  const SaveRecordingWebPage({
    super.key,
    required this.target,
    required this.recordedWhen,
    required this.datedTitle,
    required this.later,
    required this.onSend,
    required this.onDiscard,
  });

  final SaveRecordingTarget target;
  final String recordedWhen;
  final String datedTitle;
  final Widget later;
  final VoidCallback onSend;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final secondary = AppColors.of(context).secondary;
    final (:canSave, :sending) = ref.watch(
      saveRecordingProvider(
        target,
      ).select((s) => (canSave: s.canSave, sending: s.sending)),
    );
    final first = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 22,
        children: [
          Text(l10n.saveForm_whoTold, style: text.displayMedium),
          WhoToldChoices(target: target, onChosen: () {}),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.recording_description,
                  style: text.bodySmall?.copyWith(fontSize: 13),
                ),
              ),
              Text(
                l10n.saveForm_descriptionHint(minDescriptionGraphemes),
                style: text.bodySmall?.copyWith(fontSize: 13, color: secondary),
              ),
            ],
          ),
          DescriptionField(
            target: target,
            minLines: 4,
            semanticLabel: l10n.recording_description,
          ),
          const AppRule(),
          WebClassification(target: target),
          WebTitleField(target: target, datedTitle: datedTitle),
        ],
      ),
    );
    final second = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 18,
      children: [
        SectionHeader(title: l10n.saveForm_theRecording),
        _WebPlayer(target: target),
        Text(
          l10n.saveForm_recordedWhen(recordedWhen),
          style: text.bodySmall?.copyWith(color: secondary),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              AppButton(
                label: sending
                    ? l10n.recording_uploading
                    : l10n.saveForm_saveAndSend,
                sign: Sign.up,
                onPressed: canSave && !sending ? onSend : null,
              ),
              Text(
                l10n.saveForm_sendsToProject,
                textAlign: TextAlign.center,
                style: text.bodySmall?.copyWith(color: secondary),
              ),
              SizedBox(
                height: 48,
                child: AppWordButton(
                  label: l10n.common_discard,
                  onPressed: sending ? null : onDiscard,
                ),
              ),
            ],
          ),
        ),
      ],
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 0, 32, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 48,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: later,
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) =>
                constraints.maxWidth < _twoColumns
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 48,
                    children: [first, second],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 48,
                    children: [
                      Flexible(child: first),
                      SizedBox(width: 340, child: second),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _WebPlayer extends ConsumerStatefulWidget {
  const _WebPlayer({required this.target});

  final SaveRecordingTarget target;

  @override
  ConsumerState<_WebPlayer> createState() => _WebPlayerState();
}

class _WebPlayerState extends ConsumerState<_WebPlayer> {
  String get _key => widget.target.filePath;

  @override
  void initState() {
    super.initState();
    if (!ref.read(isWebPlatformProvider)) return;
    unawaited(
      ref.read(recordingPlayerProvider(_key).notifier).loadStored(_key),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(recordingPlayerProvider(_key).notifier);
    return RecordingPlayerControls(
      recordingId: _key,
      length: Duration(
        milliseconds: (widget.target.durationSeconds * 1000).round(),
      ),
    );
  }
}
