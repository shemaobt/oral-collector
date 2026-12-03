// ignore_for_file: only_kit_pieces
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/router/navigation.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_field.dart';
import '../../../shared/widgets/app_labelled.dart';
import '../../../shared/widgets/app_question.dart';
import '../../../shared/widgets/app_selector.dart';
import '../../../shared/widgets/error_notice.dart';
import '../domain/entities/storyteller.dart';
import 'notifiers/project_storytellers_notifier.dart';

const double _partGap = 18;
const _sexes = [StorytellerSex.female, StorytellerSex.male];

class StorytellerFormScreen extends ConsumerStatefulWidget {
  const StorytellerFormScreen({
    super.key,
    required this.projectId,
    this.storytellerId,
  });

  final String projectId;
  final String? storytellerId;

  bool get isEdit => storytellerId != null;

  @override
  ConsumerState<StorytellerFormScreen> createState() =>
      _StorytellerFormScreenState();
}

class _StorytellerFormScreenState extends ConsumerState<StorytellerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _dialectCtrl = TextEditingController();

  StorytellerSex? _sex;
  bool _acceptanceChecked = false;
  bool _isSaving = false;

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
    if (_isSaving) return false;
    if (_sex == null) return false;
    if (_nameCtrl.text.trim().isEmpty) return false;
    if (!widget.isEdit && !_acceptanceChecked) return false;
    return true;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final notifier = ref.read(projectStorytellersNotifierProvider.notifier);
    final name = _nameCtrl.text.trim();
    final ageText = _ageCtrl.text.trim();
    final age = ageText.isEmpty ? null : int.tryParse(ageText);
    final loc = _locationCtrl.text.trim();
    final dia = _dialectCtrl.text.trim();

    try {
      Storyteller? created;
      if (widget.isEdit) {
        await notifier.update(
          widget.storytellerId!,
          name: name,
          sex: _sex,
          age: age,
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
        );
      }
      if (!mounted) return;
      final error = ref.read(projectStorytellersNotifierProvider).error;
      if (error != null) {
        showErrorNotice(context, error);
      } else {
        popOrGo(context, '/project/${widget.projectId}/storytellers', created);
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () =>
              popOrGo(context, '/project/${widget.projectId}/storytellers'),
        ),
        title: Text(
          widget.isEdit
              ? l10n.storyteller_editTitle
              : l10n.storyteller_createTitle,
        ),
      ),
      body: Form(
        key: _formKey,
        onChanged: () => setState(() {}),
        child: ListView(
          padding: const EdgeInsets.all(SpacingScale.s20),
          children: [
            AppLabelled(
              label: l10n.storyteller_speakerName,
              child: AppField(
                controller: _nameCtrl,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
              ),
            ),
            const SizedBox(height: _partGap),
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
            const SizedBox(height: _partGap),
            AppLabelled(
              label: l10n.storyteller_age,
              child: AppField(
                controller: _ageCtrl,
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
            ),
            const SizedBox(height: _partGap),
            AppLabelled(
              label: l10n.storyteller_location,
              child: AppField(
                controller: _locationCtrl,
                textInputAction: TextInputAction.next,
              ),
            ),
            const SizedBox(height: _partGap),
            AppLabelled(
              label: l10n.storyteller_dialect,
              child: AppField(
                controller: _dialectCtrl,
                hint: l10n.storyteller_dialectHint,
              ),
            ),
            const SizedBox(height: SpacingScale.s24),
            if (!widget.isEdit) _buildAcceptanceBlock(context, l10n),
            const SizedBox(height: SpacingScale.s32),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _canSubmit ? _submit : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.accent,
                  foregroundColor: AppColors.white,
                  disabledBackgroundColor: colors.accent.withValues(alpha: 0.3),
                  disabledForegroundColor: AppColors.white.withValues(
                    alpha: 0.8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(RadiusScale.r16),
                  ),
                  elevation: 0,
                  textStyle: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
                child: _isSaving
                    ? const SizedBox(
                        height: SpacingScale.s20,
                        width: SpacingScale.s20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.white,
                        ),
                      )
                    : Text(
                        widget.isEdit ? l10n.common_save : l10n.common_create,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAcceptanceBlock(BuildContext context, AppLocalizations l10n) {
    final colors = AppColors.of(context);
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(SpacingScale.s16),
      decoration: BoxDecoration(
        color: colors.info.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(RadiusScale.r12),
        border: Border.all(color: colors.info.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(LucideIcons.shieldCheck, size: 18, color: colors.info),
              const SizedBox(width: SpacingScale.s8),
              Expanded(
                child: Text(
                  l10n.storyteller_externalAcceptanceTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.storyteller_externalAcceptanceInfo,
                iconSize: 18,
                onPressed: () {
                  showAppDialog<void>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text(l10n.storyteller_externalAcceptanceTitle),
                      content: Text(l10n.storyteller_externalAcceptanceInfo),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          child: Text(l10n.common_close),
                        ),
                      ],
                    ),
                  );
                },
                icon: const Icon(LucideIcons.info),
              ),
            ],
          ),
          const SizedBox(height: SpacingScale.s4),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _acceptanceChecked,
            onChanged: (v) => setState(() => _acceptanceChecked = v ?? false),
            title: Text(l10n.storyteller_externalAcceptanceDescription),
          ),
        ],
      ),
    );
  }
}
