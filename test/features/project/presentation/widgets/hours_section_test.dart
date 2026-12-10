import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/genre/domain/entities/genre.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_notifier.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_state.dart';
import 'package:oral_collector/features/project/domain/entities/stats.dart';
import 'package:oral_collector/features/project/presentation/notifiers/stats_notifier.dart';
import 'package:oral_collector/features/project/presentation/notifiers/stats_state.dart';
import 'package:oral_collector/features/project/presentation/widgets/hours_section.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/l10n/app_localizations_en.dart';
import 'package:oral_collector/shared/widgets/still_rows.dart';

import '../../../../support/text_scale.dart';

final _l10n = AppLocalizationsEn();

const _genres = [
  Genre(
    id: 'g1',
    name: 'Narrative',
    subcategories: [Subcategory(id: 's1', genreId: 'g1', name: 'Origin')],
  ),
  Genre(id: 'g2', name: 'Poetic / Song'),
];

Map<String, GenreStat> _recorded(int count) => {
  'g1': GenreStat(
    genreId: 'g1',
    totalDurationSeconds: 7500,
    recordingCount: count,
    subcategories: {
      's1': SubcategoryStat(
        subcategoryId: 's1',
        totalDurationSeconds: 7500,
        recordingCount: count,
      ),
    },
  ),
};

var _online = true;
var _serverFails = false;
Completer<void>? _server;

class _Sync extends SyncNotifier {
  @override
  SyncState build() => SyncState(isOnline: _online, connectivityKnown: true);

  void comeBack() => state = state.copyWith(isOnline: true);
}

class _Stats extends StatsNotifier {
  @override
  StatsState build() =>
      StatsState(genreStats: _recorded(99), answeredFor: 'p2');

  @override
  Future<void> fetchGenreStats(String projectId) async {
    await _server?.future;
    if (_serverFails) return;
    state = StatsState(genreStats: _recorded(18), answeredFor: projectId);
  }
}

class _Genres extends GenreNotifier {
  @override
  GenreState build() => const GenreState(genres: _genres);

  @override
  Future<void> fetchGenres() async {}
}

Future<void> _openGenre(WidgetTester tester) async {
  await tester.tap(find.text('Narrative'));
  await tester.pump();
}

Future<void> _pump(WidgetTester tester) async {
  await pumpAtTextScale(
    tester,
    overrides: [
      syncNotifierProvider.overrideWith(_Sync.new),
      statsNotifierProvider.overrideWith(_Stats.new),
      genreNotifierProvider.overrideWith(_Genres.new),
    ],
    child: const Scaffold(
      body: SingleChildScrollView(child: HoursSection(projectId: 'p1')),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  setUp(() {
    _online = true;
    _serverFails = false;
    _server = null;
  });

  testWidgets('it asks for this project hours and shows them', (tester) async {
    await _pump(tester);
    await _openGenre(tester);

    expect(find.text(_l10n.projectHours_recordings(18)), findsOneWidget);
  });

  testWidgets('a genre card is named by the genre\'s short name', (
    tester,
  ) async {
    await _pump(tester);

    expect(find.text('Poetry'), findsOneWidget);
  });

  testWidgets('another project hours never show', (tester) async {
    _server = Completer<void>();
    await _pump(tester);

    expect(find.text(_l10n.projectHours_recordings(99)), findsNothing);
    expect(find.byType(StillRows), findsNWidgets(2));
  });

  testWidgets('with no internet it says so, and loads on return', (
    tester,
  ) async {
    _online = false;
    await _pump(tester);

    expect(find.text(_l10n.projectHours_noInternetDescription), findsOneWidget);

    final app = ProviderScope.containerOf(
      tester.element(find.byType(HoursSection)),
    );
    (app.read(syncNotifierProvider.notifier) as _Sync).comeBack();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await _openGenre(tester);

    expect(find.text(_l10n.projectHours_recordings(18)), findsOneWidget);
  });

  testWidgets('a failed read says so, and retry loads', (tester) async {
    _serverFails = true;
    await _pump(tester);

    expect(find.text(_l10n.projectHours_loadFailed), findsOneWidget);

    _serverFails = false;
    await tester.tap(find.text(_l10n.common_retry));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await _openGenre(tester);

    expect(find.text(_l10n.projectHours_recordings(18)), findsOneWidget);
  });
}
