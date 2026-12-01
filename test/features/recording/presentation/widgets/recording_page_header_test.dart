import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/recording/domain/entities/local_recording_entity.dart';
import 'package:oral_collector/features/recording/presentation/widgets/recording_page_header.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/l10n/app_localizations_en.dart';

import '../../../../support/text_scale.dart';

class _Idle extends SyncNotifier {
  @override
  SyncState build() => const SyncState(isOnline: true);
}

LocalRecordingEntity _recording(DateTime recordedAt) => LocalRecordingEntity(
  id: 'r-1',
  projectId: 'p',
  genreId: 'g',
  durationSeconds: 60,
  fileSizeBytes: 1,
  format: 'm4a',
  localFilePath: '/tmp/r-1.m4a',
  uploadStatus: 'uploaded',
  serverId: 's-1',
  cleaningStatus: 'none',
  recordedAt: recordedAt,
  createdAt: recordedAt,
  retryCount: 0,
  uploadedBytes: 0,
);

void main() {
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
