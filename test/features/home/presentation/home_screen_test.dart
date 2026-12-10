import 'dart:async';
import 'dart:convert';
import 'dart:io' show HandshakeException;

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/errors/app_exception.dart';
import 'package:oral_collector/core/l10n/locale_provider.dart';
import 'package:oral_collector/core/network/authenticated_client.dart';
import 'package:oral_collector/core/observability/error_reporter.dart';
import 'package:oral_collector/core/router/app_router.dart';
import 'package:oral_collector/core/theme/app_colors.dart';
import 'package:oral_collector/features/auth/data/providers/role_provider.dart';
import 'package:oral_collector/features/genre/data/genre_cache.dart';
import 'package:oral_collector/features/genre/data/providers.dart';
import 'package:oral_collector/features/genre/data/repositories/genre_repository.dart';
import 'package:oral_collector/features/genre/domain/entities/genre.dart';
import 'package:oral_collector/features/genre/domain/repositories/genre_repository.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_notifier.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_state.dart';
import 'package:oral_collector/features/home/presentation/notifiers/home_notifier.dart';
import 'package:oral_collector/features/home/presentation/notifiers/home_state.dart';
import 'package:oral_collector/features/home/presentation/widgets/falta_fazer.dart';
import 'package:oral_collector/features/home/presentation/widgets/genres_hours_card.dart';
import 'package:oral_collector/features/home/presentation/widgets/home_still_shapes.dart';
import 'package:oral_collector/features/home/presentation/widgets/internet_line.dart';
import 'package:oral_collector/features/invite/data/providers.dart';
import 'package:oral_collector/features/invite/domain/entities/invite.dart';
import 'package:oral_collector/features/invite/domain/repositories/invite_repository.dart';
import 'package:oral_collector/features/project/data/project_cache.dart';
import 'package:oral_collector/features/project/data/providers.dart';
import 'package:oral_collector/features/project/domain/entities/language.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/project/domain/entities/project_stats.dart';
import 'package:oral_collector/features/project/domain/entities/stats.dart';
import 'package:oral_collector/features/project/domain/repositories/project_repository.dart';
import 'package:oral_collector/features/project/domain/repositories/stats_repository.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_notifier.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_stats_provider.dart';
import 'package:oral_collector/features/project/presentation/notifiers/stats_notifier.dart';
import 'package:oral_collector/features/project/presentation/notifiers/stats_state.dart';
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/data/server_to_local_recording.dart';
import 'package:oral_collector/features/recording/domain/entities/recording_filter.dart';
import 'package:oral_collector/features/recording/domain/entities/server_recording.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/storyteller/data/providers.dart';
import 'package:oral_collector/features/storyteller/data/repositories/local_storyteller_repository.dart';
import 'package:oral_collector/features/sync/data/providers.dart';
import 'package:oral_collector/features/sync/domain/repositories/connectivity_service.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/shared/widgets/app_share_bar.dart';
import 'package:oral_collector/shared/widgets/locale_picker_sheet.dart';
import 'package:oral_collector/shared/widgets/quiet_line.dart';
import 'package:oral_collector/shared/widgets/status_banner.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/router_app.dart';

class _Home extends HomeNotifier {
  _Home([this._home = const HomeState()]);

  final HomeState _home;

  @override
  HomeState build() => _home;

  @override
  Future<void> refreshAll() async {}

  @override
  void computeTotals() {}
}

class _Genres extends GenreNotifier {
  @override
  GenreState build() => GenreState(
    genres: [for (final (id, name) in _genreNames) Genre(id: id, name: name)],
  );

  @override
  Future<void> fetchGenres() async {}
}

class _GenresLoading extends GenreNotifier {
  @override
  GenreState build() => const GenreState(isLoading: true);

  @override
  Future<void> fetchGenres() async {}
}

class _ServerHours extends StatsNotifier {
  @override
  StatsState build() => StatsState(
    answeredFor: project.id,
    genreStats: {
      for (final (id, seconds) in _serverHours)
        id: GenreStat(
          genreId: id,
          totalDurationSeconds: seconds,
          recordingCount: 1,
        ),
    },
  );

  @override
  Future<void> fetchGenreStats(String projectId) async {}
}

const _genreNames = [
  ('n', 'Narrative'),
  ('p', 'Poetic / Song'),
  ('i', 'Instructional / Regulatory'),
  ('d', 'Oral Discourse'),
];
const _serverHours = [
  ('n', 18600.0),
  ('p', 7200.0),
  ('i', 11400.0),
  ('d', 3000.0),
];

class _SyncAt extends SyncNotifier {
  _SyncAt(this._state);

  final SyncState _state;

  @override
  SyncState build() => _state;

  @override
  Future<void> processQueue() async {}
}

class _Network implements ConnectivityService {
  _Network({required this.wifi});

  final bool? wifi;

