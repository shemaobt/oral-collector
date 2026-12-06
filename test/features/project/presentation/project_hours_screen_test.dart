import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:oral_collector/features/genre/domain/entities/genre.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_notifier.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_state.dart';
import 'package:oral_collector/features/project/domain/entities/stats.dart';
import 'package:oral_collector/features/project/presentation/notifiers/stats_notifier.dart';
import 'package:oral_collector/features/project/presentation/notifiers/stats_state.dart';
import 'package:oral_collector/features/project/presentation/project_hours_screen.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/l10n/app_localizations_pt.dart';

import '../../../support/text_scale.dart';

const _genres = [
  Genre(
    id: 'g1',
    name: 'Narrative',
    icon: 'book-open',
    subcategories: [
      Subcategory(id: 's1', genreId: 'g1', name: 'Origin / Creation Story'),
    ],
  ),
  Genre(
    id: 'unclassified',
    name: 'Unclassified',
    subcategories: [
      Subcategory(id: 'unclassified', genreId: 'unclassified', name: 'Other'),
    ],
  ),
];

const _answer = {
  'g1': GenreStat(
    genreId: 'g1',
    totalDurationSeconds: 7500,
    recordingCount: 18,
    subcategories: {
      's1': SubcategoryStat(
        subcategoryId: 's1',
        totalDurationSeconds: 7500,
        recordingCount: 18,
      ),
    },
  ),
};

class _Genres extends GenreNotifier {
  @override
  GenreState build() => const GenreState(genres: _genres);

  @override
  Future<void> fetchGenres() async {}
}

class _Stats extends StatsNotifier {
  @override
  StatsState build() => const StatsState();

  @override
  Future<void> fetchGenreStats(String projectId) async =>
      state = const StatsState(genreStats: _answer, answeredFor: 'p1');
}

class _Online extends SyncNotifier {
  @override
  SyncState build() => const SyncState(isOnline: true, connectivityKnown: true);
}

void main() {
  testWidgets('the hours show once the server answers on open', (tester) async {
    await pumpAtTextScale(
      tester,
      locale: const Locale('pt'),
      overrides: [
        genreNotifierProvider.overrideWith(_Genres.new),
        statsNotifierProvider.overrideWith(_Stats.new),
        syncNotifierProvider.overrideWith(_Online.new),
      ],
      child: const ProjectHoursScreen(projectId: 'p1'),
    );
    await tester.pump();

    expect(find.text('18 gravações'), findsOneWidget);
    expect(find.text('2 h 5 min'), findsNWidgets(2));
  });

  testWidgets('the line under the title scrolls with the sections', (
    tester,
  ) async {
    await pumpAtTextScale(
      tester,
      locale: const Locale('pt'),
      overrides: [
        genreNotifierProvider.overrideWith(_Genres.new),
        statsNotifierProvider.overrideWith(_Stats.new),
        syncNotifierProvider.overrideWith(_Online.new),
      ],
      child: const ProjectHoursScreen(projectId: 'p1'),
    );
    await tester.pump();

    expect(
      find.descendant(
        of: find.byType(Scrollable),
        matching: find.text(AppLocalizationsPt().projectHours_lead),
      ),
      findsOneWidget,
    );
  });
}
