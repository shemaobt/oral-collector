import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_notifier.dart';
import 'package:oral_collector/features/recording/domain/entities/classification.dart';
import 'package:oral_collector/features/recording/presentation/widgets/second_classification_fields.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/app_option.dart';
import 'package:oral_collector/shared/widgets/app_pick_field.dart';

import '../../../../support/second_classification.dart';
import '../../../../support/text_scale.dart';

void main() {
  late AppLocalizations l10n;
  var value = const SecondaryValues();

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('en'));
  });

  Future<void> pump(WidgetTester tester) async {
    value = const SecondaryValues();
    await pumpAtTextScale(
      tester,
      size: const Size(1280, 800),
      overrides: [genreNotifierProvider.overrideWith(TwoGenres.new)],
      child: StatefulBuilder(
        builder: (_, setState) => SecondClassificationFields(
          recording: narrativeRecording(),
          value: value,
          onChanged: (next) => setState(() => value = next),
        ),
      ),
    );
  }

  Future<void> tapOn(WidgetTester tester, Finder target) async {
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester, String field) =>
      tapOn(tester, find.widgetWithText(AppPickField, field));

  Future<void> pick(WidgetTester tester, String field, String option) async {
    await open(tester, field);
    await tapOn(tester, find.widgetWithText(AppOption, option));
  }

  (String?, String?, String?) chosen() =>
      (value.genreId, value.subcategoryId, value.registerId);

  testWidgets('the genre, kind and way picked are what the fields hold', (
    tester,
  ) async {
    await pump(tester);

    await pick(tester, l10n.recording_selectGenre, 'Discourse');
    await pick(tester, l10n.import_selectSubcategory, 'Speech');
    await pick(tester, l10n.classify_selectRegister, 'Informal / Casual');

    expect(chosen(), ('discourse', 'speech', 'casual'));
  });

  testWidgets('a genre is offered by its short name', (tester) async {
    await pump(tester);

    await open(tester, l10n.recording_selectGenre);

    expect(find.widgetWithText(AppOption, 'Poetry'), findsOneWidget);
  });

  testWidgets('another genre drops the kind of the one before', (tester) async {
    await pump(tester);
    await pick(tester, l10n.recording_selectGenre, 'Discourse');
    await pick(tester, l10n.import_selectSubcategory, 'Speech');

    await pick(tester, 'Discourse', 'Narrative');

    expect(chosen(), ('narrative', null, null));
  });

  testWidgets('the way of the first classification is not offered once genre '
      'and kind match it', (tester) async {
    await pump(tester);
    await pick(tester, l10n.recording_selectGenre, 'Narrative');
    await pick(tester, l10n.import_selectSubcategory, 'Origin');

    await open(tester, l10n.classify_selectRegister);

    expect(find.text('Formal / Official'), findsOneWidget);
    expect(find.text('Informal / Casual'), findsNothing);
  });
}