  @override
  Future<bool> get isOnline async => true;

  @override
  Future<bool> get isOnWifi => switch (wifi) {
    final onWifi? => Future.value(onWifi),
    null => Completer<bool>().future,
  };

  @override
  Stream<bool> get onConnectivityChanged => const Stream.empty();
}

const _offline = 'No internet. What you record stays here.';
const _waitingWifi = '3 waiting for Wi-Fi';
const _heldForWifi = SyncState(
  isOnline: true,
  pendingUploadCount: 3,
  blockReason: SyncBlockReason.wifiOnly,
);

const _guarani = Project(id: 'g', name: 'Guarani · Jonas', languageId: 'l');
const _asMember = 'Invitation to join as a member';

class _Server implements InviteRepository, ProjectRepository {
  _Server({
    required this.joined,
    this.refusesAccept = false,
    this.refusesDecline = false,
    bool invited = true,
  }) {
    if (!invited) pending.clear();
  }

  final List<Project> joined;
  bool down = false;
  int asked = 0;
  Completer<void>? slow;
  final bool refusesAccept;
  final bool refusesDecline;
  Completer<void>? hold;
  final pending = [
    const Invite(
      id: 'i1',
      projectId: 'g',
      projectName: 'Guarani · Jonas',
      role: 'member',
      status: 'pending',
    ),
  ];

  @override
  Future<List<Invite>> fetchMyInvites() async {
    final asked = List.of(pending);
    if (hold case final held?) await held.future;
    return asked;
  }

  @override
  Future<void> acceptInvite(String inviteId) async {
    if (refusesAccept) throw const ServerException(statusCode: 500);
    pending.removeWhere((i) => i.id == inviteId);
    joined.add(_guarani);
  }

  @override
  Future<void> declineInvite(String inviteId) async {
    if (refusesDecline) throw const ServerException(statusCode: 500);
    pending.removeWhere((i) => i.id == inviteId);
  }

  @override
  Future<List<Project>> listProjects() async {
    asked++;
    if (down) throw const ServerException(statusCode: 503);
    if (slow case final held?) await held.future;
    return List.of(joined);
  }

  @override
  Future<List<Language>> listLanguages() async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not expected');
}

class _NoCache implements ProjectCache {
  @override
  Future<ProjectCacheSnapshot?> read() async => null;

  @override
  Future<void> write(List<Project> projects, List<Language> languages) async {}
}

class _Held implements ProjectCache {
  @override
  Future<ProjectCacheSnapshot?> read() async =>
      const ProjectCacheSnapshot(projects: [project], languages: []);

  @override
  Future<void> write(List<Project> projects, List<Language> languages) async {}
}

class _LateCache implements ProjectCache {
  final answers = Completer<void>();

  @override
  Future<ProjectCacheSnapshot?> read() async {
    await answers.future;
    return null;
  }

  @override
  Future<void> write(List<Project> projects, List<Language> languages) async {}
}

class _Checks implements GenreRepository, GenreCache, StatsRepository {
  Completer<void>? slowGenres;
  Completer<void>? slowStats;
  bool down = false;
  bool statsDown = false;
  Map<String, GenreStat> hours = const {};
  List<Genre>? cached;

  Future<void> _answer(Completer<void>? slow) async {
    if (slow case final held?) await held.future;
    if (down) throw const ServerException(statusCode: 503);
  }

  @override
  Future<List<Genre>> listGenres() async {
    await _answer(slowGenres);
    return [for (final (id, name) in _genreNames) Genre(id: id, name: name)];
  }

  @override
  Future<Map<String, GenreStat>> fetchGenreStats(String projectId) async {
    await _answer(slowStats);
    if (statsDown) throw const ServerException(statusCode: 503);
    return hours;
  }

  @override
  Future<List<Genre>?> read() async => cached;

  @override
  Future<void> write(List<Genre> genres) async {}
}

class _Wire extends Fake implements AuthenticatedClient {
  Object? failure;

  @override
  Future<http.Response> get(String path) async {
    final failing = failure;
    if (failing != null) throw failing;
    return http.Response(
      jsonEncode([
        for (final (id, name) in _genreNames) {'id': id, 'name': name},
      ]),
      200,
    );
  }
}

class _NoStats extends StatsNotifier {
  @override
  StatsState build() => const StatsState();

  @override
  Future<void> fetchGenreStats(String projectId) async {}
}

class _Latest extends FakeApi {
  bool down = false;
  bool none = false;

  @override
  Future<List<ServerRecording>> listRecordings(
    String projectId, {
    int offset = 0,
    int limit = 50,
    String? title,
    String? uploadStatus,
    bool anyReviewFlag = false,
    RecordingFilter filter = noRecordingFilter,
    String search = '',
  }) async {
    if (down) throw const ServerException(statusCode: 503);
    return none ? const [] : [serverRecording];
  }
}

