import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/recording/domain/entities/local_recording_entity.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/split_origin_title_provider.dart';
import 'package:oral_collector/features/recording/presentation/widgets/recording_file_details.dart';

import '../../../../support/text_scale.dart';

void main() {
  Future<void> pump(WidgetTester tester, {required int pieces}) async {
    await pumpAtTextScale(
      tester,
      overrides: [
        splitOriginTitleProvider('o').overrideWith((ref) => 'The whole story'),
      ],
      child: RecordingFileDetails(
        recording: LocalRecordingEntity(
          id: 'r',
          projectId: 'p',
          genreId: 'g',
          durationSeconds: 482,
          fileSizeBytes: 2048,
          format: 'm4a',
          localFilePath: '',
          uploadStatus: 'uploaded',
          cleaningStatus: 'none',
          recordedAt: DateTime(2026),
          createdAt: DateTime(2026),
          retryCount: 0,
          uploadedBytes: 0,
          splitFromId: 'o',
          splitIndex: 0,
          splitSegmentCount: pieces,
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('a part of a split says which part and from what', (
    tester,
  ) async {
    await pump(tester, pieces: 3);

    expect(find.text('1 of 3'), findsOneWidget);
    expect(find.text('The whole story'), findsOneWidget);
  });

  testWidgets('an edit that kept one piece is not a part of anything', (
    tester,
  ) async {
    await pump(tester, pieces: 1);

    expect(find.text('Part'), findsNothing);
    expect(find.text('Split from'), findsNothing);
  });
}
