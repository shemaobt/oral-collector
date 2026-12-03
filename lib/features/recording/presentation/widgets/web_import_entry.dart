import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/utils/recording_description.dart';
import '../../../../shared/widgets/app_disc.dart';
import '../../../../shared/widgets/app_field.dart';
import '../../../../shared/widgets/app_labelled.dart';
import '../../../../shared/widgets/app_pick_field.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/round_button.dart';
import '../../../genre/domain/entities/genre.dart';
import '../file_import_entry.dart';

class WebImportEntry extends StatelessWidget {
  const WebImportEntry({
    super.key,
    required this.entry,
    required this.genres,
    required this.flagged,
    required this.onRemove,
  });

  final FileImportEntry entry;
  final List<Genre> genres;
  final bool flagged;
  final VoidCallback onRemove;

  String? _genreLabel() {
    final genre = genres.where((g) => g.id == entry.genreId).firstOrNull;
    if (genre == null) return null;
    final sub = genre.subcategories
        .where((s) => s.id == entry.subcategoryId)
        .firstOrNull;
    return sub == null ? genre.name : '${genre.name} · ${sub.name}';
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
    final missing =
        flagged && !isDescriptionSufficient(entry.descriptionController.text);
    final later = l10n.import_chooseLater;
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
              RoundButton.sign(
                sign: Sign.plus,
                turns: 0.125,
                size: RoundButtonSize.small,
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
              errorMaxLines: 2,
              minLines: 3,
              maxLines: 6,
              lineHeight: 1.45,
              onCard: true,
            ),
          ),
          Row(
            spacing: 12,
            children: [
              _Pick(l10n.import_genreField, _genreLabel() ?? later),
              _Pick(l10n.import_speechField, later),
              _Pick(l10n.import_toldByField, entry.storyteller?.name ?? later),
            ],
          ),
        ],
      ),
    );
  }
}

class _Pick extends StatelessWidget {
  const _Pick(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Expanded(
    child: AppLabelled(
      label: label,
      child: AppPickField(placeholder: value, onTap: null, onCard: true),
    ),
  );
}
