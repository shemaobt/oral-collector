import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/router/app_router.dart';
import 'package:oral_collector/features/genre/domain/entities/genre.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_notifier.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_state.dart';
import 'package:oral_collector/features/home/presentation/notifiers/home_notifier.dart';
import 'package:oral_collector/features/home/presentation/notifiers/home_state.dart';
import 'package:oral_collector/features/home/presentation/widgets/home_top.dart';
import 'package:oral_collector/features/recording/data/services/recovery_coordinator.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recordings_list_notifier.dart';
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

  testWidgets('Complete opens the recordings with no filter on', (
    tester,
  ) async {
    final app = await _pumpHome(tester, incomplete: 3);
    app.read(recordingsListNotifierProvider.notifier)
      ..setGenreFilter('g1')
      ..setSubcategoryFilter('s1')
      ..setSearchQuery('hunter');

    await tester.tap(find.text('Complete'));
    await settle(tester);

    final list = app.read(recordingsListNotifierProvider);
    expect(list.selectedGenreId, isNull);
    expect(list.selectedSubcategoryId, isNull);
    expect(list.searchQuery, isEmpty);
    expect(
      tester.widget<TextField>(find.byType(TextField).first).controller!.text,
      isEmpty,
    );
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
    app.read(recordingsListNotifierProvider.notifier)
      ..setGenreFilter('g1')
      ..setSearchQuery('hunter');

    await tester.tap(find.text('Resolve'));
    await settle(tester);

    final list = app.read(recordingsListNotifierProvider);
    expect(_location(app), '/recordings');
    expect(list.selectedGenreId, isNull);
    expect(list.searchQuery, isEmpty);
  });
}
