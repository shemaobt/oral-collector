import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_notifier.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_state.dart';
import 'package:oral_collector/features/recording/domain/entities/local_recording_entity.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/storyteller_names_provider.dart';
import 'package:oral_collector/features/recording/presentation/widgets/stopped_web_send_row.dart';
import 'package:oral_collector/l10n/app_localizations_pt.dart';

import '../../../../support/text_scale.dart';

class _Genres extends GenreNotifier {
  @override
  GenreState build() => const GenreState();
}

final _pt = AppLocalizationsPt();

Future<void> _pump(
  WidgetTester tester, {
  required Size size,
  required bool hasStoredAudio,
  double scale = 1.0,
  double? boxWidth,
}) => pumpAtTextScale(
  tester,
  size: size,
  scale: scale,
  locale: const Locale('pt'),
  theme: AppTheme.lightTheme,
  overrides: [
    genreNotifierProvider.overrideWith(_Genres.new),
    storytellerNamesProvider.overrideWith((_) async => const {}),
  ],
  child: Align(
    alignment: Alignment.topLeft,
    child: SizedBox(
      width: boxWidth,
      child: StoppedWebSendRow(
        send: LocalRecordingEntity(
          id: 'web_s-1',
          projectId: 'p',
          genreId: 'g',
          title: 'relato-1',
          durationSeconds: 10,
          fileSizeBytes: 1024,
          format: 'm4a',
          cleaningStatus: 'none',
          retryCount: 0,
          uploadedBytes: 0,
          localFilePath: '/r.m4a',
          uploadStatus: 'web_uploading',
          serverId: 's-1',
          recordedAt: DateTime(2026, 1, 1),
          createdAt: DateTime(2026, 1, 1),
        ),
        hasStoredAudio: hasStoredAudio,
        sendingPercent: null,
        onContinue: () {},
        onDiscard: () {},
      ),
    ),
  ),
);

Finder _button(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(InkWell)).first;

void main() {
  const wide = Size(1280, 800);
  const narrow = Size(390, 844);

  testWidgets('wide: the sentence is at the left, the buttons at the right at '
      'their own size', (tester) async {
    await _pump(tester, size: wide, hasStoredAudio: false);

    final sentence = find.textContaining('Escolha de novo');
    final discard = _button(_pt.common_discard);
    final pick = _button(_pt.recording_pickFileAgain);
    expect(
      tester.getCenter(sentence).dy,
      closeTo(tester.getCenter(pick).dy, 24),
    );
    expect(
      tester.getTopLeft(sentence).dx,
      lessThan(tester.getTopLeft(discard).dx),
    );
    expect(tester.getTopRight(pick).dx, greaterThan(wide.width - 100));
    expect(tester.getSize(pick).width, lessThan(400));
  });

  testWidgets('wide: its buttons line up with a send that has its audio', (
    tester,
  ) async {
    await _pump(tester, size: wide, hasStoredAudio: false);
    final withoutAudio = tester.getTopRight(
      _button(_pt.recording_pickFileAgain),
    );
    await _pump(tester, size: wide, hasStoredAudio: true);
    final withAudio = tester.getTopRight(_button(_pt.common_continue));

    expect(withoutAudio.dx, closeTo(withAudio.dx, 0.5));
  });

  testWidgets('narrow: the sentence sits above its buttons', (tester) async {
    await _pump(tester, size: narrow, hasStoredAudio: false);

    expect(
      tester.getBottomLeft(find.textContaining('Escolha de novo')).dy,
      lessThan(tester.getTopLeft(_button(_pt.recording_pickFileAgain)).dy),
    );
  });

  testWidgets('wide with a sidebar and 2× text: the buttons fall under the '
      'sentence without overflowing', (tester) async {
    await _pump(
      tester,
      size: const Size(1024, 800),
      scale: 2.0,
      boxWidth: 712,
      hasStoredAudio: false,
    );

    expect(tester.takeException(), isNull);
    expect(
      tester.getTopLeft(_button(_pt.recording_pickFileAgain)).dy,
      greaterThanOrEqualTo(
        tester.getBottomLeft(find.textContaining('Escolha de novo')).dy,
      ),
    );
  });

  testWidgets('wide with a sidebar and 1.5× text: the sentence keeps its '
      'width', (tester) async {
    await _pump(
      tester,
      size: const Size(1024, 800),
      scale: 1.5,
      boxWidth: 712,
      hasStoredAudio: false,
    );

    expect(
      tester.getSize(find.textContaining('Escolha de novo')).width,
      greaterThan(300),
    );
  });
}
