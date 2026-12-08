import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/content_l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/format.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_question.dart';
import '../../../../shared/widgets/app_window.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/round_button.dart';
import '../../../genre/presentation/notifiers/genre_notifier.dart';
import '../../domain/entities/classification.dart';
import '../../domain/entities/local_recording_entity.dart';
import '../../domain/entities/local_recording_entity_classification.dart';
import 'second_classification_fields.dart';
import 'secondary_classification_fields.dart' show SecondaryValues;

const double _gap = 10;

typedef SecondClassificationChoice = ({SecondaryValues? values});

Future<SecondClassificationChoice?> showSecondClassificationWindow(
  BuildContext context,
  LocalRecordingEntity recording,
) => showAppDialog(
  context: context,
  builder: (_) => AppWindow(child: _SecondClassification(recording)),
);

class _SecondClassification extends ConsumerStatefulWidget {
  const _SecondClassification(this.recording);

  final LocalRecordingEntity recording;

  @override
  ConsumerState<_SecondClassification> createState() =>
      _SecondClassificationState();
}

class _SecondClassificationState extends ConsumerState<_SecondClassification> {
  late SecondaryValues _value = SecondaryValues(
    genreId: blankToNull(widget.recording.secondaryGenreId),
    subcategoryId: blankToNull(widget.recording.secondarySubcategoryId),
    registerId: blankToNull(widget.recording.secondaryRegisterId),
  );

  bool get _canSave {
    final r = widget.recording;
    final listed = ref
        .watch(genreNotifierProvider)
        .genres
        .where((g) => g.id == _value.genreId)
        .any(
          (g) =>
              _value.subcategoryId == null ||
              g.subcategories.any((s) => s.id == _value.subcategoryId),
        );
    return _value.isValid &&
        listed &&
        !secondaryEqualsPrimary(
          primaryRegisterId: r.registerId,
          primaryGenreId: r.genreId,
          primarySubcategoryId: r.subcategoryId,
          secondaryRegisterId: _value.registerId,
          secondaryGenreId: _value.genreId,
          secondarySubcategoryId: _value.subcategoryId,
        );
  }

  String _besides(AppLocalizations l10n) {
    final r = widget.recording;
    final genre = ref
        .watch(genreNotifierProvider)
        .genres
        .where((g) => g.id == r.genreId)
        .firstOrNull;
    final kind = genre?.subcategories
        .where((s) => s.id == r.subcategoryId)
        .firstOrNull;
    final title = (r.title?.trim() ?? '').replaceFirst(RegExp(r'\.+$'), '');
    final locale = Localizations.localeOf(context).languageCode;
    return l10n.recording_secondBesides(
      title.isEmpty ? formatDayAndTime(r.recordedAt, locale) : title,
      [
        if (genre != null) localizedGenreName(l10n, genre.name, id: genre.id),
        if (kind != null)
          localizedSubcategoryName(l10n, kind.name, id: kind.id),
      ].join(' · '),
    );
  }

  void _close([SecondClassificationChoice? choice]) =>
      Navigator.of(context).pop(choice);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final removable = widget.recording.hasSecondary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: Text(
                l10n.recording_secondClassification,
                style: text.headlineLarge?.copyWith(fontSize: 30),
              ),
            ),
            RoundButton.sign(
              sign: Sign.plus,
              turns: 0.125,
              size: RoundButtonSize.small,
              tone: RoundButtonTone.onCard,
              semanticLabel: l10n.common_close,
              onPressed: _close,
            ),
          ],
        ),
        Text(
          _besides(l10n),
          style: text.bodyMedium?.copyWith(
            fontSize: 15,
            color: AppColors.of(context).secondary,
          ),
        ),
        SecondClassificationFields(
          recording: widget.recording,
          value: _value,
          onChanged: (value) => setState(() => _value = value),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Wrap(
            alignment: removable
                ? WrapAlignment.spaceBetween
                : WrapAlignment.end,
            spacing: _gap,
            runSpacing: _gap,
            children: [
              if (removable)
                AppButton(
                  label: l10n.recording_needRemoveSecondary,
                  tone: HandCutButtonTone.danger,
                  size: HandCutButtonSize.small,
                  onPressed: () => _close((values: null)),
                ),
              Wrap(
                spacing: _gap,
                runSpacing: _gap,
                children: [
                  AppButton(
                    label: l10n.common_cancel,
                    tone: HandCutButtonTone.quiet,
                    size: HandCutButtonSize.small,
                    onPressed: _close,
                  ),
                  AppButton(
                    label: l10n.common_save,
                    size: HandCutButtonSize.small,
                    onPressed: _canSave ? () => _close((values: _value)) : null,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
