import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_notifier.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_state.dart';
import 'package:oral_collector/features/recording/domain/entities/classification.dart';
import 'package:oral_collector/features/recording/domain/entities/local_recording_entity.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/stopped_web_sends_provider.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/storyteller_names_provider.dart';
import 'package:oral_collector/features/recording/presentation/widgets/recording_row.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';

import 'package:oral_collector/shared/widgets/upload_status_badge.dart';

import '../../../../support/geist.dart';
import '../../../../support/text_scale.dart';

class _Genres extends GenreNotifier {
  @override
  GenreState build() => const GenreState();
}

class _Idle extends SyncNotifier {
  @override
  SyncState build() => const SyncState();
}

const _phone = Size(360, 640);
const _largestAndroidFont = 2.0;

LocalRecordingEntity _recording({
  String? storytellerName,
  String? storytellerId,
  double seconds = 91,
  String status = 'local',
  bool whole = true,
  Duration age = const Duration(minutes: 8),
}) => LocalRecordingEntity(
  id: 'r-1',
  projectId: 'p',
  genreId: whole ? 'g' : kUnclassifiedGenreId,
  registerId: whole ? 'r' : '',
  title: 'Story',
  description: whole
      ? 'A description long enough to count as one for the row.'
      : null,
  storytellerName: storytellerName,
  storytellerId: storytellerId,
  durationSeconds: seconds,
  fileSizeBytes: 1024,
  format: 'm4a',
  cleaningStatus: 'none',
  retryCount: 0,
  uploadedBytes: 0,
  localFilePath: '/r.m4a',
  uploadStatus: status,
  recordedAt: DateTime.now().subtract(age),
  createdAt: DateTime(2026, 1, 1),
);

Future<void> _pump(
  WidgetTester tester,
  LocalRecordingEntity recording, {
  bool showsMissing = false,
  double scale = 1,
  Size size = _phone,
}) => pumpAtTextScale(
  tester,
  locale: const Locale('pt'),
  theme: AppTheme.lightTheme,
  size: size,
  scale: scale,
  overrides: [
    genreNotifierProvider.overrideWith(_Genres.new),
    syncNotifierProvider.overrideWith(_Idle.new),
    storytellerNamesProvider.overrideWith((_) async => const {}),
    stoppedSendServerIdsProvider.overrideWithValue(const {}),
  ],
  child: RecordingRow(
    onTap: () {},
    recording: recording,
    showsMissing: showsMissing,
  ),
);

RenderParagraph _paragraph(WidgetTester tester, Finder finder) =>
    tester.renderObject<RenderParagraph>(finder);

void main() {
  setUpAll(loadGeist);

  for (final scale in [1.5, 2.0]) {
    testWidgets('at ${scale}x a written state goes under the figures, which '
        'stay on one line', (tester) async {
      await _pump(
        tester,
        _recording(
          storytellerName: 'Ana',
          storytellerId: 's',
          whole: false,
          seconds: 3725,
        ),
        scale: scale,
      );

      final figures = find.textContaining('1:02:05');
      final boxes = _paragraph(tester, figures).getBoxesForSelection(
        const TextSelection(baseOffset: 0, extentOffset: 12),
      );
      expect(boxes.map((b) => b.top).toSet().length, 1);
      if (scale > 1.5) {
        expect(
          tester.getTopLeft(find.text('Falta ficha')).dy,
          greaterThanOrEqualTo(tester.getBottomLeft(figures).dy),
        );
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('at 390 dp and 1.5x the date does not break the figures', (
    tester,
  ) async {
    await _pump(
      tester,
      _recording(
        storytellerName: 'Ana',
        storytellerId: 's',
        whole: false,
        seconds: 65,
        age: const Duration(days: 60),
      ),
      scale: 1.5,
      size: const Size(390, 844),
    );

    final line = _paragraph(tester, find.textContaining('1:05'));
    final boxes = line.getBoxesForSelection(
      TextSelection(
        baseOffset: 0,
        extentOffset: line.text.toPlainText().length,
      ),
    );
    expect(boxes.map((b) => b.top).toSet().length, 1);
  });

  testWidgets('at 2.0x a sign-only state stays at the row end', (tester) async {
    await _pump(
      tester,
      _recording(
        storytellerName: 'Ana',
        storytellerId: 's',
        status: 'uploaded',
      ),
      scale: _largestAndroidFont,
    );

    expect(
      tester.getTopLeft(find.byType(UploadStatusBadge)).dx,
      greaterThanOrEqualTo(tester.getTopRight(find.text('Story')).dx),
    );
  });

  for (final width in [360.0, 390.0]) {
    testWidgets('at 1.0 and $width dp «Falta ficha» stays beside the text', (
      tester,
    ) async {
      await pumpAtTextScale(
        tester,
        locale: const Locale('pt'),
        theme: AppTheme.lightTheme,
        size: Size(width, 640),
        overrides: [
          genreNotifierProvider.overrideWith(_Genres.new),
          syncNotifierProvider.overrideWith(_Idle.new),
          storytellerNamesProvider.overrideWith((_) async => const {}),
          stoppedSendServerIdsProvider.overrideWithValue(const {}),
        ],
        child: RecordingRow(
          onTap: () {},
          recording: _recording(
            storytellerName: 'Ana',
            storytellerId: 's',
            whole: false,
          ),
        ),
      );

      expect(
        tester.getTopLeft(find.text('Falta ficha')).dy,
        lessThan(tester.getBottomLeft(find.text('Ana')).dy),
      );
    });
  }
}
