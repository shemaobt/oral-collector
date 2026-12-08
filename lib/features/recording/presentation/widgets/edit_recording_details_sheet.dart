import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/utils/recording_description.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_field.dart';
import '../../../../shared/widgets/app_labelled.dart';
import '../../../../shared/widgets/app_pick_field.dart';
import '../../../../shared/widgets/app_sheet.dart';
import '../../../../shared/widgets/app_window.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/quick_notice.dart';
import '../../../../shared/widgets/round_button.dart';
import '../../../storyteller/domain/entities/storyteller.dart';
import '../../../storyteller/presentation/widgets/storyteller_picker.dart';
import '../notifiers/recording_detail_notifier.dart';

const double _partGap = 18;
const double _fieldGap = 10;
const double _errorGap = 6;
const double _aboutLine = 22 / 17;
const double _windowPartGap = 14;
const double _windowFootTop = 6;
const double _windowAboutLine = 24 / 17;

class EditRecordingDetailsResult {
  const EditRecordingDetailsResult({
    required this.title,
    required this.description,
    this.storyteller,
  });

  final String title;
  final String description;
  final Storyteller? storyteller;
}

typedef SaveDetails =
    Future<RecordingMutationResult> Function(
      EditRecordingDetailsResult details,
    );

Future<void> showEditRecordingDetailsSheet(
  BuildContext context, {
  required String initialTitle,
  required String initialDescription,
  required String projectId,
  required SaveDetails onSave,
  Storyteller? initialStoryteller,
  String? initialStorytellerId,
  bool forDescription = false,
}) {
  return showAppSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => _EditRecordingDetailsSheet(
      initialTitle: initialTitle,
      initialDescription: initialDescription,
      projectId: projectId,
      initialStoryteller: initialStoryteller,
      initialStorytellerId: initialStorytellerId,
      onSave: onSave,
      forDescription: forDescription,
    ),
  );
}

class _EditRecordingDetailsSheet extends StatefulWidget {
  const _EditRecordingDetailsSheet({
    required this.initialTitle,
    required this.initialDescription,
    required this.projectId,
    required this.initialStoryteller,
    required this.initialStorytellerId,
    required this.onSave,
    required this.forDescription,
  });

  final String initialTitle;
  final String initialDescription;
  final String projectId;
  final Storyteller? initialStoryteller;
  final String? initialStorytellerId;
  final SaveDetails onSave;
  final bool forDescription;

  @override
  State<_EditRecordingDetailsSheet> createState() =>
      _EditRecordingDetailsSheetState();
}

