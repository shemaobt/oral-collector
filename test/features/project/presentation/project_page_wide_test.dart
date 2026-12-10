import 'dart:async';
import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/auth/data/providers/role_provider.dart';
import 'package:oral_collector/features/genre/domain/entities/genre.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_notifier.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_state.dart';
import 'package:oral_collector/features/project/data/providers.dart';
import 'package:oral_collector/features/project/domain/entities/stats.dart';
import 'package:oral_collector/features/project/domain/repositories/project_repository.dart';
import 'package:oral_collector/features/project/presentation/notifiers/stats_notifier.dart';
import 'package:oral_collector/features/project/presentation/notifiers/stats_state.dart';
import 'package:oral_collector/features/project/presentation/project_settings_screen.dart';
import 'package:oral_collector/features/project/presentation/widgets/hours_section.dart';
import 'package:oral_collector/features/project/presentation/widgets/project_page_head.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/storyteller/domain/entities/storyteller.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/project_storytellers_notifier.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/project_storytellers_state.dart';
import 'package:oral_collector/features/storyteller/presentation/storyteller_form.dart';
import 'package:oral_collector/features/storyteller/presentation/storyteller_form_screen.dart';
import 'package:oral_collector/features/storyteller/presentation/widgets/storytellers_section.dart';
import 'package:oral_collector/l10n/app_localizations_en.dart';
import 'package:oral_collector/shared/utils/format.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/router_app.dart';
import '../../../support/wide_page.dart';

final _l10n = AppLocalizationsEn();

Storyteller _storyteller(String id, String name, {required String createdBy}) =>
    Storyteller(
      id: id,
      projectId: 'p1',
      name: name,
      sex: StorytellerSex.female,
      externalAcceptanceConfirmed: true,
      createdByUserId: createdBy,
      createdAt: DateTime(2026, 1, 1),
    );

class _Storytellers extends ProjectStorytellersNotifier {
  @override
  Future<void> fetch(String projectId) async =>
      state = ProjectStorytellersState(
        projectId: projectId,
        storytellers: [
          _storyteller('s1', 'Ana Mbala', createdBy: 'u1'),
          _storyteller('s2', 'Beto Nzinga', createdBy: 'u2'),
        ],
      );
}

const _genres = [
  Genre(
    id: 'g1',
    name: 'Narrative',
    subcategories: [Subcategory(id: 's1', genreId: 'g1', name: 'Origin')],
  ),
  Genre(
    id: 'g2',
    name: 'Song',
    subcategories: [Subcategory(id: 's2', genreId: 'g2', name: 'Lullaby')],
  ),
];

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
  Future<void> fetchGenreStats(String projectId) async => state = StatsState(
    genreStats: const {
      'g1': GenreStat(
        genreId: 'g1',
        totalDurationSeconds: 7500,
        recordingCount: 1,
        subcategories: {},
      ),
    },
    answeredFor: projectId,
  );
}

class _SilentRepo implements ProjectRepository {
  @override
  Future<Never> getProject(String id) => Completer<Never>().future;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not expected in test');
}

Future<void> _frames(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  double width = 1024,
  double height = 998,
  bool web = false,
  bool manager = false,
}) async {
  SharedPreferences.setMockInitialValues({});
  final app = await pumpApp(
    tester,
    at: '/project/p1/settings',
    size: Size(width, height),
    settled: false,
    overrides: [
      isWebPlatformProvider.overrideWithValue(web),
      canManageProjectProvider('p1').overrideWithValue(manager),
      projectRepositoryProvider.overrideWithValue(_SilentRepo()),
      projectStorytellersNotifierProvider.overrideWith(_Storytellers.new),
      genreNotifierProvider.overrideWith(_Genres.new),
      statsNotifierProvider.overrideWith(_Stats.new),
    ],
  );
  await _frames(tester);
  return app;
}

