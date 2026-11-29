import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/home/presentation/widgets/latest_recordings.dart';
import 'package:oral_collector/features/recording/domain/entities/local_recording_entity.dart';
import 'package:oral_collector/features/recording/domain/entities/review_flag.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/l10n/app_localizations_pt.dart';

import '../../../../support/text_scale.dart';

class _Uploading extends SyncNotifier {
  _Uploading(this._id);

  final String? _id;

  @override
  SyncState build() =>
      SyncState(isOnline: true, uploadingId: _id, syncProgress: 42);
}

const _missingTeller = ReviewFlag(code: 'missing_storyteller', origin: 'auto');

LocalRecordingEntity _sent(List<ReviewFlag> flags) => LocalRecordingEntity(
  id: 'r-1',
  projectId: 'p',
  genreId: 'g',
  durationSeconds: 192,
  fileSizeBytes: 1,
  format: 'm4a',
  localFilePath: '/tmp/r-1.m4a',
  uploadStatus: 'uploaded',
  serverId: 's-1',
  cleaningStatus: 'none',
  recordedAt: DateTime.now(),
  createdAt: DateTime.now(),
  retryCount: 0,
  uploadedBytes: 0,
  reviewFlags: flags,
);

void main() {
  final pt = AppLocalizationsPt();

  final states = <(String, List<ReviewFlag>, String?, String)>[
    (
      'a resend in flight wins over a missing detail',
      [_missingTeller],
      'r-1',
      pt.sendState_sendingPercent(42),
    ),
    (
      'sent with a missing detail asks for it',
      [_missingTeller],
      null,
      pt.sendState_missingDetails,
    ),
    ('sent and complete shows the check', [], null, pt.sendState_sent),
  ];

  Future<void> pump(
    WidgetTester tester,
    List<ReviewFlag> flags,
    String? uploadingId,
  ) => pumpAtTextScale(
    tester,
    locale: const Locale('pt'),
    overrides: [
      syncNotifierProvider.overrideWith(() => _Uploading(uploadingId)),
    ],
    child: LatestRecordings(
      recordings: [(recording: _sent(flags), storytellerName: null)],
      genres: const [],
      onOpen: (_) {},
      onSeeAll: () {},
    ),
  );

  for (final (name, flags, uploadingId, label) in states) {
    testWidgets('the row\'s state: $name', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(tester, flags, uploadingId);

      expect(find.bySemanticsLabel(RegExp(label)), findsOneWidget);
      semantics.dispose();
    });
  }

  testWidgets('the meta reads the length and the when', (tester) async {
    await pump(tester, const [], null);

    expect(find.text('3:12 · ${pt.when_now}'), findsOneWidget);
  });
}
