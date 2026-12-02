import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/storyteller/domain/entities/storyteller.dart';
import 'package:oral_collector/features/storyteller/presentation/widgets/storyteller_row.dart';
import 'package:oral_collector/l10n/app_localizations.dart';

Storyteller _storyteller(String name, {int? age, String? location}) =>
    Storyteller(
      id: 's1',
      projectId: 'p1',
      name: name,
      sex: StorytellerSex.female,
      age: age,
      location: location,
      externalAcceptanceConfirmed: true,
      createdAt: DateTime(2026, 1, 1),
    );

Future<void> _pump(WidgetTester tester, Storyteller storyteller) =>
    tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        locale: const Locale('pt'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        home: Scaffold(body: StorytellerRow(storyteller: storyteller)),
      ),
    );

void main() {
  testWidgets('a row says the initials, the place and the age', (tester) async {
    await _pump(
      tester,
      _storyteller('Dona Iraci Souza', age: 72, location: 'Rio das Cobras'),
    );

    expect(find.text('DI'), findsOneWidget);
    expect(find.text('Dona Iraci Souza'), findsOneWidget);
    expect(find.text('Rio das Cobras · 72 anos'), findsOneWidget);
  });

  testWidgets('a row with one of place and age says only that one', (
    tester,
  ) async {
    await _pump(tester, _storyteller('Ana Mbala', age: 72));
    expect(find.text('72 anos'), findsOneWidget);

    await _pump(tester, _storyteller('Ana Mbala', location: 'Rio das Cobras'));
    expect(find.text('Rio das Cobras'), findsOneWidget);
  });

  testWidgets('a row with neither place nor age has no second line', (
    tester,
  ) async {
    await _pump(tester, _storyteller('Ana Mbala'));

    expect(find.text('AM'), findsOneWidget);
    expect(find.textContaining('anos'), findsNothing);
    expect(find.textContaining('·'), findsNothing);
  });

  testWidgets('a storyteller aged one says «1 ano»', (tester) async {
    await _pump(tester, _storyteller('Ana Mbala', age: 1));

    expect(find.text('1 ano'), findsOneWidget);
  });

  testWidgets('a one-word name has one initial', (tester) async {
    await _pump(tester, _storyteller('ana'));

    expect(find.text('A'), findsOneWidget);
  });
}
