import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/recording/domain/entities/local_recording_entity.dart';
import 'package:oral_collector/features/recording/presentation/widgets/recording_page_header.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/l10n/app_localizations_en.dart';
import 'package:oral_collector/shared/utils/format.dart';

import '../../../../support/text_scale.dart';

class _Idle extends SyncNotifier {
  @override
  SyncState build() => const SyncState(isOnline: true);
}

LocalRecordingEntity _recording(
  DateTime recordedAt, {
  String uploadStatus = 'uploaded',
  String? title,
}) => LocalRecordingEntity(
  id: 'r-1',
  projectId: 'p',
  genreId: 'g',
  durationSeconds: 60,
  fileSizeBytes: 1,
  format: 'm4a',
  localFilePath: '/tmp/r-1.m4a',
  uploadStatus: uploadStatus,
  title: title,
  serverId: 's-1',
  cleaningStatus: 'none',
  recordedAt: recordedAt,
  createdAt: recordedAt,
  retryCount: 0,
  uploadedBytes: 0,
);

Future<void> _pump(WidgetTester tester, LocalRecordingEntity recording) async {
  await pumpAtTextScale(
    tester,
    overrides: [syncNotifierProvider.overrideWith(_Idle.new)],
    child: RecordingPageHeader(
      recording: recording,
      resolvedStoryteller: null,
      genreLine: '',
      onBack: () {},
    ),
  );
  await tester.pump();
}

void main() {
  final en = AppLocalizationsEn();

  testWidgets('a recording still on the device says so', (tester) async {
    await _pump(
      tester,
      _recording(DateTime(2026, 11, 23), uploadStatus: 'local'),
    );

    expect(find.text(en.sendState_onDevice), findsOneWidget);
  });

  testWidgets('a recording that needs the person has no state line', (
    tester,
  ) async {
    await _pump(
      tester,
      _recording(DateTime(2026, 11, 23), uploadStatus: 'failed_exhausted'),
    );

    expect(find.text(en.sendState_sent), findsNothing);
    expect(find.text(en.sendState_onDevice), findsNothing);
    expect(find.text(en.sendState_needsYou), findsNothing);
  });

  testWidgets('an untitled recording is named by its day and time', (
    tester,
  ) async {
    final at = DateTime(2026, 11, 23, 14, 5);
    await _pump(tester, _recording(at));

    expect(find.text(formatDayAndTime(at, 'en')), findsOneWidget);
  });

  group('the genre line shows only what is set', () {
    test('a set genre with no register still shows', () {
      expect(
        recordingGenreLine(
          hasGenre: true,
          genre: 'Discourse',
          subcategory: 'Assembly',
        ),
        'Discourse · Assembly',
      );
    });

    test('the placeholder genre is not a genre, the register still shows', () {
      expect(
        recordingGenreLine(
          hasGenre: false,
          genre: 'Unclassified',
          subcategory: 'Unclassified',
          register: 'Speech',
        ),
        'Speech',
      );
    });

    test('nothing set gives no line', () {
      expect(
        recordingGenreLine(
          hasGenre: false,
          genre: 'Unclassified',
          subcategory: 'Unclassified',
        ),
        '',
      );
    });
  });

  testWidgets('the date reads day, short month, year, as on the board', (
    tester,
  ) async {
    await pumpAtTextScale(
      tester,
      locale: const Locale('pt'),
      overrides: [syncNotifierProvider.overrideWith(_Idle.new)],
      child: RecordingPageHeader(
        recording: _recording(DateTime(2026, 11, 23, 10)),
        resolvedStoryteller: null,
        genreLine: '',
        onBack: () {},
      ),
    );
    await tester.pump();

    expect(find.text('Sem narrador · 23 nov 2026'), findsOneWidget);
  });

  testWidgets('a recording made 3 days ago and sent today reads only «Sent»', (
    tester,
  ) async {
    final threeDaysAgo = DateTime.now().subtract(const Duration(days: 3));
    await pumpAtTextScale(
      tester,
      overrides: [syncNotifierProvider.overrideWith(_Idle.new)],
      child: RecordingPageHeader(
        recording: _recording(threeDaysAgo),
        resolvedStoryteller: null,
        genreLine: '',
        onBack: () {},
      ),
    );
    await tester.pump();

    expect(find.text(AppLocalizationsEn().sendState_sent), findsOneWidget);
  });
}
