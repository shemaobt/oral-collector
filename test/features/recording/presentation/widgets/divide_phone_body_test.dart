import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/recording/domain/entities/local_recording_entity.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_detail_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_detail_state.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/storyteller_names_provider.dart';
import 'package:oral_collector/features/recording/presentation/widgets/cut_wave_card.dart';
import 'package:oral_collector/features/recording/presentation/widgets/divide_phone_body.dart';
import 'package:oral_collector/shared/widgets/app_button.dart';

import '../../../../support/text_scale.dart';

class _PlainDetail extends RecordingDetailNotifier {
  @override
  RecordingDetailState build(String arg) => const RecordingDetailState();
}

void main() {
  late int undone;
  late int divided;

  Future<void> pumpBody(
    WidgetTester tester, {
    List<WavePart> parts = const [(start: 0, end: 1, out: false)],
    int divisions = 0,
    double scale = 1.0,
  }) async {
    undone = 0;
    divided = 0;
    await pumpAtTextScale(
      tester,
      locale: const Locale('pt'),
      scale: scale,
      overrides: [
        storytellerNamesProvider.overrideWith((ref) => const {}),
        recordingDetailProvider.overrideWith(_PlainDetail.new),
      ],
      child: DividePhoneBody(
        recording: LocalRecordingEntity(
          id: 'r',
          projectId: 'p',
          genreId: 'g',
          title: 'Story',
          durationSeconds: 180,
          fileSizeBytes: 2048,
          format: 'm4a',
          localFilePath: '/audio/story.m4a',
          uploadStatus: 'local',
          cleaningStatus: 'none',
          recordedAt: DateTime(2026),
          createdAt: DateTime(2026),
          retryCount: 0,
          uploadedBytes: 0,
        ),
        total: const Duration(minutes: 3),
        position: const Duration(seconds: 48),
        playing: false,
        bars: List.filled(2000, 0.5),
        onLeave: () {},
        onToggle: () {},
        onSeek: (_) {},
        start: 0,
        end: 1,
        parts: parts,
        divisions: divisions,
        onDivideHere: () => divided++,
        onUndoLast: () => undone++,
      ),
    );
  }

  AppButton button(WidgetTester tester, String label) => tester.widget(
    find.ancestor(of: find.text(label), matching: find.byType(AppButton)),
  );

  testWidgets('with no division it says «Nenhuma divisão», offers no undo '
      'and «Continuar» is off', (tester) async {
    await pumpBody(tester);

    expect(find.text('Onde divide?'), findsOneWidget);
    expect(find.text('Nenhuma divisão'), findsOneWidget);
    expect(find.text('Desfazer a última'), findsNothing);
    expect(button(tester, 'Continuar').onPressed, isNull);
  });

  testWidgets('«Dividir aqui» carries the playhead time and divides', (
    tester,
  ) async {
    await pumpBody(tester);

    await tester.tap(find.text('Dividir aqui · 0:48'));

    expect(divided, 1);
  });

  testWidgets('with two divisions it counts three parts and «Desfazer a '
      'última» takes one back', (tester) async {
    await pumpBody(
      tester,
      divisions: 2,
      parts: const [
        (start: 0, end: 0.4, out: false),
        (start: 0.4, end: 0.7, out: false),
        (start: 0.7, end: 1, out: false),
      ],
    );

    expect(find.text('2 divisões · 3 partes'), findsOneWidget);
    await tester.tap(find.text('Desfazer a última'));

    expect(undone, 1);
  });

  testWidgets('one division counts in the singular', (tester) async {
    await pumpBody(
      tester,
      divisions: 1,
      parts: const [
        (start: 0, end: 0.5, out: false),
        (start: 0.5, end: 1, out: false),
      ],
    );

    expect(find.text('1 divisão · 2 partes'), findsOneWidget);
  });

  testWidgets('at text scale 2.0 nothing overflows', (tester) async {
    await pumpBody(
      tester,
      scale: 2.0,
      divisions: 2,
      parts: const [
        (start: 0, end: 0.4, out: false),
        (start: 0.4, end: 0.7, out: false),
        (start: 0.7, end: 1, out: false),
      ],
    );

    expectNoOverflow(tester);
  });
}
