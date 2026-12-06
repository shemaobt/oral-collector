import '../../../../l10n/app_localizations.dart';
import '../../../core/l10n/content_l10n.dart';
import '../../genre/domain/entities/genre.dart';
import '../domain/entities/register.dart';
import 'notifiers/trim_editor_state.dart';

typedef PartClassification = ({
  String? genreId,
  String? subcategoryId,
  String? registerId,
});

extension PartClassificationOf on TrimEditorState {
  PartClassification part(int i) => (
    genreId: effectiveGenre(i),
    subcategoryId: effectiveSubcategory(i),
    registerId: effectiveRegister(i),
  );
}

String describePart(
  AppLocalizations l10n,
  List<Genre> genres,
  PartClassification part,
) {
  final genre = genres.where((g) => g.id == part.genreId).firstOrNull;
  final sub = genre?.subcategories
      .where((s) => s.id == part.subcategoryId)
      .firstOrNull;
  final register = kRegisters.where((r) => r.id == part.registerId).firstOrNull;
  return [
    if (genre != null) localizedGenreName(l10n, genre.name, id: genre.id),
    if (sub != null) localizedSubcategoryName(l10n, sub.name, id: sub.id),
    if (register != null) localizedRegisterName(l10n, register.name),
  ].join(' · ');
}
