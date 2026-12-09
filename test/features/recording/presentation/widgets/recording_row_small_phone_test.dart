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
const _ahemToRoboto = 0.5;
const _largestAndroidFont = 2.0;
const _longName = 'Sebastião Fernandes dos Santos Albuquerque';

LocalRecordingEntity _recording({
  String? storytellerName,
  String? storytellerId,
  double seconds = 91,
  String status = 'local',
  bool whole = true,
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
  recordedAt: DateTime.now().subtract(const Duration(minutes: 8)),
  createdAt: DateTime(2026, 1, 1),
);

Future<void> _pump(
  WidgetTester tester,
  LocalRecordingEntity recording, {
  bool showsMissing = false,
  double scale = _ahemToRoboto,
}) => pumpAtTextScale(
  tester,
  locale: const Locale('pt'),
  theme: AppTheme.lightTheme,
  size: _phone,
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
  testWidgets('at the largest font the figures take a second line, whole', (
    tester,
  ) async {
    await _pump(
      tester,
      _recording(storytellerName: _longName, storytellerId: 's'),
      scale: _largestAndroidFont,
    );

    final name = find.text(_longName);
    final figures = find.text('1:31 · há 8 min');
    expect(_paragraph(tester, name).didExceedMaxLines, true);
    expect(_paragraph(tester, figures).didExceedMaxLines, false);
    expect(
      tester.getTopLeft(figures).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(name).dy),
    );
    expect(find.byType(UploadStatusBadge), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a long name is cut, the length and time stay whole', (
    tester,
  ) async {
    await _pump(
      tester,
      _recording(storytellerName: _longName, storytellerId: 's'),
    );

    expect(_paragraph(tester, find.text(_longName)).didExceedMaxLines, true);
    final rest = find.textContaining('· 1:31 · há 8 min');
    expect(rest, findsOneWidget);
    expect(_paragraph(tester, rest).didExceedMaxLines, false);
    expect(tester.takeException(), isNull);
  });

  testWidgets('«Sem narrador» yields before «1:00:00 · há 8 min» does', (
    tester,
  ) async {
    await _pump(tester, _recording(seconds: 3600, storytellerId: 's'));

    final rest = find.textContaining('· 1:00:00 · há 8 min');
    expect(rest, findsOneWidget);
    expect(_paragraph(tester, rest).didExceedMaxLines, false);
    expect(tester.takeException(), isNull);
  });

  for (final scale in [_ahemToRoboto, 1.8, _largestAndroidFont]) {
    group('at font scale $scale', () {
      testWidgets('«Falta:» goes on to a second line and names all three', (
        tester,
      ) async {
        await _pump(
          tester,
          _recording(
            storytellerId: 's',
            status: 'failed_exhausted',
            whole: false,
          ),
          showsMissing: true,
          scale: scale,
        );

        final line = find.textContaining('Falta:');
        expect(_paragraph(tester, line).didExceedMaxLines, false);
        expect(
          _paragraph(tester, line).text.toPlainText(),
          allOf(contains('gênero'), contains('descrição')),
        );
        expect(tester.takeException(), isNull);
      });
    });
  }

  testWidgets('a «Falta:» line that fits stays on one line', (tester) async {
    await _pump(
      tester,
      _recording(storytellerId: 's').copyWith(description: null),
      showsMissing: true,
    );

    final box = _paragraph(tester, find.textContaining('Falta:'));
    expect(box.getMinIntrinsicHeight(double.infinity), box.size.height);
    expect(box.didExceedMaxLines, false);
  });

  testWidgets('at the largest font a written state goes under the figures', (
    tester,
  ) async {
    await _pump(
      tester,
      _recording(storytellerName: 'Ana', storytellerId: 's', whole: false),
      scale: _largestAndroidFont,
    );

    final figures = find.textContaining('1:31 · há 8 min');
    final state = find.text('Falta ficha');
    expect(_paragraph(tester, figures).didExceedMaxLines, false);
    expect(
      tester.getTopLeft(state).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(figures).dy),
    );
    expect(tester.takeException(), isNull);
  });
}
