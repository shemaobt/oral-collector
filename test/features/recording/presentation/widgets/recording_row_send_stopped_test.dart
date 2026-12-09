import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_notifier.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_state.dart';
import 'package:oral_collector/features/recording/domain/entities/local_recording_entity.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/stopped_web_sends_provider.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/storyteller_names_provider.dart';
import 'package:oral_collector/features/recording/presentation/widgets/recording_row.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/l10n/app_localizations_pt.dart';

import '../../../../support/text_scale.dart';

class _Genres extends GenreNotifier {
  @override
  GenreState build() => const GenreState();
}

class _Idle extends SyncNotifier {
  @override
  SyncState build() => const SyncState();
}

final _pt = AppLocalizationsPt();

Future<void> _pump(WidgetTester tester, Set<String> stopped) => pumpAtTextScale(
  tester,
  locale: const Locale('pt'),
  theme: AppTheme.lightTheme,
  overrides: [
    genreNotifierProvider.overrideWith(_Genres.new),
    syncNotifierProvider.overrideWith(_Idle.new),
    storytellerNamesProvider.overrideWith((_) async => const {}),
    stoppedSendServerIdsProvider.overrideWithValue(stopped),
  ],
  child: RecordingRow(
    onTap: () {},
    recording: LocalRecordingEntity(
      id: 'web_s-1',
      projectId: 'p',
      genreId: 'g',
      title: 'Story',
      durationSeconds: 30,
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
  ),
);

void main() {
  testWidgets('a send that stopped reads «precisa de você»', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, {'s-1'});

    expect(
      find.bySemanticsLabel(RegExp(_pt.sendState_needsYou)),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel(RegExp(_pt.sendState_sending)), findsNothing);
    semantics.dispose();
  });

  testWidgets('a send that is running reads «Enviando»', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, const {});

    expect(
      find.bySemanticsLabel(RegExp(_pt.sendState_sending)),
      findsOneWidget,
    );
    semantics.dispose();
  });
}
