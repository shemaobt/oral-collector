import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/l10n/content_l10n.dart';
import 'package:oral_collector/l10n/app_localizations_en.dart';
import 'package:oral_collector/l10n/app_localizations_pt.dart';

void main() {
  test('the four genres answer «Que tipo de … é?» with one short word', () {
    final pt = AppLocalizationsPt();

    expect(
      [
        localizedGenreShortName(pt, 'Narrative', id: 'g1'),
        localizedGenreShortName(pt, 'Poetic / Song', id: 'g2'),
        localizedGenreShortName(pt, 'Instructional / Regulatory', id: 'g3'),
        localizedGenreShortName(pt, 'Oral Discourse', id: 'g4'),
      ],
      ['narrativa', 'poético', 'instrucional', 'discurso'],
    );
  });

  test('English asks with nouns', () {
    final en = AppLocalizationsEn();

    expect(
      [
        localizedGenreShortName(en, 'Narrative', id: 'g1'),
        localizedGenreShortName(en, 'Poetic / Song', id: 'g2'),
        localizedGenreShortName(en, 'Instructional / Regulatory', id: 'g3'),
        localizedGenreShortName(en, 'Oral Discourse', id: 'g4'),
      ],
      ['narrative', 'poetry', 'instruction', 'discourse'],
    );
  });

  test('a genre with no short name falls back to its name in lower case', () {
    expect(
      localizedGenreShortName(AppLocalizationsPt(), 'Myth Cycle', id: 'g9'),
      'myth cycle',
    );
  });
}
