import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/router/app_router.dart';
import 'package:oral_collector/features/genre/domain/entities/genre.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_notifier.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_state.dart';
import 'package:oral_collector/features/home/presentation/notifiers/home_notifier.dart';
import 'package:oral_collector/features/home/presentation/notifiers/home_state.dart';
import 'package:oral_collector/features/home/presentation/notifiers/latest_recordings_provider.dart';
import 'package:oral_collector/features/home/presentation/widgets/home_top.dart';
import 'package:oral_collector/features/recording/data/local_recording_to_entity.dart';
import 'package:oral_collector/features/recording/data/server_to_local_recording.dart';
import 'package:oral_collector/features/recording/data/services/recovery_coordinator.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recordings_list_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recordings_list_state.dart';
import 'package:oral_collector/features/sync/data/providers.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/shared/widgets/slab_card.dart';

import '../../../support/router_app.dart';

class _Home extends HomeNotifier {
  _Home(this._read);

  final HomeState Function() _read;

  @override
  HomeState build() => _read();

  @override
  Future<void> refreshAll() async => state = _read();
}

class _OneGenre extends FakeGenreNotifier {
  @override
  GenreState build() => const GenreState(
    genres: [
      Genre(id: 'g1', name: 'Folk Tale', sortOrder: 1, subcategories: []),
    ],
  );
}

class _Waiting extends OnlineSync {
  _Waiting({required bool online}) : _online = online;

  final bool _online;

  @override
  SyncState build() => SyncState(
    isOnline: _online,
    pendingUploadCount: 2,
    autoUploadWifiOnly: true,
  );
}

InterruptedSession _session(String id) => InterruptedSession(
  sessionId: id,
  genreId: 'g1',
  subcategoryId: null,
  totalDuration: const Duration(seconds: 10),
  startedAt: DateTime(2026, 1, 1),
  segmentCount: 1,
);

Future<ProviderContainer> _pumpHome(
  WidgetTester tester, {
  int unsaved = 0,
  int incomplete = 0,
  List<String> notSent = const [],
  HomeState Function()? read,
  List<Override> extra = const [],
}) => pumpApp(
  tester,
  at: '/home',
  overrides: [
    homeNotifierProvider.overrideWith(
      () => _Home(
        read ??
            () => HomeState(incompleteCount: incomplete, notSentIds: notSent),
      ),
    ),
    genreNotifierProvider.overrideWith(_OneGenre.new),
    interruptedSessionsProvider.overrideWith(
      (ref) => [for (var i = 0; i < unsaved; i++) _session('s$i')],
    ),
    ...extra,
  ],
);

double _topOf(WidgetTester tester, Finder finder) => tester.getRect(finder).top;

double _bottomOf(WidgetTester tester, Finder finder) =>
    tester.getRect(finder).bottom;

String _location(ProviderContainer app) => app
    .read(routerProvider)
    .routerDelegate
    .currentConfiguration
    .last
    .matchedLocation;

final _genres = find.ancestor(
  of: find.text('Genres'),
  matching: find.byType(Row),
);

