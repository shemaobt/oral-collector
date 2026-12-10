import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_notifier.dart';
import 'package:oral_collector/features/recording/presentation/widgets/second_classification_window.dart';
import 'package:oral_collector/l10n/app_localizations.dart';

import '../../../../support/second_classification.dart';
import '../../../../support/text_scale.dart';

void main() {
  late AppLocalizations l10n;
  SecondClassificationChoice? choice;
  var closed = false;

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('en'));
  });

  Future<void> tap(WidgetTester tester, String word) async {
    await tester.tap(find.text(word));
    await tester.pumpAndSettle();
  }

  Future<void> open(
    WidgetTester tester, [
    (String, String, String)? second,
    String title = 'The river',
    String genreId = 'narrative',
  ]) async {
    closed = false;
    await pumpAtTextScale(
      tester,
      size: const Size(1280, 800),
      overrides: [genreNotifierProvider.overrideWith(TwoGenres.new)],
      child: Builder(
        builder: (context) => GestureDetector(
          onTap: () async {
            choice = await showSecondClassificationWindow(
              context,
              narrativeRecording(
                second: second,
                title: title,
                genreId: genreId,
              ),
            );
            closed = true;
          },
          child: const Text('open'),
        ),
      ),
    );
    await tap(tester, 'open');
  }

  testWidgets('with no second classification there is nothing to take away, '
      'and the first is named', (tester) async {
    await open(tester);

    expect(find.text('The river. Besides Narrative · Origin.'), findsOneWidget);
    expect(find.text(l10n.recording_needRemoveSecondary), findsNothing);
  });

  for (final (word, answer) in [
    ('Save', 'discourse speech formal'),
    ('Remove the other', 'removed'),
    ('Cancel', null),
  ]) {
    testWidgets('«$word» closes with its answer', (tester) async {
      await open(tester, ('discourse', 'speech', 'formal'));

      await tap(tester, word);

      final v = choice?.values;
      final values = '${v?.genreId} ${v?.subcategoryId} ${v?.registerId}';
      expect(closed, isTrue);
      expect(choice == null ? null : (v == null ? 'removed' : values), answer);
    });
  }

  for (final (why, second) in [
    ('equal to the first', ('narrative', 'origin', 'casual')),
    ('of a genre no longer listed', ('gone', 'speech', 'formal')),
    ('of a kind no longer listed', ('discourse', 'gone', 'formal')),
  ]) {
    testWidgets('a stored second classification $why cannot be saved again', (
      tester,
    ) async {
      await open(tester, second);

      await tap(tester, l10n.common_save);

      expect(closed, isFalse);
    });
  }

  testWidgets('the first classification is named by the genre\'s short name', (
    tester,
  ) async {
    await open(tester, null, 'The river', 'poetic');

    expect(find.text('The river. Besides Poetry.'), findsOneWidget);
  });

  testWidgets('a title ending in a full stop is not given another', (
    tester,
  ) async {
    await open(tester, null, 'The river.');

    expect(find.text('The river. Besides Narrative · Origin.'), findsOneWidget);
  });
}
