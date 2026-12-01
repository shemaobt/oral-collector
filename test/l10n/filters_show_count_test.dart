import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/l10n/app_localizations.dart';

void main() {
  test('«Ver N gravações» says 0 when nothing matches, in every language', () {
    expect(
      lookupAppLocalizations(const Locale('pt')).filters_show(0),
      'Ver 0 gravações',
    );
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);
      expect(l10n.filters_show(0), contains('0'), reason: '$locale');
      expect(
        l10n.filters_show(0),
        isNot(l10n.filters_show(1)),
        reason: '$locale',
      );
    }
  });
}