void main() {
  testWidgets('with nothing waiting the genres start 18 under the top', (
    tester,
  ) async {
    await _pumpHome(tester);

    expect(find.byType(SlabCard), findsNothing);
    expect(
      _topOf(tester, _genres.first) - _bottomOf(tester, find.byType(HomeTop)),
      18,
    );
  });

  for (final (unsaved, incomplete) in [(0, 3), (2, 3)]) {
    testWidgets('with $unsaved unsaved and $incomplete incomplete the block '
        'sits 18 under the top and 18 over the genres', (tester) async {
      await _pumpHome(tester, unsaved: unsaved, incomplete: incomplete);

      final block = find.byType(SlabCard);
      expect(
        _topOf(tester, block) - _bottomOf(tester, find.byType(HomeTop)),
        18,
      );
      expect(_topOf(tester, _genres.first) - _bottomOf(tester, block), 18);
    });
  }

  final doors = <(String, String, List<Override>)>[
    ('Complete', 'Complete', []),
    ('Continue', 'Continue', []),
    (
      'See all',
      'See all',
      [
        latestRecordingsProvider.overrideWith(
          (ref) => AsyncData([
            (
              recording: localRecordingToEntity(
                serverRecordingToLocal(serverRecording),
              ),
              storytellerName: null,
            ),
          ]),
        ),
      ],
    ),
    (
      'the line waiting for internet',
      '2 waiting for internet',
      [syncNotifierProvider.overrideWith(() => _Waiting(online: false))],
    ),
    (
      'the line waiting for Wi-Fi',
      '2 waiting for Wi-Fi',
      [
        syncNotifierProvider.overrideWith(() => _Waiting(online: true)),
        onWifiProvider.overrideWith((ref) => Stream.value(false)),
      ],
    ),
  ];

  for (final (door, label, overrides) in doors) {
    testWidgets('$door opens the recordings with no filter on', (tester) async {
      final app = await _pumpHome(
        tester,
        read: () => const HomeState(incompleteCount: 3, notFinishedCount: 4),
        extra: overrides,
      );
      final notifier = app.read(recordingsListNotifierProvider.notifier);
      await notifier.setView(RecordingsView.missing, refresh: false);
      notifier.setSearchQuery('hunter');
      await notifier.setGenreFilter('g1');
      await notifier.setSubcategoryFilter('s1');

      await tester.ensureVisible(find.text(label));
      await tester.tap(find.text(label));
      await settle(tester);

      final list = app.read(recordingsListNotifierProvider);
      expect(_location(app), '/recordings');
      expect(list.selectedGenreId, isNull);
      expect(list.selectedSubcategoryId, isNull);
      expect(list.searchQuery, isEmpty);
      expect(
        list.view,
        label == 'See all' ? RecordingsView.all : RecordingsView.missing,
      );
      expect(
        tester.widget<TextField>(find.byType(TextField).first).controller!.text,
        isEmpty,
      );
    });
  }

  testWidgets('the sendings that did not finish read their count', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpHome(tester, read: () => const HomeState(notFinishedCount: 4));

    expect(
      find.bySemanticsLabel(RegExp(r'^4\s+did not finish sending\s+Continue$')),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('not sent sits between unsaved and incomplete', (tester) async {
    await _pumpHome(tester, unsaved: 1, incomplete: 1, notSent: ['a', 'b']);

    final rows = [
      for (final label in ['Save', 'Resolve', 'Complete'])
        _topOf(tester, find.text(label)),
    ];
    expect(rows, [...rows]..sort());
    expect(find.text('Resolve'), findsOneWidget);
  });

  testWidgets('with nothing stopped there is no Resolve row', (tester) async {
    await _pumpHome(tester, unsaved: 1, incomplete: 1);

    expect(find.text('Save'), findsOneWidget);
    expect(find.text('Complete'), findsOneWidget);
    expect(find.text('Resolve'), findsNothing);
  });

  testWidgets('Resolve over one stopped recording opens it', (tester) async {
    final app = await _pumpHome(tester, notSent: [recordingId]);

    await tester.tap(find.text('Resolve'));
    await settle(tester);

    expect(_location(app), '/recording/$recordingId');
  });

  testWidgets('back from the stopped recording the count is read again', (
    tester,
  ) async {
    var home = const HomeState(notSentIds: [recordingId]);
    final app = await _pumpHome(tester, read: () => home);

    await tester.tap(find.text('Resolve'));
    await settle(tester);
    home = const HomeState();
    app.read(routerProvider).pop();
    await settle(tester);

    expect(_location(app), '/home');
    expect(find.text('Resolve'), findsNothing);
  });

  testWidgets('Resolve over many opens the recordings with no filter on', (
    tester,
  ) async {
    final app = await _pumpHome(tester, notSent: ['a', 'b']);
    await (app.read(
      recordingsListNotifierProvider.notifier,
    )..setSearchQuery('hunter')).setGenreFilter('g1');

    await tester.tap(find.text('Resolve'));
    await settle(tester);

    final list = app.read(recordingsListNotifierProvider);
    expect(_location(app), '/recordings');
    expect(list.selectedGenreId, isNull);
    expect(list.searchQuery, isEmpty);
  });
}
