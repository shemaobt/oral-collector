import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/l10n/content_l10n.dart';
import 'package:oral_collector/l10n/app_localizations_en.dart';
import 'package:oral_collector/l10n/app_localizations_pt.dart';

void main() {
  test('the four genres have one short name each', () {
    final pt = AppLocalizationsPt();

    expect(
      [
        localizedGenreName(pt, 'Narrative', id: 'g1'),
        localizedGenreName(pt, 'Poetic / Song', id: 'g2'),
        localizedGenreName(pt, 'Instructional / Regulatory', id: 'g3'),
        localizedGenreName(pt, 'oral-discourse', id: 'g4'),
      ],
      ['Narrativa', 'Poético', 'Instrucional', 'Discurso'],
    );
  });

  test('English names with nouns', () {
    final en = AppLocalizationsEn();

    expect(
      [
        localizedGenreName(en, 'Narrative', id: 'g1'),
        localizedGenreName(en, 'Poetic / Song', id: 'g2'),
        localizedGenreName(en, 'Instructional / Regulatory', id: 'g3'),
        localizedGenreName(en, 'Oral Discourse', id: 'g4'),
      ],
      ['Narrative', 'Poetry', 'Instruction', 'Discourse'],
    );
  });

  test('a genre with no short name reads as the server wrote it', () {
    expect(
      localizedGenreName(AppLocalizationsPt(), 'Myth Cycle', id: 'g9'),
      'Myth Cycle',
    );
  });
}
