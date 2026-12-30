import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/router/navigation.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/utils/error_helpers.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_field.dart';
import '../../../shared/widgets/app_labelled.dart';
import '../../../shared/widgets/app_link.dart';
import '../../../shared/widgets/app_question.dart';
import '../../../shared/widgets/app_selector.dart';
import '../../../shared/widgets/app_tick.dart';
import '../../../shared/widgets/app_window.dart';
import '../../../shared/widgets/app_word_button.dart';
import '../../../shared/widgets/brush_sign.dart';
import '../../../shared/widgets/quick_notice.dart';
import '../../../shared/widgets/screen_foot.dart';
import '../../project/presentation/widgets/sheet_parts.dart';
import '../../recording/presentation/notifiers/recording_session_notifier.dart'
    show isWebPlatformProvider;
import '../domain/entities/storyteller.dart';
import 'notifiers/project_storytellers_notifier.dart';
import 'storyteller_form_location.dart';
import 'widgets/storyteller_recordings_door.dart';

const double _partGap = 18;
const double _linkGap = 6;
const double _deleteSign = 18;
const double _windowWidth = 480;
const double _windowGap = 14;
const double _windowButtonGap = 10;
const _sexes = [StorytellerSex.female, StorytellerSex.male];

Future<Storyteller?> showStorytellerWindow(
  BuildContext context, {
  required String projectId,
  String? storytellerId,
}) => showAppDialog<Storyteller>(
  context: context,
  builder: (_) => AppWindow(
    width: _windowWidth,
    child: StorytellerForm(
      projectId: projectId,
      storytellerId: storytellerId,
      fromProjectPage: true,
    ),
  ),
);

class StorytellerForm extends ConsumerStatefulWidget {
  const StorytellerForm({
    super.key,
    required this.projectId,
    this.storytellerId,
    this.fromProjectPage = false,
  });

  final String projectId;
  final String? storytellerId;
  final bool fromProjectPage;

  bool get isEdit => storytellerId != null;

  @override
  ConsumerState<StorytellerForm> createState() => _StorytellerFormState();
}

