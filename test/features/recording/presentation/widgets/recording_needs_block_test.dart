import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/recording/domain/entities/local_recording_entity.dart';
import 'package:oral_collector/features/recording/domain/entities/pending_metadata_field.dart';
import 'package:oral_collector/features/recording/domain/entities/review_flag.dart';
import 'package:oral_collector/features/recording/domain/recording_row_state.dart';
import 'package:oral_collector/features/recording/domain/upload_stop_cause.dart';
import 'package:oral_collector/features/recording/presentation/recording_need_words.dart';
import 'package:oral_collector/features/recording/presentation/widgets/recording_needs_block.dart';
import 'package:oral_collector/l10n/app_localizations.dart';

import '../../../../support/text_scale.dart';

LocalRecordingEntity _recording({
  String status = 'uploaded',
  String? gcsUrl,
  String? secondaryGenreId,
  String? description = 'Uma história contada à beira do rio.',
  String metadataSyncStatus = MetadataSyncStatus.synced,
  UploadStopCause? uploadStopCause,
  String? serverId,
  List<ReviewFlag> reviewFlags = const [],
  Set<PendingMetadataField> owed = const {},
}) => LocalRecordingEntity(
  id: 'r-1',
  projectId: 'p',
  genreId: 'g',
  registerId: 'formal',
  description: description,
  storytellerId: 'st-1',
  secondaryGenreId: secondaryGenreId,
  secondaryRegisterId: secondaryGenreId == null ? null : 'formal',
  durationSeconds: 192,
  fileSizeBytes: 192,
  format: 'm4a',
  localFilePath: '/r-1.m4a',
  uploadStatus: status,
  gcsUrl: gcsUrl,
  metadataSyncStatus: metadataSyncStatus,
  cleaningStatus: 'none',
  recordedAt: DateTime(2026, 11, 23, 14, 32),
  createdAt: DateTime(2026, 11, 23, 14, 32),
  retryCount: 0,
  uploadedBytes: 0,
  uploadStopCause: uploadStopCause,
  serverId: serverId,
  reviewFlags: reviewFlags,
  pendingMetadataFields: owed,
);

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  final actions = <RecordingNeedAction>[];
  var fichaOpened = 0;

  setUp(() {
    actions.clear();
    fichaOpened = 0;
  });

  Future<void> pump(
    WidgetTester tester,
    LocalRecordingEntity recording, {
    bool canEdit = true,
  }) => pumpAtTextScale(
    tester,
    theme: AppTheme.lightTheme,
    child: SingleChildScrollView(
      child: RecordingNeedsBlock(
        recording: recording,
        canEdit: canEdit,
        onAction: actions.add,
        onCompleteFicha: () => fichaOpened++,
      ),
    ),
  );

  SemanticsNode buttonOf(WidgetTester tester, String label) =>
      tester.getSemantics(
        find.ancestor(
          of: find.text(label),
          matching: find.byType(FilledButton),
        ),
      );

  final on = isSemantics(
    isButton: true,
    hasEnabledState: true,
    isEnabled: true,
  );
  final off = isSemantics(
    isButton: true,
    hasEnabledState: true,
    isEnabled: false,
  );

  group('a reason\'s button asks for its action', () {
    final cases = {
      'failed_conflict': RecordingNeedAction.rename,
      'failed_description': RecordingNeedAction.writeDescription,
      'failed_exhausted': RecordingNeedAction.retry,
      'failed_missing_file': RecordingNeedAction.delete,
    };
    for (final MapEntry(key: status, value: action) in cases.entries) {
      testWidgets(status, (tester) async {
        await pump(tester, _recording(status: status));

        expect(find.text(l10n.recording_needsTitle), findsOneWidget);
        expect(find.text(l10n.sendState_needsYou), findsOneWidget);
        await tester.tap(find.text(needButton(l10n, action).$1));
        expect(actions, [action]);
      });
    }

    testWidgets('a secondary equal to the primary', (tester) async {
      await pump(tester, _recording(secondaryGenreId: 'g'));

      await tester.tap(find.text(l10n.recording_needRemoveSecondary));
      expect(actions, [RecordingNeedAction.removeSecondary]);
    });

    testWidgets('a details change not sent', (tester) async {
      await pump(
        tester,
        _recording(metadataSyncStatus: MetadataSyncStatus.failedExhausted),
      );

      await tester.tap(find.text(l10n.recording_needEditAgain));
      expect(actions, [RecordingNeedAction.editAgain]);
    });
  });

  testWidgets('the disc of a reason is heard as «Precisa de você»', (
    tester,
  ) async {
    await pump(tester, _recording(status: 'failed_exhausted'));

    expect(find.bySemanticsLabel(l10n.sendState_needsYou), findsNWidgets(2));
  });

  testWidgets('a details change the person may not make has its button off, '
      'even for an editor', (tester) async {
    await pump(
      tester,
      _recording(metadataSyncStatus: MetadataSyncStatus.failedForbidden),
    );

    expect(find.text(l10n.recording_needDetailsNotSent), findsOneWidget);
    expect(buttonOf(tester, l10n.recording_needEditAgain), off);
  });
  testWidgets('reasons come in order, then the incomplete record, which opens '
      '«Completar ficha»', (tester) async {
    await pump(
      tester,
      _recording(
        status: 'failed_missing_file',
        secondaryGenreId: 'g',
        description: null,
      ),
    );

    final lines = [
      l10n.recording_needAudioGone,
      l10n.recording_needSecondaryEqual,
      l10n.recording_fichaIncomplete,
    ].map((text) => tester.getTopLeft(find.text(text)).dy).toList();
    expect(lines, [...lines]..sort());
    expect(
      find.text(
        l10n.recordings_missingLine(l10n.recordings_missingDescription),
      ),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel(l10n.recording_fichaSign), findsOneWidget);

    await tester.tap(find.text(l10n.recording_completeFicha));
    expect(fichaOpened, 1);
  });

  testWidgets('every missing answer waiting to be sent: no «Completar ficha»', (
    tester,
  ) async {
    const flag = ReviewFlag(code: 'missing_storyteller', origin: 'system');
    await pump(
      tester,
      _recording(
        serverId: 's-1',
        reviewFlags: const [flag],
        metadataSyncStatus: MetadataSyncStatus.pending,
        owed: {PendingMetadataField.storyteller},
      ),
    );

    expect(find.text(l10n.recording_completeFicha), findsNothing);
  });

  testWidgets('a person who may not edit sees each button off, except retry', (
    tester,
  ) async {
    await pump(
      tester,
      _recording(
        status: 'failed_exhausted',
        secondaryGenreId: 'g',
        description: null,
      ),
      canEdit: false,
    );

    expect(buttonOf(tester, l10n.common_retry), on);
    expect(buttonOf(tester, l10n.recording_needRemoveSecondary), off);
    expect(buttonOf(tester, l10n.recording_completeFicha), off);
  });

  group('a send that stopped for good says why under its sentence', () {
    final cases = {
      UploadStopCause.noNetwork: l10n.recording_uploadStoppedNoNetwork,
      UploadStopCause.projectRefused:
          l10n.recording_uploadStoppedProjectRefused,
    };
    for (final MapEntry(key: cause, value: why) in cases.entries) {
      for (final canEdit in [true, false]) {
        testWidgets('${cause.name}, canEdit: $canEdit', (tester) async {
          await pump(
            tester,
            _recording(
              status: 'failed_exhausted',
              secondaryGenreId: 'g',
              uploadStopCause: cause,
            ),
            canEdit: canEdit,
          );

          final sentence = find.text(l10n.recording_needSendStopped);
          final line = find.text(why);
          expect(
            tester.getTopLeft(line).dy,
            greaterThanOrEqualTo(tester.getBottomLeft(sentence).dy),
          );
          expect(
            tester.getBottomLeft(line).dy,
            lessThanOrEqualTo(
              tester
                  .getTopLeft(find.text(l10n.recording_needSecondaryEqual))
                  .dy,
            ),
          );
          expect(
            tester.widget<Text>(line).style,
            tester.widget<Text>(sentence).style,
          );
        });
      }
    }

    for (final cause in [UploadStopCause.other, null]) {
      testWidgets('${cause?.name ?? 'none stored'}: the sentence alone', (
        tester,
      ) async {
        await pump(
          tester,
          _recording(status: 'failed_exhausted', uploadStopCause: cause),
        );

        expect(find.text(l10n.recording_needSendStopped), findsOneWidget);
        expect(find.text(l10n.recording_uploadStoppedNoNetwork), findsNothing);
        expect(
          find.text(l10n.recording_uploadStoppedProjectRefused),
          findsNothing,
        );
      });
    }
  });

  test('with nothing missing there is no «Falta»', () {
    expect(RecordingNeedsBlock.showsFor(_recording()), isFalse);
    expect(RecordingNeedsBlock.showsFor(_recording(description: null)), isTrue);
  });
}