class _EditRecordingDetailsSheetState
    extends State<_EditRecordingDetailsSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  String? _titleError;
  late bool _tooShort =
      widget.forDescription &&
      !isDescriptionSufficient(widget.initialDescription.trim());
  bool _saving = false;
  Storyteller? _chosen;

  Future<void> _pickStoryteller() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final picked = await showStorytellerPickerSheet(
      context,
      projectId: widget.projectId,
      showAddNew: true,
      chosenId: _chosen?.id ?? widget.initialStorytellerId,
    );
    if (picked != null && mounted) setState(() => _chosen = picked);
  }

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle);
    _descriptionController = TextEditingController(
      text: widget.initialDescription,
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _onSave() async {
    final l10n = AppLocalizations.of(context);
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _titleError = l10n.recording_titleRequired);
      return;
    }
    final description = _descriptionController.text.trim();
    if (!isDescriptionSufficient(description)) {
      setState(() => _tooShort = true);
      return;
    }
    final notice = quickNoticeOf(context);
    final route = ModalRoute.of(context)!;
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    final RecordingMutationResult outcome;
    try {
      outcome = await widget.onSave(
        EditRecordingDetailsResult(
          title: title,
          description: description,
          storyteller: _chosen,
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
    void close() {
      if (route.isCurrent) navigator.pop();
    }

    switch (outcome) {
      case RecordingMutationResult.success:
        close();
        notice.show(l10n.recording_detailsSaved);
      case RecordingMutationResult.savedLocallyOnly:
        close();
        notice.show(l10n.recording_savedOnDeviceOnly, sign: Sign.device);
      case RecordingMutationResult.titleConflict:
        if (mounted) setState(() => _titleError = l10n.recording_nameTaken);
      case RecordingMutationResult.forbidden:
        notice.show(
          l10n.recording_updateNoPermission,
          tone: QuickNoticeTone.failed,
        );
      case RecordingMutationResult.failed:
        notice.show(l10n.recording_updateFailed, tone: QuickNoticeTone.failed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final titleStyle = Theme.of(context).textTheme.displayMedium;

    final narrator = (_chosen ?? widget.initialStoryteller)?.name;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final inWindow = AppWindow.contains(context);
    final save = AppButton(
      label: l10n.common_save,
      size: inWindow ? HandCutButtonSize.small : HandCutButtonSize.regular,
      onPressed: _saving ? null : _onSave,
    );

    return PopScope(
      canPop: !_saving,
      child: SingleChildScrollView(
        padding: inWindow
            ? EdgeInsets.zero
            : EdgeInsets.fromLTRB(
                SpacingScale.s20,
                SpacingScale.s24,
                SpacingScale.s20,
                SpacingScale.s16 +
                    (keyboard > 0
                        ? keyboard
                        : MediaQuery.paddingOf(context).bottom),
              ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: inWindow ? _windowPartGap : _partGap,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 52),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.recording_editDetails,
                      style: titleStyle?.copyWith(
                        fontSize: inWindow ? 30 : 32,
                        height: 1.1,
                      ),
                    ),
                  ),
                  RoundButton.sign(
                    sign: Sign.plus,
                    size: RoundButtonSize.small,
                    turns: 0.125,
                    tone: RoundButtonTone.onCard,
                    semanticLabel: l10n.common_close,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ],
              ),
            ),
            AppLabelled(
              label: l10n.recording_name,
              gap: _fieldGap,
              child: AppField(
                controller: _titleController,
                onCard: true,
                hint: l10n.recording_titleHint,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.sentences,
                errorText: _titleError,
                errorGap: _errorGap,
                errorMaxLines: 3,
                onChanged: (_) {
                  if (_titleError != null) {
                    setState(() => _titleError = null);
                  }
                },
              ),
            ),
            AppLabelled(
              label: l10n.detail_storyteller,
              gap: _fieldGap,
              spoken: false,
              child: AppPickField(
                placeholder: l10n.recordings_noStoryteller,
                value: narrator,
                sign: Sign.person,
                semanticLabel: l10n.recording_narratorChange(
                  narrator ?? l10n.recordings_noStoryteller,
                ),
                onCard: true,
                onTap: _saving ? null : _pickStoryteller,
              ),
            ),
            AppLabelled(
              label: l10n.recording_description,
              gap: _fieldGap,
              child: AppField(
                controller: _descriptionController,
                onCard: true,
                hint: l10n.recording_descriptionPlaceholder,
                minLines: inWindow ? 3 : 4,
                maxLines: 6,
                lineHeight: inWindow ? _windowAboutLine : _aboutLine,
                visualDensity: inWindow ? VisualDensity.standard : null,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                errorText: !_tooShort
                    ? null
                    : widget.forDescription
                    ? l10n.recording_descriptionTooShortToSend
                    : l10n.recording_descriptionTooShort(
                        minDescriptionGraphemes,
                      ),
                errorGap: _errorGap,
                errorMaxLines: 3,
                onChanged: (_) {
                  if (_tooShort) setState(() => _tooShort = false);
                },
              ),
            ),
            Padding(
              padding: EdgeInsets.only(
                top: inWindow ? _windowFootTop : _fieldGap,
              ),
              child: inWindow
                  ? Wrap(
                      alignment: WrapAlignment.end,
                      spacing: _fieldGap,
                      runSpacing: _fieldGap,
                      children: [
                        AppButton(
                          label: l10n.common_cancel,
                          tone: HandCutButtonTone.quietOnCard,
                          size: HandCutButtonSize.small,
                          onPressed: _saving
                              ? null
                              : () => Navigator.of(context).pop(),
                        ),
                        save,
                      ],
                    )
                  : save,
            ),
          ],
        ),
      ),
    );
  }
}
