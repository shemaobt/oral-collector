import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:oral_collector/features/recording/presentation/notifiers/recording_detail_notifier.dart';
import 'package:oral_collector/features/recording/presentation/widgets/edit_recording_details_sheet.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/l10n/app_localizations_en.dart';
import 'package:oral_collector/shared/utils/recording_description.dart';
import 'package:oral_collector/shared/widgets/brush_sign.dart';

/// Comfortably past [minDescriptionGraphemes]; ENG-354 made the field required.
const _validDescription = 'A folk tale about the river spirits.';

Widget _hostApp({
  required String initialTitle,
  required String initialDescription,
  required void Function(EditRecordingDetailsResult?) onResult,
  required VoidCallback onDone,
  RecordingMutationResult outcome = RecordingMutationResult.success,
}) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('en'),
    home: Scaffold(
      body: Builder(
        builder: (context) => Center(
          child: ElevatedButton(
            onPressed: () async {
              await showEditRecordingDetailsSheet(
                context,
                initialTitle: initialTitle,
                initialDescription: initialDescription,
                onSave: (details) async {
                  onResult(details);
                  return outcome;
                },
              );
              onDone();
            },
            child: const Text('Go'),
          ),
        ),
      ),
    ),
  );
}

void main() {
  final l10nEn = AppLocalizationsEn();

  testWidgets('prefills inputs with initial values', (tester) async {
    EditRecordingDetailsResult? captured;
    var done = false;

    await tester.pumpWidget(
      _hostApp(
        initialTitle: 'Hello',
        initialDescription: 'World',
        onResult: (r) => captured = r,
        onDone: () => done = true,
      ),
    );

    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();

    expect(find.text('Hello'), findsOneWidget);
    expect(find.text('World'), findsOneWidget);

    expect(done, isFalse);
    expect(captured, isNull);
  });

  testWidgets('Save returns the updated title and description', (tester) async {
    EditRecordingDetailsResult? captured;
    var done = false;

    await tester.pumpWidget(
      _hostApp(
        initialTitle: 'Old',
        initialDescription: 'Old desc',
        onResult: (r) => captured = r,
        onDone: () => done = true,
      ),
    );

    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'New title');
    await tester.enterText(find.byType(TextField).last, _validDescription);

    await tester.tap(find.text(l10nEn.recording_saveChanges));
    await tester.pumpAndSettle();

    expect(done, isTrue);
    expect(captured, isNotNull);
    expect(captured!.title, 'New title');
    expect(captured!.description, _validDescription);
  });

  testWidgets('Cancel returns null', (tester) async {
    EditRecordingDetailsResult? captured;
    var done = false;

    await tester.pumpWidget(
      _hostApp(
        initialTitle: 'X',
        initialDescription: 'Y',
        onResult: (r) => captured = r,
        onDone: () => done = true,
      ),
    );

    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();

    await tester.tap(find.text(l10nEn.common_cancel));
    await tester.pumpAndSettle();

    expect(done, isTrue);
    expect(captured, isNull);
  });

  testWidgets('Save with empty title blocks pop and shows error', (
    tester,
  ) async {
    EditRecordingDetailsResult? captured;
    var done = false;

    await tester.pumpWidget(
      _hostApp(
        initialTitle: 'Old',
        initialDescription: _validDescription,
        onResult: (r) => captured = r,
        onDone: () => done = true,
      ),
    );

    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, '   ');
    await tester.tap(find.text(l10nEn.recording_saveChanges));
    await tester.pumpAndSettle();

    expect(done, isFalse, reason: 'sheet should still be open');
    expect(captured, isNull);
    expect(find.text(l10nEn.recording_titleRequired), findsOneWidget);
  });

  Future<void> saveAnswering(
    WidgetTester tester,
    RecordingMutationResult outcome, {
    required VoidCallback onDone,
  }) async {
    await tester.pumpWidget(
      _hostApp(
        initialTitle: 'Old',
        initialDescription: _validDescription,
        onResult: (_) {},
        onDone: onDone,
        outcome: outcome,
      ),
    );
    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Typed');
    await tester.enterText(
      find.byType(TextField).last,
      '$_validDescription Typed too.',
    );
    await tester.tap(find.text(l10nEn.recording_saveChanges));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  for (final (outcome, closes, sentence, sign) in [
    (
      RecordingMutationResult.success,
      true,
      l10nEn.recording_detailsSaved,
      Sign.check,
    ),
    (
      RecordingMutationResult.savedLocallyOnly,
      true,
      l10nEn.recording_savedOnDeviceOnly,
      Sign.device,
    ),
    (
      RecordingMutationResult.forbidden,
      false,
      l10nEn.recording_updateNoPermission,
      Sign.info,
    ),
    (
      RecordingMutationResult.failed,
      false,
      l10nEn.recording_updateFailed,
      Sign.info,
    ),
    (
      RecordingMutationResult.titleConflict,
      false,
      l10nEn.recording_nameTaken,
      null,
    ),
  ]) {
    testWidgets('a save answered ${outcome.name} closes: $closes', (
      tester,
    ) async {
      var done = false;
      await saveAnswering(tester, outcome, onDone: () => done = true);

      expect(done, closes);
      for (final typed in ['Typed', '$_validDescription Typed too.']) {
        expect(find.text(typed), closes ? findsNothing : findsOneWidget);
      }
      expect(find.text(sentence), findsOneWidget);
      expect(
        find.byWidgetPredicate((w) => w is BrushSign && w.sign == sign),
        sign == null ? findsNothing : findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
    });
  }

  testWidgets('the taken name leaves when the name is written again', (
    tester,
  ) async {
    await saveAnswering(
      tester,
      RecordingMutationResult.titleConflict,
      onDone: () {},
    );

    await tester.enterText(find.byType(TextField).first, 'Another');
    await tester.pump();

    expect(find.text(l10nEn.recording_nameTaken), findsNothing);
  });

  // ENG-354: the description carries the same weight as the title now — an
  // edit may not strip a recording back down to an unusable one-liner.
  group('description is required', () {
    final tooShortMessage = l10nEn.recording_descriptionTooShort(
      minDescriptionGraphemes,
    );

    Future<void> openSheet(
      WidgetTester tester, {
      required void Function(EditRecordingDetailsResult?) onResult,
      required VoidCallback onDone,
      String initialDescription = _validDescription,
    }) async {
      await tester.pumpWidget(
        _hostApp(
          initialTitle: 'Old',
          initialDescription: initialDescription,
          onResult: onResult,
          onDone: onDone,
        ),
      );
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();
    }

    testWidgets('Save with a too-short description blocks pop and explains', (
      tester,
    ) async {
      EditRecordingDetailsResult? captured;
      var done = false;

      await openSheet(
        tester,
        onResult: (r) => captured = r,
        onDone: () => done = true,
      );

      await tester.enterText(find.byType(TextField).last, 'Too short');
      await tester.tap(find.text(l10nEn.recording_saveChanges));
      await tester.pumpAndSettle();

      expect(done, isFalse, reason: 'sheet should still be open');
      expect(captured, isNull);
      expect(find.text(tooShortMessage), findsOneWidget);
    });

    testWidgets('lengthening the description clears the error and saves', (
      tester,
    ) async {
      EditRecordingDetailsResult? captured;
      var done = false;

      await openSheet(
        tester,
        initialDescription: '',
        onResult: (r) => captured = r,
        onDone: () => done = true,
      );

      await tester.tap(find.text(l10nEn.recording_saveChanges));
      await tester.pumpAndSettle();
      expect(find.text(tooShortMessage), findsOneWidget);

      await tester.enterText(find.byType(TextField).last, _validDescription);
      await tester.pumpAndSettle();
      expect(find.text(tooShortMessage), findsNothing);

      await tester.tap(find.text(l10nEn.recording_saveChanges));
      await tester.pumpAndSettle();

      expect(done, isTrue);
      expect(captured!.description, _validDescription);
    });
  });
}
