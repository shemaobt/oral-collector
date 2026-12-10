import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/recording/domain/entities/classification.dart';
import 'package:oral_collector/features/recording/domain/entities/local_recording_entity.dart';
import 'package:oral_collector/features/recording/domain/entities/pending_metadata_field.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/stopped_web_sends_provider.dart';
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
  String genreId = 'g',
  DateTime? uploadedAt,
  String metadataSyncStatus = MetadataSyncStatus.synced,
}) => LocalRecordingEntity(
  id: 'r-1',
  projectId: 'p',
  genreId: genreId,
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
  uploadedAt: uploadedAt,
  metadataSyncStatus: metadataSyncStatus,
);

Future<void> _pump(
  WidgetTester tester,
  LocalRecordingEntity recording, {
  String? register,
  DateTime Function() now = DateTime.now,
  Set<String> stopped = const {},
}) async {
  await pumpAtTextScale(
    tester,
    overrides: [
      syncNotifierProvider.overrideWith(_Idle.new),
      stoppedSendServerIdsProvider.overrideWithValue(stopped),
    ],
    child: RecordingPageHeader(
      recording: recording,
      resolvedStoryteller: null,
      genreName: 'Discourse',
      subcategoryName: 'Assembly',
      registerName: register,
      onBack: () {},
      now: now,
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

  testWidgets('a send that stopped does not say it is sending', (tester) async {
    await _pump(
      tester,
      _recording(DateTime(2026, 11, 23), uploadStatus: 'web_uploading'),
      stopped: {'s-1'},
    );

    expect(find.text(en.sendState_sending), findsNothing);
  });

  group('a sent recording says when it was sent', () {
    for (final (name, sentAt, line) in [
      ('hours ago', DateTime(2026, 12, 2, 13).toUtc(), 'Sent · 2 h ago'),
      ('days ago, by its date', DateTime(2026, 11, 3, 9), 'Sent · Nov 3'),
      ('alone when the time is unknown', null, 'Sent'),
    ]) {
      testWidgets(name, (tester) async {
        final recording = _recording(DateTime(2026, 11, 2), uploadedAt: sentAt);
        await _pump(tester, recording, now: () => DateTime(2026, 12, 2, 15));

        expect(find.text(line), findsOneWidget);
      });
    }

    for (final (name, sentAt) in [
      ('late at night', DateTime(2026, 12, 2, 22, 30)),
      ('early in the morning', DateTime(2026, 12, 2, 0, 10)),
    ]) {
      testWidgets('$name, on the phone\'s day', (tester) async {
        final recording = _recording(
          DateTime(2026, 11, 2),
          uploadedAt: sentAt.toUtc(),
        );
        final now = sentAt.add(const Duration(hours: 1));
        await _pump(tester, recording, now: () => now);
        const line = 'Sent · 1 h ago';

        expect(find.text(line), findsOneWidget);
      });
    }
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

  group('a sent recording whose details change', () {
    for (final status in [
      MetadataSyncStatus.failedExhausted,
      MetadataSyncStatus.failedConflict,
      MetadataSyncStatus.failedForbidden,
    ]) {
      testWidgets('stopped ($status) gives way to «Falta»', (tester) async {
        await _pump(
          tester,
          _recording(DateTime(2026, 11, 23), metadataSyncStatus: status),
        );

        expect(find.text(en.sendState_sent), findsNothing);
      });
    }

    testWidgets('is still on its way keeps the line', (tester) async {
      await _pump(
        tester,
        _recording(
          DateTime(2026, 11, 23),
          metadataSyncStatus: MetadataSyncStatus.pending,
        ),
      );

      expect(find.text(en.sendState_sent), findsOneWidget);
    });
  });

  testWidgets('an untitled recording is named by its day and time', (
    tester,
  ) async {
    final at = DateTime(2026, 11, 23, 14, 5);
    await _pump(tester, _recording(at));

    expect(find.text(formatDayAndTime(at, 'en')), findsOneWidget);
  });

  group('the genre line shows only what is set', () {
    final at = DateTime(2026, 11, 23);

    testWidgets('a set genre with no register still shows', (tester) async {
      await _pump(tester, _recording(at));

      expect(find.text('Discourse · Assembly'), findsOneWidget);
    });

    testWidgets('the placeholder genre is not a genre, the register shows', (
      tester,
    ) async {
      await _pump(
        tester,
        _recording(at, genreId: kUnclassifiedGenreId),
        register: 'Speech',
      );

      expect(find.text('Speech'), findsOneWidget);
      expect(find.textContaining('Discourse'), findsNothing);
    });

    testWidgets('nothing set gives no line', (tester) async {
      await _pump(tester, _recording(at, genreId: kUnclassifiedGenreId));

      expect(find.textContaining('Discourse'), findsNothing);
      expect(find.textContaining('Speech'), findsNothing);
    });
  });
}