class _NoTellers extends Fake implements LocalStorytellerRepository {
  @override
  Future<Map<String, String>> namesByProject(
    String projectId,
    String? userId,
  ) async => const {};
}

const _notLoaded = 'Could not load the project.';

class _English extends LocaleNotifier {
  @override
  Locale? build() => const Locale('en');
}

class _NoChoice extends LocaleNotifier {
  @override
  Locale? build() => null;
}

class _Connection extends SyncNotifier {
  _Connection({required bool online, required bool known})
    : _online = online,
      _known = known;

  final bool _online;
  final bool _known;

  @override
  SyncState build() => SyncState(isOnline: _online, connectivityKnown: _known);

  void comeBack() =>
      state = const SyncState(isOnline: true, connectivityKnown: true);

  void goOffline() => state = const SyncState(connectivityKnown: true);

  @override
  Future<void> processQueue() async {}
}

Future<ProviderContainer> _homeWith(
  WidgetTester tester,
  _Server server, {
  bool online = true,
  bool canCreate = false,
  bool genresLoading = false,
  ProjectCache? cache,
  HomeState? home = const HomeState(),
  bool settled = true,
  _Checks? checks,
  _Wire? wire,
  bool connectivityKnown = true,
  bool web = false,
  bool saved = true,
  Size size = const Size(390, 844),
  StatsNotifier Function() stats = _NoStats.new,
  _Latest? latest,
}) {
  SharedPreferences.setMockInitialValues({});
  return pumpApp(
    tester,
    at: '/home',
    settled: settled,
    size: size,
    overrides: [
      if (latest != null) ...[
        recordingApiRepositoryProvider.overrideWithValue(latest),
        localStorytellerRepositoryProvider.overrideWithValue(_NoTellers()),
      ],
      if (genresLoading) genreNotifierProvider.overrideWith(_GenresLoading.new),
      canCreateProjectProvider.overrideWithValue(canCreate),
      if (home != null)
        homeNotifierProvider.overrideWith(() => _Home(home))
      else ...[
        localRecordingRepositoryProvider.overrideWithValue(
          _Browser()..finish(),
        ),
        projectStatsProvider.overrideWith((ref, _) async {
          if (checks!.statsDown) throw const ServerException(statusCode: 503);
          return const ProjectStats(recordingsWithReviewFlags: 1);
        }),
      ],
      if (checks != null) ...[
        genreNotifierProvider.overrideWith(GenreNotifier.new),
        genreRepositoryProvider.overrideWithValue(
          wire == null
              ? checks
              : GenreRepositoryImpl(
                  client: wire,
                  reporter: const NoopErrorReporter(),
                ),
        ),
        genreCacheProvider.overrideWithValue(checks),
        statsNotifierProvider.overrideWith(StatsNotifier.new),
        statsRepositoryProvider.overrideWithValue(checks),
      ] else ...[
        if (cache != null) genreNotifierProvider.overrideWith(_Genres.new),
        statsNotifierProvider.overrideWith(stats),
      ],
      localeProvider.overrideWith(saved ? _English.new : _NoChoice.new),
      projectNotifierProvider.overrideWith(ProjectNotifier.new),
      projectRepositoryProvider.overrideWithValue(server),
      projectCacheProvider.overrideWithValue(cache ?? _NoCache()),
      inviteRepositoryProvider.overrideWithValue(server),
      syncNotifierProvider.overrideWith(
        () => _Connection(online: online, known: connectivityKnown),
      ),
      connectivityServiceProvider.overrideWithValue(_Network(wifi: true)),
      isWebPlatformProvider.overrideWithValue(web),
    ],
  );
}

class _Browser extends FakeLocal {
  final begun = [
    serverRecordingToLocal(
      serverRecording,
    ).copyWith(uploadStatus: 'web_uploading', userId: const Value('u1')),
  ];

  final _changes = StreamController<void>.broadcast();

  void finish() {
    begun.clear();
    _changes.add(null);
  }

  @override
  Future<List<LocalRecording>> getPendingWebUploads() async => List.of(begun);

  @override
  Stream<List<LocalRecording>> watchPendingWebUploads() async* {
    yield List.of(begun);
    await for (final _ in _changes.stream) {
      yield List.of(begun);
    }
  }
}

const _notFinished = 'did not finish sending';