class _StorytellerFormState extends ConsumerState<StorytellerForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _dialectCtrl = TextEditingController();
  final _clientKey = newLocalStorytellerId();

  StorytellerSex? _sex;
  bool _acceptanceChecked = false;
  bool _isBusy = false;
  Storyteller? _existing;
  bool _refused = false;

  String get _opener => storytellerFormOpener(
    widget.projectId,
    fromProjectPage: widget.fromProjectPage,
  );

  bool get _window => AppWindow.contains(context);

  void _leave([Object? result]) {
    if (_window) {
      Navigator.of(context).pop(result);
    } else {
      popOrGo(context, _opener, result);
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.isEdit) {
      Future.microtask(_loadExisting);
    }
  }

  void _loadExisting() {
    final list = ref.read(projectStorytellersNotifierProvider).storytellers;
    final found = list.where((s) => s.id == widget.storytellerId).firstOrNull;
    if (found != null) {
      _populateFrom(found);
    } else {
      ref
          .read(projectStorytellersNotifierProvider.notifier)
          .fetch(widget.projectId)
          .then((_) {
            if (!mounted) return;
            final updated = ref
                .read(projectStorytellersNotifierProvider)
                .storytellers
                .where((s) => s.id == widget.storytellerId)
                .firstOrNull;
            if (updated != null) _populateFrom(updated);
          });
    }
  }

  void _populateFrom(Storyteller s) {
    setState(() {
      _existing = s;
      _nameCtrl.text = s.name;
      _ageCtrl.text = s.age?.toString() ?? '';
      _locationCtrl.text = s.location ?? '';
      _dialectCtrl.text = s.dialect ?? '';
      _sex = s.sex;
      _acceptanceChecked = s.externalAcceptanceConfirmed;
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    _locationCtrl.dispose();
    _dialectCtrl.dispose();
    super.dispose();
  }

  bool get _canSubmit {
    if (_isBusy) return false;
    if (_sex == null) return false;
    if (_nameCtrl.text.trim().isEmpty) return false;
    if (!widget.isEdit && !_acceptanceChecked) return false;
    return true;
  }

  Future<void> _submit() async {
    if (!_canSubmit) return;
    if (!_formKey.currentState!.validate()) {
      setState(() => _refused = true);
      return;
    }

    setState(() => _isBusy = true);

    final notifier = ref.read(projectStorytellersNotifierProvider.notifier);
    final name = _nameCtrl.text.trim();
    final ageText = _ageCtrl.text.trim();
    final age = ageText.isEmpty ? null : int.tryParse(ageText);
    final loc = _locationCtrl.text.trim();
    final dia = _dialectCtrl.text.trim();
    var leaving = false;

    try {
      Storyteller? created;
      if (widget.isEdit) {
        await notifier.update(
          widget.storytellerId!,
          name: name,
          sex: _sex,
          age: age,
          clearAge: age == null && _existing?.age != null,
          location: loc.isEmpty ? '' : loc,
          dialect: dia.isEmpty ? '' : dia,
        );
      } else {
        created = await notifier.create(
          projectId: widget.projectId,
          name: name,
          sex: _sex!,
          age: age,
          location: loc.isEmpty ? null : loc,
          dialect: dia.isEmpty ? null : dia,
          externalAcceptanceConfirmed: _acceptanceChecked,
          clientKey: _clientKey,
        );
      }
      if (!mounted) return;
      final error = ref.read(projectStorytellersNotifierProvider).error;
      if (error != null) {
        showQuickNotice(
          context,
          _saveFailure(error),
          tone: QuickNoticeTone.failed,
        );
      } else {
        leaving = true;
        if (_window) {
          showQuickNotice(
            context,
            AppLocalizations.of(context).storyteller_saved,
          );
        }
        _leave(created);
      }
    } finally {
      if (mounted && !leaving) setState(() => _isBusy = false);
    }
  }

  String _saveFailure(Object error) {
    final l10n = AppLocalizations.of(context);
    if (widget.isEdit || !ref.read(isWebPlatformProvider)) {
      return l10n.projectSettings_saveFailed;
    }
    if (error is NetworkException) {
      return l10n.storyteller_createRequiresConnection;
    }
    return _window
        ? l10n.projectSettings_saveFailed
        : friendlyErrorFor(error, l10n);
  }

  Future<void> _delete(Storyteller storyteller) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAppQuestion<bool>(
      context: context,
      title: l10n.storyteller_deleteTitle,
      message: l10n.storyteller_deleteMessage(storyteller.name),
      actionsBuilder: (dialog) => [
        AppButton(
          label: l10n.common_cancel,
          tone: HandCutButtonTone.quiet,
          size: HandCutButtonSize.small,
          onPressed: () => Navigator.of(dialog).pop(false),
        ),
        AppButton(
          label: l10n.common_delete,
          tone: HandCutButtonTone.danger,
          size: HandCutButtonSize.small,
          onPressed: () => Navigator.of(dialog).pop(true),
        ),
      ],
    );
    if (confirmed != true || !mounted) return;

    setState(() => _isBusy = true);
    final notice = quickNoticeOf(context);
    final deleted = await ref
        .read(projectStorytellersNotifierProvider.notifier)
        .delete(storyteller.id);
    notice.show(
      deleted ? l10n.storyteller_deleted : l10n.storyteller_deleteFailed,
      tone: deleted ? QuickNoticeTone.calm : QuickNoticeTone.failed,
    );
    if (!mounted) return;
    if (deleted) {
      _leave();
    } else {
      setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final window = _window;
    final gap = window ? _windowGap : _partGap;
    final age = AppLabelled(
      label: l10n.storyteller_age,
      child: AppField(
        controller: _ageCtrl,
        hint: window ? l10n.storyteller_ageHint : null,
        onCard: window,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.next,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        validator: (v) {
          if (v == null || v.trim().isEmpty) return null;
          final n = int.tryParse(v.trim());
          if (n == null || n < 1 || n > 120) {
            return l10n.storyteller_ageValidator;
          }
          return null;
        },
      ),
    );
    final place = AppLabelled(
      label: l10n.storyteller_location,
      child: AppField(
        controller: _locationCtrl,
        hint: window ? l10n.storyteller_locationHint : null,
        onCard: window,
        textInputAction: TextInputAction.next,
      ),
    );
    final form = Form(
      key: _formKey,
      autovalidateMode: _refused
          ? AutovalidateMode.always
          : AutovalidateMode.disabled,
      onChanged: () => setState(() {}),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppLabelled(
            label: l10n.storyteller_speakerName,
            child: AppField(
              controller: _nameCtrl,
              hint: window ? l10n.storyteller_nameHint : null,
              autofocus: window && !widget.isEdit,
              onCard: window,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
            ),
          ),
          SizedBox(height: gap),
          AppLabelled(
            label: l10n.storyteller_sex,
            child: AppSelector(
              labels: [l10n.storyteller_sexFemale, l10n.storyteller_sexMale],
              selectedIndex: switch (_sex) {
                StorytellerSex.female => 0,
                StorytellerSex.male => 1,
                StorytellerSex.unknown || null => null,
              },
              onChanged: (i) => setState(() => _sex = _sexes[i]),
            ),
          ),
          SizedBox(height: gap),
          if (window)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: SpacingScale.s12,
              children: [
                Expanded(child: age),
                Expanded(child: place),
              ],
            )
          else ...[
            age,
            SizedBox(height: gap),
            place,
          ],
          SizedBox(height: gap),
          AppLabelled(
            label: l10n.storyteller_dialect,
            child: AppField(
              controller: _dialectCtrl,
              onCard: window,
              hint: l10n.storyteller_dialectHint,
            ),
          ),
          if (!widget.isEdit) ...[
            SizedBox(height: gap),
            _Consent(
              inWindow: window,
              confirmed: _acceptanceChecked,
              onChanged: (v) => setState(() => _acceptanceChecked = v),
            ),
          ],
          if (widget.storytellerId case final id?)
            StorytellerRecordingsDoor(
              projectId: widget.projectId,
              fromProjectPage: widget.fromProjectPage,
              storytellerId: id,
            ),
          if (_existing case final existing? when !window) ...[
            SizedBox(height: gap),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppWordButton(
                label: l10n.storyteller_delete,
                sign: Sign.trash,
                signSize: _deleteSign,
                padding: const EdgeInsets.symmetric(
                  horizontal: SpacingScale.s4,
                ),
                onPressed: _isBusy ? null : () => _delete(existing),
              ),
            ),
          ],
        ],
      ),
    );
    if (window) return _windowFrame(l10n, form);
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              SpacingScale.s16,
              _partGap,
              SpacingScale.s16,
              SpacingScale.s16,
            ),
            child: form,
          ),
        ),
        ScreenFoot(
          children: [
            AppButton(
              label: l10n.common_save,
              onPressed: _canSubmit ? _submit : null,
            ),
          ],
        ),
      ],
    );
  }

  Widget _windowFrame(AppLocalizations l10n, Widget form) => PopScope(
    canPop: !_isBusy,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _windowButtonGap,
      children: [
        SheetTitle(
          widget.isEdit
              ? l10n.storyteller_editTitle
              : l10n.storyteller_createTitle,
          closing: _isBusy,
          fontSize: 30,
        ),
        Padding(
          padding: const EdgeInsets.only(top: SpacingScale.s4),
          child: form,
        ),
        Padding(
          padding: const EdgeInsets.only(top: _windowButtonGap),
          child: Row(
            spacing: _windowButtonGap,
            children: [
              if (_existing case final existing?)
                AppWordButton(
                  label: l10n.common_delete,
                  sign: Sign.trash,
                  signSize: _deleteSign,
                  padding: const EdgeInsets.symmetric(
                    horizontal: SpacingScale.s4,
                  ),
                  onPressed: _isBusy ? null : () => _delete(existing),
                ),
              const Spacer(),
              AppButton(
                label: l10n.common_cancel,
                tone: HandCutButtonTone.quietOnCard,
                size: HandCutButtonSize.small,
                onPressed: _isBusy ? null : () => Navigator.of(context).pop(),
              ),
              AppButton(
                label: l10n.common_save,
                size: HandCutButtonSize.small,
                onPressed: _canSubmit ? _submit : null,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _Consent extends StatelessWidget {
  const _Consent({
    required this.inWindow,
    required this.confirmed,
    required this.onChanged,
  });

  final bool inWindow;
  final bool confirmed;
  final ValueChanged<bool> onChanged;

  void _explain(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    showAppQuestion<void>(
      context: context,
      title: l10n.storyteller_howToRecordConsent,
      message: l10n.storyteller_externalAcceptanceInfo,
      actionsBuilder: (dialog) => [
        AppButton(
          label: l10n.storyteller_gotIt,
          tone: HandCutButtonTone.quiet,
          size: HandCutButtonSize.small,
          onPressed: () => Navigator.of(dialog).pop(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: _linkGap,
      children: [
        AppTick(
          marked: confirmed,
          onChanged: onChanged,
          label: l10n.storyteller_externalAcceptanceDescription,
          sentence: true,
          onCard: inWindow,
        ),
        if (!inWindow)
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: AppTick.textInset - AppLink.flushInset,
            ),
            child: AppLink(
              label: l10n.storyteller_howToRecordConsent,
              flush: true,
              onPressed: () => _explain(context),
            ),
          ),
      ],
    );
  }
}
