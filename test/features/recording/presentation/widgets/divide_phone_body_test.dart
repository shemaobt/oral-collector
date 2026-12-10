import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/features/recording/domain/entities/local_recording_entity.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_detail_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_detail_state.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/storyteller_names_provider.dart';
import 'package:oral_collector/features/recording/presentation/widgets/cut_wave_card.dart';
import 'package:oral_collector/features/recording/presentation/widgets/divide_phone_body.dart';
import 'package:oral_collector/features/storyteller/data/providers.dart';
import 'package:oral_collector/features/storyteller/data/repositories/local_storyteller_repository.dart';
import 'package:oral_collector/features/storyteller/domain/entities/storyteller.dart';
import 'package:oral_collector/features/storyteller/domain/repositories/storyteller_repository.dart';
import 'package:oral_collector/shared/widgets/app_button.dart';

import '../../../../support/text_scale.dart';

class _PlainDetail extends RecordingDetailNotifier {
  @override
  RecordingDetailState build(String arg) => const RecordingDetailState();
}

class _NoCache extends Mock implements LocalStorytellerRepository {}

class _Server extends Mock implements StorytellerRepository {}

void main() {
  late int undone;
  late int divided;

  Future<void> pumpBody(
    WidgetTester tester, {
    List<WavePart> parts = const [(start: 0, end: 1, out: false)],
    int divisions = 0,
    double scale = 1.0,
    String? storytellerId,
    List<Override> storytellers = const [],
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
        ...storytellers,
      ],
      child: DividePhoneBody(
        recording: LocalRecordingEntity(
          id: 'r',
          projectId: 'p',
          genreId: 'g',
          storytellerId: storytellerId,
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

  testWidgets('a storyteller no loaded screen knows is asked for and named', (
    tester,
  ) async {
    final cache = _NoCache();
    final server = _Server();
    when(() => cache.getById('s1')).thenAnswer((_) async => null);
    when(() => server.get('s1')).thenAnswer(
      (_) async => Storyteller(
        id: 's1',
        projectId: 'p',
        name: 'Dona Iraci',
        sex: StorytellerSex.female,
        externalAcceptanceConfirmed: true,
        createdAt: DateTime(2026),
      ),
    );

    await pumpBody(
      tester,
      storytellerId: 's1',
      storytellers: [
        localStorytellerRepositoryProvider.overrideWithValue(cache),
        storytellerApiRepositoryProvider.overrideWithValue(server),
      ],
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Dona Iraci ·'), findsOneWidget);
  });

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
