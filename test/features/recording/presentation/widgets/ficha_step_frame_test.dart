import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/recording/domain/entities/local_recording_entity.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_player_notifier.dart';
import 'package:oral_collector/features/recording/presentation/widgets/ficha_step_frame.dart';
import 'package:oral_collector/features/recording/presentation/widgets/recording_player_controls.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/round_button.dart';

import '../../../../support/text_scale.dart';

class _MockPlayer extends Mock implements AudioPlayer {}

AudioPlayer _player() {
  final player = _MockPlayer();
  when(() => player.dispose()).thenAnswer((_) async {});
  when(
    () => player.playerStateStream,
  ).thenAnswer((_) => Stream.value(PlayerState(false, ProcessingState.ready)));
  return player;
}

final _recording = LocalRecordingEntity(
  id: 'rec-1',
  projectId: 'p1',
  genreId: 'unclassified',
  title: 'O rio',
  durationSeconds: 760,
  fileSizeBytes: 1000,
  format: 'm4a',
  localFilePath: '',
  uploadStatus: 'uploaded',
  cleaningStatus: 'none',
  recordedAt: DateTime(2026, 11, 3),
  createdAt: DateTime(2026, 11, 3),
  retryCount: 0,
  uploadedBytes: 0,
);

void main() {
  late AppLocalizations pt;

  setUpAll(() async {
    pt = await AppLocalizations.delegate.load(const Locale('pt'));
  });

  Future<void> pump(
    WidgetTester tester, {
    VoidCallback? onBack,
    VoidCallback? onClose,
  }) => pumpAtTextScale(
    tester,
    locale: const Locale('pt'),
    theme: AppTheme.lightTheme,
    overrides: [audioPlayerFactoryProvider.overrideWithValue(_player)],
    child: FichaStepFrame(
      step: 2,
      total: 3,
      onBack: onBack,
      onClose: onClose ?? () {},
      recording: _recording,
      storyteller: null,
      question: pt.saveForm_howWasSpeech,
      answers: const SizedBox(),
    ),
  );

  testWidgets('says which step of how many, the recording and the question', (
    tester,
  ) async {
    await pump(tester);

    expect(find.bySemanticsLabel(pt.saveForm_stepOf(2, 3)), findsOneWidget);
    expect(find.text('O rio'), findsOneWidget);
    expect(find.text('Sem narrador · 12:40 · 3 nov'), findsOneWidget);
    expect(find.text(pt.saveForm_howWasSpeech), findsOneWidget);
  });

  testWidgets('back and close each do their own thing', (tester) async {
    final pressed = <String>[];
    await pump(
      tester,
      onBack: () => pressed.add('back'),
      onClose: () => pressed.add('close'),
    );

    await tester.tap(find.bySemanticsLabel('Voltar'));
    await tester.tap(find.bySemanticsLabel(pt.common_close));

    expect(pressed, ['back', 'close']);
  });

  testWidgets('the play disc is pale like the close disc', (tester) async {
    await pump(tester);

    expect(
      tester.widget<PlayPauseDisc>(find.byType(PlayPauseDisc)).tone,
      RoundButtonTone.onCard,
    );
  });

  testWidgets('with nowhere to go back, there is no back disc', (tester) async {
    await pump(tester);

    expect(find.bySemanticsLabel('Voltar'), findsNothing);
  });
}
