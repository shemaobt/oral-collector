import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/recording/presentation/widgets/trim_waveform.dart';
import 'package:oral_collector/features/recording/presentation/widgets/trim_waveform_panel.dart';
import 'package:oral_collector/l10n/app_localizations.dart';

const _division = 'Divisão em 1:12. Arraste para mudar';

Future<List<List<double>>> _pump(
  WidgetTester tester, {
  Set<int> excludedSegments = const {},
  List<double> splitPoints = const [0.4],
  TextDirection direction = TextDirection.ltr,
}) async {
  final emissions = <List<double>>[];
  var splits = splitPoints;
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('pt'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 400,
            child: Directionality(
              textDirection: direction,
              child: StatefulBuilder(
                builder: (context, setState) => TrimWaveform(
                  bars: List<double>.filled(64, 0.5),
                  splitPoints: splits,
                  excludedSegments: excludedSegments,
                  totalDuration: const Duration(minutes: 3),
                  onSplitPointsChanged: (next) {
                    emissions.add(next);
                    setState(() => splits = next);
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  return emissions;
}

Future<List<List<double>>> _pumpCard(
  WidgetTester tester, {
  double? playhead,
  double width = 436,
}) async {
  final emissions = <List<double>>[];
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('pt'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: width,
            child: TrimWaveformPanel(
              waveformBars: List<double>.filled(64, 0.5),
              splitPoints: const [0.4],
              excludedSegments: const {},
              totalDuration: const Duration(minutes: 3),
              keptDuration: const Duration(minutes: 3),
              playheadFraction: playhead,
              onSplitPointsChanged: emissions.add,
            ),
          ),
        ),
      ),
    ),
  );
  return emissions;
}

void main() {
  testWidgets('«2×» spreads the wave to twice the card, where a drag moves a '
      'division half as far', (tester) async {
    final handle = tester.ensureSemantics();
    final emissions = await _pumpCard(tester);

    await tester.tap(find.text('2×'));
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byType(TrimWaveform)).width, 800);
    await tester.dragFrom(
      tester.getCenter(find.bySemanticsLabel(_division)),
      const Offset(40, 0),
    );
    expect(emissions.last.single, closeTo(0.45, 0.005));
    handle.dispose();
  });

  testWidgets('what stays is centred under the wave, and the length ends '
      'where the wave does', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _pumpCard(tester, width: 1000);
    final wave = tester.getRect(find.byType(TrimWaveform));

    expect(tester.getRect(find.text('3:00')).right, wave.right);
    expect(
      tester.getCenter(find.text('Fica com 3:00 de 3:00')).dx,
      closeTo(wave.center.dx, 0.5),
    );
  });

  testWidgets('seen closer, the wave follows the playhead', (tester) async {
    await _pumpCard(tester, playhead: 0.1);
    await tester.tap(find.text('4×'));
    await tester.pumpAndSettle();
    final card = tester.getRect(find.byType(TrimWaveformPanel));
    expect(card.contains(tester.getCenter(find.text('1:12'))), isFalse);

    await _pumpCard(tester, playhead: 0.4);
    await tester.pumpAndSettle();

    expect(card.contains(tester.getCenter(find.text('1:12'))), isTrue);
  });

  testWidgets('seen closer, the wave stays put while it is held', (
    tester,
  ) async {
    await _pumpCard(tester, playhead: 0.1);
    await tester.tap(find.text('4×'));
    await tester.pumpAndSettle();
    final card = tester.getRect(find.byType(TrimWaveformPanel));
    final held = await tester.startGesture(
      tester.getCenter(find.byType(SingleChildScrollView)),
    );

    await _pumpCard(tester, playhead: 0.4);
    await tester.pumpAndSettle();
    expect(card.contains(tester.getCenter(find.text('1:12'))), isFalse);

    await held.up();
    await _pumpCard(tester, playhead: 0.41);
    await tester.pumpAndSettle();
    expect(card.contains(tester.getCenter(find.text('1:12'))), isTrue);
  });

  testWidgets('a division shows its time and is heard with it, and each part '
      'is named, the one taken out as such', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, excludedSegments: {1});

    expect(find.bySemanticsLabel(_division), findsOneWidget);
    expect(find.text('1:12'), findsOneWidget);
    expect(find.text('Parte 1'), findsOneWidget);
    expect(find.text('Parte 2 · tirada'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('of two divisions whose times would overlap, only the first '
      'shows its time', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, splitPoints: const [134 / 180, 137 / 180]);

    expect(find.text('2:14'), findsOneWidget);
    expect(find.text('2:17'), findsNothing);
    expect(
      find.bySemanticsLabel('Divisão em 2:17. Arraste para mudar'),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('the division being dragged keeps its time, over the one it '
      'would print on', (tester) async {
    await _pump(tester, splitPoints: const [0.4, 0.6]);
    final wave = tester.getRect(find.byType(TrimWaveform));
    final finger = await tester.startGesture(
      wave.centerLeft + const Offset(240, 0),
    );

    await finger.moveBy(const Offset(-20, 0));
    await finger.moveBy(const Offset(-40, 0));
    await tester.pump();
    expect(find.text('1:21'), findsOneWidget);
    expect(find.text('1:12'), findsNothing);

    await finger.up();
    await tester.pump();
    expect(find.text('1:12'), findsOneWidget);
    expect(find.text('1:21'), findsNothing);
  });

  testWidgets('a division drags by its own 22 wide area and by nothing '
      'beside it', (tester) async {
    final handle = tester.ensureSemantics();
    final emissions = await _pump(tester);
    final area = tester.getRect(find.bySemanticsLabel(_division));
    expect(area.width, 22);

    await tester.dragFrom(
      area.center + const Offset(13, 0),
      const Offset(40, 0),
    );
    expect(emissions, isEmpty);

    await tester.dragFrom(area.center, const Offset(40, 0));
    expect(emissions.last.single, closeTo(0.5, 0.005));
    handle.dispose();
  });

  testWidgets('of two divisions closer than the drag area, the one under the '
      'pointer moves', (tester) async {
    final emissions = await _pump(tester, splitPoints: const [0.25, 0.26]);
    final wave = tester.getRect(find.byType(TrimWaveform));

    await tester.dragFrom(
      wave.centerLeft + const Offset(104, 0),
      const Offset(100, 0),
    );

    expect(emissions.last, [0.25, closeTo(0.51, 0.005)]);
  });

  testWidgets('read from right to left, a division drags from its mirrored '
      'place', (tester) async {
    final emissions = await _pump(tester, direction: TextDirection.rtl);
    final wave = tester.getRect(find.byType(TrimWaveform));

    await tester.dragFrom(
      wave.centerRight - const Offset(160, 0),
      const Offset(-40, 0),
    );

    expect(emissions.last.single, closeTo(0.5, 0.005));
  });
}
