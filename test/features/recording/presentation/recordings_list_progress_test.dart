import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/recording/presentation/recordings_list_screen.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/shared/widgets/status_banner.dart';

import '../../../support/router_app.dart';
import '../../../support/upload_progress.dart';

void main() {
  testWidgets('progress leaves the list alone, the internet still moves it', (
    tester,
  ) async {
    final sync = UploadingSync();
    await pumpApp(
      tester,
      at: '/recordings',
      overrides: [syncNotifierProvider.overrideWith(() => sync)],
    );

    expect(await buildsOf<RecordingsListScreen>(tester, sync.advance), 0);

    sync.connect(false);
    await tester.pumpAndSettle();
    expect(find.byType(StatusBanner), findsOneWidget);

    sync.connect(true);
    await tester.pumpAndSettle();
    expect(find.byType(StatusBanner), findsNothing);
  });
}
