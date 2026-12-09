import 'package:flutter/material.dart';
import '../../../../core/l10n/content_l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/widgets/app_disc.dart';
import '../../../../shared/widgets/app_field.dart';
import '../../../../shared/widgets/app_labelled.dart';
import '../../../../shared/widgets/app_pick_field.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/round_button.dart';
import '../../../genre/domain/entities/genre.dart';
import '../../domain/entities/register.dart';
import '../file_import_entry.dart';
import '../file_import_validation.dart';
import 'web_import_sending.dart';

enum ImportField { genre, speech, storyteller }

class WebImportEntry extends StatelessWidget {
  const WebImportEntry({
    super.key,
    required this.entry,
    required this.genres,
    required this.flagged,
    required this.onRemove,
    required this.onPick,
    required this.state,
  });

  final FileImportEntry entry;
  final List<Genre> genres;
  final bool flagged;
  final VoidCallback onRemove;
  final ValueChanged<ImportField> onPick;
  final ImportSendState? state;

  String? _genreLabel(AppLocalizations l10n) {
    final genre = genres.where((g) => g.id == entry.genreId).firstOrNull;
    if (genre == null) return null;
    final sub = genre.subcategories
        .where((s) => s.id == entry.subcategoryId)
        .firstOrNull;
    final name = localizedGenreName(l10n, genre.name, id: genre.id);
    return sub == null
        ? name
        : '$name · ${localizedSubcategoryName(l10n, sub.name, id: sub.id)}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final name = entry.fileName.replaceAll(RegExp(r'\.[^.]+$'), '');
    final meta = [
      entry.fileName,
      formatClock(Duration(seconds: entry.durationSeconds.round())),
      formatFileSize(entry.sizeBytes, locale: locale),
    ].join(' · ');
    final missing = flagged && !isImportEntryValid(entry);
    final register = getRegisterName(entry.registerId);
    final sent = state == ImportSendState.sent;
    VoidCallback? pick(ImportField field) => sent ? null : () => onPick(field);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Row(
            spacing: 14,
            children: [
              const AppDisc(tone: DiscTone.onCard, child: BrushSign(Sign.file)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      meta,
                      style: text.bodySmall?.copyWith(
                        color: AppColors.of(context).secondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (state case final state?) ImportSendMark(state),
              if (!sent)
                RoundButton.sign(
                  sign: Sign.plus,
                  turns: 0.125,
                  size: RoundButtonSize.small,
                  tone: RoundButtonTone.resting,
                  semanticLabel: l10n.import_takeOff(name),
                  onPressed: onRemove,
                ),
            ],
          ),
          AppLabelled(
            label: l10n.recording_description,
            child: AppField(
              controller: entry.descriptionController,
              hint: l10n.import_descriptionHint,
              errorText: missing ? l10n.import_describeIt : null,
              enabled: !sent,
              errorMaxLines: 2,
              minLines: 3,
              maxLines: 6,
              lineHeight: 1.45,
              onCard: true,
            ),
          ),
          _Pick(
            l10n.import_genreField,
            _genreLabel(l10n),
            pick(ImportField.genre),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Expanded(
                child: _Pick(
                  l10n.import_speechField,
                  register == null
                      ? null
                      : localizedRegisterName(l10n, register),
                  pick(ImportField.speech),
                ),
              ),
              Expanded(
                child: _Pick(
                  l10n.import_toldByField,
                  entry.storyteller?.name,
                  pick(ImportField.storyteller),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Pick extends StatelessWidget {
  const _Pick(this.label, this.value, this.onTap);

  final String label;
  final String? value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => AppLabelled(
    label: label,
    child: AppPickField(
      placeholder: AppLocalizations.of(context).import_chooseLater,
      value: value,
      onTap: onTap,
      onCard: true,
      wraps: true,
    ),
  );
}