void main() {
  testWidgets('with no saved language, Home opens without asking for it', (
    tester,
  ) async {
    await _homeWith(tester, _Server(joined: [project]), saved: false);
    await tester.pumpAndSettle();

    expect(find.byType(LocalePickerSheet), findsNothing);
  });

  group('convite', () {
    testWidgets('Home asks for the invitations when the internet returns', (
      tester,
    ) async {
      final home = await _homeWith(
        tester,
        _Server(joined: [project]),
        online: false,
      );
      expect(find.text(_asMember), findsNothing);

      (home.read(syncNotifierProvider.notifier) as _Connection).comeBack();
      await tester.pumpAndSettle();

      expect(find.text(_asMember), findsOneWidget);
    });

    testWidgets('accepting with no project makes the accepted one active', (
      tester,
    ) async {
      await _homeWith(tester, _Server(joined: []));

      await tester.tap(find.text('Accept'));
      await tester.pumpAndSettle();

      expect(find.text(_asMember), findsNothing);
      expect(find.text('Guarani · Jonas'), findsOneWidget);
    });

    testWidgets('a refused accept keeps the card and the invite pending', (
      tester,
    ) async {
      await _homeWith(tester, _Server(joined: [project], refusesAccept: true));

      await tester.tap(find.text('Accept'));
      await tester.pumpAndSettle();

      expect(find.text(_asMember).hitTestable(), findsOneWidget);
    });

    testWidgets('an older answer landing after «Accept» does not bring the '
        'card back', (tester) async {
      final server = _Server(joined: [project]);
      final home = await _homeWith(tester, server);
      final connection = home.read(syncNotifierProvider.notifier) as _Connection
        ..goOffline();
      await tester.pump();
      server.hold = Completer();
      connection.comeBack();
      await tester.pump();

      await tester.tap(find.text('Accept'));
      await tester.pumpAndSettle();
      server.hold!.complete();
      await tester.pumpAndSettle();

      expect(find.text(_asMember), findsNothing);
    });

    testWidgets('«Decline» asks nothing more and the card leaves', (
      tester,
    ) async {
      await _homeWith(tester, _Server(joined: [project]));

      await tester.tap(find.text('Decline'));
      await tester.pumpAndSettle();

      expect(find.text(_asMember), findsNothing);
      expect(find.text('Invite declined'), findsOneWidget);
    });

    testWidgets('a refused decline keeps the card and says why', (
      tester,
    ) async {
      await _homeWith(tester, _Server(joined: [project], refusesDecline: true));

      await tester.tap(find.text('Decline'));
      await tester.pumpAndSettle();

      expect(find.text(_asMember).hitTestable(), findsOneWidget);
      expect(
        find.text(
          'The server could not complete the request. Please try again.',
        ),
        findsOneWidget,
      );
    });
  });

  group('sem projeto', () {
    const notInProject = 'You are not in a project yet';

    const create = 'Create a project or ask for an invitation.';
    const ask = 'Ask whoever looks after the project to invite you.';
    const accept = 'Accept the invitation to begin.';

    for (final (who, canCreate, invited, offered, line) in [
      ('a creator', true, false, true, create),
      ('anyone else', false, false, false, ask),
      ('a creator with an invitation pending', true, true, false, accept),
      ('anyone else with an invitation pending', false, true, false, accept),
    ]) {
      testWidgets('«New Project» ${offered ? 'is' : 'is not'} offered to '
          '$who, who reads «$line»', (tester) async {
        await _homeWith(
          tester,
          _Server(joined: [], invited: invited),
          canCreate: canCreate,
        );

        expect(
          find.text('New Project'),
          offered ? findsOneWidget : findsNothing,
        );
        expect(find.text(line), findsOneWidget);
      });
    }

    testWidgets('the sentence stands alone while the genres still load', (
      tester,
    ) async {
      await _homeWith(
        tester,
        _Server(joined: [], invited: false),
        genresLoading: true,
      );

      expect(find.text(notInProject), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('the sentence waits for the server\'s empty answer', (
      tester,
    ) async {
      final home = await _homeWith(
        tester,
        _Server(joined: [], invited: false),
        online: false,
      );
      expect(find.text(notInProject), findsNothing);

      (home.read(syncNotifierProvider.notifier) as _Connection).comeBack();
      await tester.pumpAndSettle();

      expect(find.text(notInProject), findsOneWidget);
    });
  });

  group('carregando', () {
    const notLoaded = _notLoaded;

    testWidgets('nothing held and the server fails: Home says it could not '
        'load, no spinner', (tester) async {
      await _homeWith(
        tester,
        _Server(joined: [project], invited: false)..down = true,
      );

      expect(find.text(notLoaded), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('nothing held and no internet: Home says it could not load '
        'without asking the server', (tester) async {
      final server = _Server(joined: [project], invited: false);
      await _homeWith(tester, server, online: false);

      expect(find.text(notLoaded), findsOneWidget);
      expect(server.asked, 0);
    });

    testWidgets('a cold start online, before connectivity is known: never '
        'the failed card while the server is slow, then the project', (
      tester,
    ) async {
      final server = _Server(joined: [project], invited: false)
        ..slow = Completer();
      final home = await _homeWith(
        tester,
        server,
        online: false,
        connectivityKnown: false,
        settled: false,
      );
      final frames = <bool>[];
      Future<void> watch() async {
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 10));
          frames.add(find.text(notLoaded).evaluate().isNotEmpty);
        }
      }

      await watch();
      (home.read(syncNotifierProvider.notifier) as _Connection).comeBack();
      await watch();
      server.slow!.complete();
      await tester.pumpAndSettle();

      expect(frames, everyElement(isFalse));
      expect(find.text(project.name), findsOneWidget);
    });

    testWidgets('no internet and a cache still being read: neither the failed '
        'card nor the no-project sentence until the cache answers', (
      tester,
    ) async {
      final cache = _LateCache();
      await _homeWith(
        tester,
        _Server(joined: [project], invited: false)..down = true,
        online: false,
        cache: cache,
        settled: false,
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text(notLoaded), findsNothing);
      expect(find.text('You are not in a project yet'), findsNothing);

      cache.answers.complete();
      await tester.pumpAndSettle();

      expect(find.text(notLoaded), findsOneWidget);
    });

    testWidgets('«Retry» asks the server again and brings the project', (
      tester,
    ) async {
      final server = _Server(joined: [project], invited: false)..down = true;
      await _homeWith(tester, server);

      server.down = false;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text(project.name), findsOneWidget);
      expect(find.text(notLoaded), findsNothing);
    });

    testWidgets('a held project keeps its name and numbers when a check '
        'fails', (tester) async {
      await _homeWith(
        tester,
        _Server(joined: [project], invited: false)..down = true,
        cache: _Held(),
        home: const HomeState(totalDuration: 41400),
        stats: _ServerHours.new,
      );
      await tester.scrollUntilVisible(find.text('11 h 30 min'), 200);

      expect(find.text(project.name), findsOneWidget);
      expect(find.text('11 h 30 min'), findsOneWidget);
      expect(find.text(notLoaded), findsNothing);
    });
  });

  testWidgets('a check of held content keeps it, never still shapes', (
    tester,
  ) async {
    final server = _Server(joined: [project], invited: false)
      ..slow = Completer();
    await _homeWith(
      tester,
      server,
      cache: _Held(),
      home: const HomeState(totalDuration: 41400),
      stats: _ServerHours.new,
      settled: false,
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('11 h 30 min'), findsOneWidget);
    expect(find.byType(HomeStillCard), findsNothing);
    server.slow!.complete();
  });

  testWidgets('a held project waits in shapes for its stats, then shows '
      'even an empty answer', (tester) async {
    final checks = _Checks()..slowStats = Completer();
    await _homeWith(
      tester,
      _Server(joined: [project], invited: false),
      cache: _Held(),
      checks: checks,
      settled: false,
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(HomeStillCard), findsOneWidget);
    expect(find.text('Narrative'), findsNothing);

    checks.slowStats!.complete();
    await tester.pumpAndSettle();

    expect(find.byType(HomeStillCard), findsNothing);
    expect(find.text('Narrative'), findsOneWidget);
    expect(find.text('0 min'), findsWidgets);
  });

  group('hours not known', () {
    void expectNoHours(WidgetTester tester) {
      expect(find.text('Narrative'), findsOneWidget);
      expect(find.textContaining(RegExp(r'\d+ (h|min)')), findsNothing);
      expect(find.bySemanticsLabel('Narrative'), findsOneWidget);
      final bar = find.descendant(
        of: find.byType(AppShareBar),
        matching: find.byType(DecoratedBox),
      );
      expect(
        (tester.widget<DecoratedBox>(bar).decoration as BoxDecoration).color,
        AppColors.light.border,
      );
    }

    Future<void> pull(WidgetTester tester) async {
      await tester.fling(find.text(project.name), const Offset(0, 400), 1000);
      await tester.pumpAndSettle();
    }

    testWidgets('a failed load shows no figure, and a later one brings them', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final checks = _Checks()..statsDown = true;
      await _homeWith(
        tester,
        _Server(joined: [project], invited: false),
        cache: _Held(),
        checks: checks,
        home: const HomeState(
          totalDuration: 600,
          unsentSecondsByGenre: {'p': 600},
        ),
      );
      expectNoHours(tester);
      expect(find.text(_notLoaded), findsOneWidget);

      checks.statsDown = false;
      await pull(tester);

      expect(find.text(_notLoaded), findsNothing);
      expect(find.text('10 min'), findsNWidgets(2));
      expect(find.text('0 min'), findsNWidgets(_genreNames.length - 1));
      semantics.dispose();
    });

    testWidgets('no internet and no hours held: no figure', (tester) async {
      final semantics = tester.ensureSemantics();
      await _homeWith(
        tester,
        _Server(joined: [project], invited: false),
        cache: _Held(),
        checks: _Checks()
          ..cached = [
            for (final (id, name) in _genreNames) Genre(id: id, name: name),
          ],
        online: false,
        latest: _Latest()..down = true,
      );

      expectNoHours(tester);
      expect(find.text(_notLoaded), findsNothing);
      semantics.dispose();
    });

    testWidgets('hours held stay when a later load fails', (tester) async {
      final checks = _Checks()
        ..hours = const {
          'n': GenreStat(
            genreId: 'n',
            totalDurationSeconds: 7200,
            recordingCount: 1,
          ),
        };
      await _homeWith(
        tester,
        _Server(joined: [project], invited: false),
        cache: _Held(),
        checks: checks,
      );

      checks.statsDown = true;
      await pull(tester);

      expect(find.text('2 h'), findsOneWidget);
      expect(find.text(_notLoaded), findsNothing);
    });
  });

  group('blocks not read', () {
    Future<void> scrollToEnd(WidgetTester tester) =>
        tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));

    testWidgets('the latest recordings fail and none is on the device: the '
        'piece shows once', (tester) async {
      await _homeWith(
        tester,
        _Server(joined: [project], invited: false),
        cache: _Held(),
        checks: _Checks(),
        latest: _Latest()..down = true,
      );

      expect(find.text(_notLoaded), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('both reads fail: still one piece, and Retry brings the '
        'figures, the rows and «To do»', (tester) async {
      final checks = _Checks()
        ..statsDown = true
        ..hours = const {
          'n': GenreStat(
            genreId: 'n',
            totalDurationSeconds: 7200,
            recordingCount: 1,
          ),
        };
      final latest = _Latest()..down = true;
      await _homeWith(
        tester,
        _Server(joined: [project], invited: false),
        cache: _Held(),
        checks: checks,
        latest: latest,
        home: null,
        web: true,
      );
      expect(find.text(_notLoaded), findsOneWidget);
      expect(find.text('To do'), findsNothing);

      checks.statsDown = false;
      latest.down = false;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.text('To do'), findsOneWidget);
      expect(find.text('without a complete record'), findsOneWidget);
      await scrollToEnd(tester);
      await tester.pumpAndSettle();

      expect(find.text(_notLoaded), findsNothing);
      expect(find.text('2 h'), findsNWidgets(2));
      expect(find.text(serverRecording.title!), findsOneWidget);
    });

    testWidgets('rows shown and a refresh the server fails: the rows stay, '
        'no piece', (tester) async {
      final latest = _Latest();
      await _homeWith(
        tester,
        _Server(joined: [project], invited: false),
        cache: _Held(),
        checks: _Checks(),
        latest: latest,
      );
      await scrollToEnd(tester);
      await tester.pumpAndSettle();
      expect(find.text(serverRecording.title!), findsOneWidget);

      latest.down = true;
      await tester.fling(find.text(project.name), const Offset(0, 400), 1000);
      await tester.pumpAndSettle();
      await scrollToEnd(tester);
      await tester.pumpAndSettle();

      expect(find.text(serverRecording.title!), findsOneWidget);
      expect(find.text(_notLoaded), findsNothing);
    });

    testWidgets('a failure shown, then the connection drops: the piece '
        'leaves', (tester) async {
      final home = await _homeWith(
        tester,
        _Server(joined: [project], invited: false),
        cache: _Held(),
        checks: _Checks()..statsDown = true,
      );
      expect(find.text(_notLoaded), findsOneWidget);

      (home.read(syncNotifierProvider.notifier) as _Connection).goOffline();
      await tester.pumpAndSettle();

      expect(find.text(_notLoaded), findsNothing);
    });

    testWidgets('a project with no recordings whose reads answered: no '
        'piece', (tester) async {
      await _homeWith(
        tester,
        _Server(joined: [project], invited: false),
        cache: _Held(),
        checks: _Checks(),
        latest: _Latest()..none = true,
      );

      expect(find.text(_notLoaded), findsNothing);
    });

    testWidgets('on a wide window the piece sits under the cards\' row', (
      tester,
    ) async {
      await _homeWith(
        tester,
        _Server(joined: [project], invited: false),
        cache: _Held(),
        checks: _Checks()..statsDown = true,
        size: const Size(1280, 900),
      );

      expect(find.text(_notLoaded), findsOneWidget);
      expect(
        tester.getTopLeft(find.text(_notLoaded)).dy,
        greaterThan(tester.getBottomLeft(find.byType(GenresHoursCard)).dy),
      );
    });
  });

  group('puxar', () {
    Future<_Checks> pulledHome(WidgetTester tester, {_Wire? wire}) async {
      final checks = _Checks();
      await _homeWith(
        tester,
        _Server(joined: [project], invited: false),
        cache: _Held(),
        checks: checks,
        wire: wire,
      );
      expect(find.text('Narrative'), findsOneWidget);
      return checks;
    }

    Future<void> pull(WidgetTester tester) async {
      await tester.fling(find.text(project.name), const Offset(0, 400), 1000);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    testWidgets('a pull keeps the genres card, even with no hours yet, while '
        'it checks', (tester) async {
      final checks = await pulledHome(tester)
        ..slowGenres = Completer()
        ..slowStats = Completer();
      final shown = <bool>[];
      void look() => shown.add(
        find.text('Narrative').evaluate().isNotEmpty &&
            find.byType(HomeStillCard).evaluate().isEmpty,
      );

      await pull(tester);
      look();
      checks.slowGenres!.complete();
      await tester.pump(const Duration(milliseconds: 300));
      look();
      checks.slowStats!.complete();
      await tester.pumpAndSettle();

      expect(shown, [true, true]);
    });

    testWidgets('a failed pull keeps the genres card and the line stops', (
      tester,
    ) async {
      (await pulledHome(tester)).down = true;

      await pull(tester);
      await tester.pumpAndSettle();

      expect(find.text('Narrative'), findsOneWidget);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    for (final (name, failure) in [
      ('is refused', http.ClientException('Connection refused')),
      ('fails the TLS handshake', const HandshakeException('wrong clock')),
    ]) {
      testWidgets('a pull that $name stops the line', (tester) async {
        final wire = _Wire();
        await pulledHome(tester, wire: wire);
        wire.failure = failure;

        await pull(tester);
        await tester.pumpAndSettle();

        expect(find.text('Narrative'), findsOneWidget);
        expect(tester.binding.hasScheduledFrame, isFalse);
      });
    }
  });

  group('internet line', () {
    for (final (name, sync, wifi, saying) in [
      ('offline, nothing waiting', const SyncState(), false, _offline),
      (
        'offline, 3 waiting',
        const SyncState(pendingUploadCount: 3),
        false,
        '3 waiting for internet',
      ),
      (
        'online off Wi-Fi, 3 waiting for Wi-Fi only',
        const SyncState(isOnline: true, pendingUploadCount: 3),
        false,
        _waitingWifi,
      ),
      ('held for Wi-Fi, Wi-Fi unknown', _heldForWifi, null, _waitingWifi),
      ('held for Wi-Fi, now on Wi-Fi', _heldForWifi, true, null),
      (
        'online on Wi-Fi, 3 waiting',
        const SyncState(isOnline: true, pendingUploadCount: 3),
        true,
        null,
      ),
      ('online, nothing waiting', const SyncState(isOnline: true), false, null),
    ]) {
      testWidgets('$name: ${saying ?? 'no line'}', (tester) async {
        await pumpApp(
          tester,
          at: '/home',
          overrides: [
            homeNotifierProvider.overrideWith(_Home.new),
            statsNotifierProvider.overrideWith(_NoStats.new),
            syncNotifierProvider.overrideWith(() => _SyncAt(sync)),
            connectivityServiceProvider.overrideWithValue(_Network(wifi: wifi)),
          ],
        );

        final line = find.descendant(
          of: find.byType(InternetLine),
          matching: find.byType(Text),
        );
        expect(
          saying == null ? line : find.text(saying),
          saying == null ? findsNothing : findsOneWidget,
        );
        expect(find.byType(StatusBanner), findsNothing);
      });
    }

    testWidgets('under «Falta fazer», 2 px below it', (tester) async {
      await pumpApp(
        tester,
        at: '/home',
        overrides: [
          homeNotifierProvider.overrideWith(
            () => _Home(const HomeState(incompleteCount: 1)),
          ),
          syncNotifierProvider.overrideWith(() => _SyncAt(const SyncState())),
          connectivityServiceProvider.overrideWithValue(_Network(wifi: false)),
        ],
      );

      expect(find.text(_offline), findsOneWidget);
      expect(
        tester.getTopLeft(find.byType(QuietLine)).dy -
            tester.getBottomLeft(find.byType(FaltaFazer)).dy,
        2,
      );
    });
  });

  testWidgets('«Gêneros» totals Home\'s hours, rows show the server\'s, and '
      'a row opens nothing', (tester) async {
    await pumpApp(
      tester,
      at: '/home',
      overrides: [
        homeNotifierProvider.overrideWith(
          () => _Home(const HomeState(totalDuration: 41400)),
        ),
        genreNotifierProvider.overrideWith(_Genres.new),
        statsNotifierProvider.overrideWith(_ServerHours.new),
        localeProvider.overrideWith(_English.new),
        connectivityServiceProvider.overrideWithValue(_Network(wifi: true)),
      ],
    );
    await tester.scrollUntilVisible(find.text('50 min'), 200);

    expect(find.text('11 h 30 min'), findsOneWidget);
    for (final hours in ['5 h 10 min', '2 h', '3 h 10 min', '50 min']) {
      expect(find.text(hours), findsOneWidget);
    }
    await tester.tap(find.text('2 h'));
    await tester.pumpAndSettle();
    expect(
      Navigator.of(tester.element(find.byType(Scaffold).first)).canPop(),
      isFalse,
    );
  });

  testWidgets('scrolled to its end, nothing of Home is drawn in the status '
      'bar\'s band', (tester) async {
    addTearDown(tester.view.resetPadding);
    addTearDown(tester.view.resetViewPadding);
    await pumpApp(
      tester,
      at: '/home',
      overrides: [
        homeNotifierProvider.overrideWith(
          () => _Home(const HomeState(totalDuration: 41400)),
        ),
        genreNotifierProvider.overrideWith(_Genres.new),
        statsNotifierProvider.overrideWith(_ServerHours.new),
        localeProvider.overrideWith(_English.new),
        connectivityServiceProvider.overrideWithValue(_Network(wifi: true)),
      ],
    );
    tester.view.padding = const FakeViewPadding(top: 72);
    tester.view.viewPadding = const FakeViewPadding(top: 72);
    await tester.pumpAndSettle();
    final restingTop = tester.getTopLeft(find.text(project.name)).dy;
    await tester.fling(find.text('50 min'), const Offset(0, -800), 3000);
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(find.byType(CustomScrollView)).dy, 24);
    await tester.fling(find.text('50 min'), const Offset(0, 1600), 3000);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 3));
    expect(tester.getTopLeft(find.text(project.name)).dy, restingTop);
  });

  group('web', () {
    testWidgets('on a wide window «Falta fazer» shows the browser\'s rows '
        'before the numbers answer, and after they fail', (tester) async {
      final checks = _Checks()..slowStats = Completer();
      await _homeWith(
        tester,
        _Server(joined: [project], invited: false),
        cache: _Held(),
        checks: checks,
        home: const HomeState(notFinishedCount: 1),
        settled: false,
        web: true,
      );
      tester.view.physicalSize = const Size(1280, 900) * 3;
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text(_notFinished), findsOneWidget);

      checks.down = true;
      checks.slowStats!.complete();
      await tester.pumpAndSettle();

      expect(find.text(_notFinished), findsOneWidget);
    });

    Future<void> wideHome(WidgetTester tester, double width) => _homeWith(
      tester,
      _Server(joined: [project], invited: false),
      home: const HomeState(notFinishedCount: 1),
      web: true,
      size: Size(width, 900),
    );

    double cardsSpan(WidgetTester tester) =>
        tester.getTopRight(find.byType(GenresHoursCard)).dx -
        tester.getTopLeft(find.byType(FaltaFazer)).dx;

    testWidgets(
      'at 1280 px the cards span what the page beside the menu gives, 992 px',
      (tester) async {
        await wideHome(tester, 1280);
        await tester.pumpAndSettle();

        expect(cardsSpan(tester), 992);
      },
    );

    testWidgets('at 1920 px the cards span 1100 px, centred beside the menu', (
      tester,
    ) async {
      await wideHome(tester, 1920);
      await tester.pumpAndSettle();

      expect(cardsSpan(tester), 1100);
      final left = tester.getTopLeft(find.byType(FaltaFazer)).dx - 248 - 28;
      final right =
          1920 - tester.getTopRight(find.byType(GenresHoursCard)).dx - 12;
      expect(left, right);
    });

    testWidgets('«Falta fazer» with one line is not as tall as «Gêneros»', (
      tester,
    ) async {
      await wideHome(tester, 1280);
      await tester.pumpAndSettle();

      expect(
        tester.getSize(find.byType(FaltaFazer)).height,
        lessThan(tester.getSize(find.byType(GenresHoursCard)).height),
      );
    });

    testWidgets('on a short wide window «Switch Project» keeps its title '
        'while only the projects scroll', (tester) async {
      await _homeWith(
        tester,
        _Server(
          joined: [
            for (var i = 0; i < 12; i++)
              Project(id: 'p$i', name: 'Project $i', languageId: 'l1'),
          ],
          invited: false,
        ),
        web: true,
      );
      tester.view.physicalSize = const Size(1280, 420) * 3;
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel(RegExp('Switch project')).first);
      await tester.pumpAndSettle();
      final title = find.text('Switch Project');
      final top = tester.getTopLeft(title).dy;

      await tester.dragFrom(tester.getCenter(title), const Offset(0, -150));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(tester.getTopLeft(title).dy, top);
    });

    testWidgets('Home shown again reads the count again', (tester) async {
      final browser = _Browser();
      final app = await pumpApp(
        tester,
        at: '/home',
        overrides: [
          isWebPlatformProvider.overrideWithValue(true),
          localRecordingRepositoryProvider.overrideWithValue(browser),
          projectStatsProvider.overrideWith(
            (ref, _) async => const ProjectStats(),
          ),
        ],
      );
      expect(find.text(_notFinished), findsOneWidget);

      browser.finish();
      app.read(routerProvider).go('/recordings');
      await settle(tester);
      app.read(routerProvider).go('/home');
      await settle(tester);

      expect(find.text(_notFinished), findsNothing);
    });
  });
}