void main() {
  testWidgets('from 1024 px the page holds the storytellers and the hours', (
    tester,
  ) async {
    await _pump(tester);

    expect(find.text('Ana Mbala'), findsOneWidget);
    expect(find.text(_l10n.projectHours_lead), findsOneWidget);
    expect(find.text(_l10n.storyteller_title), findsOneWidget);
    expect(find.text(_l10n.projectHours_title), findsOneWidget);
  });

  for (final (width, start, end) in wideFrame) {
    testWidgets('at $width px the page runs from $start to $end', (
      tester,
    ) async {
      await _pump(tester, width: width, web: true);

      expect(tester.getTopLeft(find.byType(ProjectPageHead)).dx, start);
      final hours = tester.getRect(find.byType(HoursSection));
      expect((hours.width, hours.right), (360, end));
    });
  }

  testWidgets('off the web at 1366 x 1024 the page is 1100 px in the middle', (
    tester,
  ) async {
    await _pump(tester, width: 1366, height: 1024);

    expect(tester.getTopLeft(find.byType(ProjectPageHead)).dx, 141);
    expect(tester.getTopRight(find.byType(HoursSection)).dx, 1241);
  });

  testWidgets('a member opens their own storyteller and no other', (
    tester,
  ) async {
    await _pump(tester, width: 1280);

    await tester.tap(find.text('Beto Nzinga'));
    await _frames(tester);
    expect(find.byType(StorytellerForm), findsNothing);

    await tester.tap(find.text('Ana Mbala'));
    await _frames(tester);
    expect(find.byType(StorytellerForm), findsOneWidget);
    expect(find.byType(StorytellerFormScreen), findsNothing);
    expect(find.byType(ProjectSettingsScreen), findsOneWidget);
  });

  testWidgets('a member adds a storyteller from the page', (tester) async {
    await _pump(tester, width: 1280);

    expect(find.text(_l10n.projectSettings_edit), findsNothing);
    expect(find.text(_l10n.common_invite), findsNothing);
    await tester.tap(
      find.descendant(
        of: find.byType(StorytellersSection),
        matching: find.text(_l10n.storyteller_createTitle),
      ),
    );
    await _frames(tester);

    final form = tester.widget<StorytellerForm>(find.byType(StorytellerForm));
    expect(form.isEdit, isFalse);
    expect(find.byType(StorytellerFormScreen), findsNothing);
    expect(find.byType(ProjectSettingsScreen), findsOneWidget);
  });

  testWidgets('a manager has «Edit», «Invite» and «New storyteller»', (
    tester,
  ) async {
    await _pump(tester, width: 1280, manager: true);

    expect(find.text(_l10n.projectSettings_edit), findsOneWidget);
    expect(find.text(_l10n.common_invite), findsOneWidget);
    expect(find.text(_l10n.storyteller_createTitle), findsOneWidget);
  });

  testWidgets('on the web a row and «New storyteller» close back to the page', (
    tester,
  ) async {
    await _pump(tester, web: true, manager: true);

    for (final door in ['Beto Nzinga', _l10n.storyteller_createTitle]) {
      await tester.tap(find.text(door));
      await _frames(tester);
      expect(find.byType(StorytellerFormScreen), findsNothing);
      await tester.tap(find.bySemanticsLabel('Close'));
      await _frames(tester);

      expect(find.byType(ProjectSettingsScreen), findsOneWidget);
      expect(find.byType(StorytellerForm), findsNothing);
    }
  });

  testWidgets('at 1023 px the page keeps its two doors', (tester) async {
    await _pump(tester, width: 1023);

    expect(find.text('Ana Mbala'), findsNothing);
    expect(find.text(_l10n.projectHours_lead), findsNothing);
    expect(find.text(_l10n.storyteller_title), findsOneWidget);
    expect(find.text(_l10n.projectHours_title), findsOneWidget);
  });

  testWidgets(
    'each genre of the hours opens on a click and closes on another',
    (tester) async {
      await _pump(tester, width: 1280);

      expect(find.text('Narrative'), findsOneWidget);
      expect(find.text('Song'), findsOneWidget);
      expect(find.text('Origin'), findsNothing);
      expect(find.text('Lullaby'), findsNothing);

      await tester.tap(find.text('Narrative'));
      await _frames(tester);
      expect(find.text('Origin'), findsOneWidget);
      expect(find.text('Lullaby'), findsNothing);

      await tester.tap(find.text('Song'));
      await _frames(tester);
      expect(find.text('Origin'), findsOneWidget);
      expect(find.text('Lullaby'), findsOneWidget);

      await tester.tap(find.text('Narrative'));
      await _frames(tester);
      expect(find.text('Origin'), findsNothing);
      expect(find.text('Lullaby'), findsOneWidget);
    },
  );

  testWidgets('a genre of the hours is a button that says if it is open', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, width: 1280);

    SemanticsNode genre() =>
        tester.getSemantics(find.bySemanticsLabel(RegExp('^Narrative')));
    expect(genre().flagsCollection.isExpanded, Tristate.isFalse);
    await tester.tap(find.text('Narrative'));
    await _frames(tester);
    expect(genre().flagsCollection.isExpanded, Tristate.isTrue);
    expect(genre().flagsCollection.isButton, isTrue);
    expect(genre().value, spokenHoursMinutes(_l10n, 7500));
    semantics.dispose();
  });

  testWidgets(
    'a genre added before an open one leaves it open and the other closed',
    (tester) async {
      final app = await _pump(tester, width: 1280);
      await tester.tap(find.text('Song'));
      await _frames(tester);

      app.read(genreNotifierProvider.notifier).state = const GenreState(
        genres: [
          Genre(id: 'g0', name: 'Proverb', subcategories: []),
          ..._genres,
        ],
      );
      await _frames(tester);

      expect(find.text('Lullaby'), findsOneWidget);
      expect(find.text('Origin'), findsNothing);
    },
  );
}
