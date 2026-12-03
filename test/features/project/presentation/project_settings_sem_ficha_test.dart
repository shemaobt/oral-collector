import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/auth/auth_state.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/observability/error_reporter.dart';
import 'package:oral_collector/core/router/app_router.dart';
import 'package:oral_collector/core/router/navigation.dart';
import 'package:oral_collector/core/theme/app_colors.dart';
import 'package:oral_collector/core/theme/app_motion.dart';
import 'package:oral_collector/features/auth/data/providers/role_provider.dart';
import 'package:oral_collector/features/auth/domain/entities/user.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_notifier.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_state.dart';
import 'package:oral_collector/features/home/presentation/notifiers/home_notifier.dart';
import 'package:oral_collector/features/home/presentation/notifiers/home_state.dart';
import 'package:oral_collector/features/project/data/providers.dart';
import 'package:oral_collector/features/project/domain/entities/language.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/project/domain/entities/project_stats.dart';
import 'package:oral_collector/features/project/domain/repositories/project_repository.dart';
import 'package:oral_collector/features/project/presentation/notifiers/member_notifier.dart';
import 'package:oral_collector/features/project/presentation/notifiers/member_state.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_notifier.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_state.dart';
import 'package:oral_collector/features/project/presentation/project_settings_screen.dart';
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/data/repositories/local_recording_repository.dart';
import 'package:oral_collector/features/recording/domain/entities/recording_filter.dart';
import 'package:oral_collector/features/recording/domain/entities/server_recording.dart';
import 'package:oral_collector/features/recording/domain/repositories/recording_api_repository.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_state.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recordings_list_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recordings_list_state.dart';
import 'package:oral_collector/features/recording/presentation/recordings_list_screen.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/l10n/app_localizations_en.dart';
import 'package:oral_collector/shared/utils/error_helpers.dart';

import '../../../support/notice_fill.dart';
import '../../../support/text_scale.dart';

final _l10n = AppLocalizationsEn();

const _thisProject = Project(
  id: 'p1',
  name: 'Kwanga stories',
  languageId: 'l1',
);
const _otherProject = Project(id: 'p2', name: 'Elsewhere', languageId: 'l1');

const _stats = ProjectStats(
  totalRecordings: 12,
  recordingsWithReviewFlags: 3,
  reviewFlagCounts: {'missing_classification': 3, 'missing_storyteller': 2},
);

/// Records what the fake notifiers were asked to do. Kept out of the notifiers
/// themselves: a public field on a Notifier trips `avoid_public_notifier_properties`.
final _setActiveCalls = <String>[];
final _fetches = <(String, bool)>[];

class _QuietHome extends HomeNotifier {
  @override
  HomeState build() => const HomeState();

  @override
  Future<void> refreshAll() async {}
}

class _Recording extends RecordingSessionNotifier {
  @override
  RecordingState build() => const RecordingState(isRecording: true);
}

class _FakeProjectRepository implements ProjectRepository {
  @override
  Future<Project> getProject(String id) async => _thisProject;

  @override
  Future<ProjectStats> getProjectStats(String projectId) async => _stats;

  @override
  Future<List<Language>> listLanguages() async => const [];

  @override
  Future<List<Project>> listProjects() async => const [
    _thisProject,
    _otherProject,
  ];

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not expected in test');
}

class _FakeProjectNotifier extends ProjectNotifier {
  _FakeProjectNotifier(this._initial, this._error);

  final ProjectState _initial;

  final Object? _error;

  @override
  ProjectState build() => _initial;

  @override
  Future<void> setActiveProject(Project project) async {
    _setActiveCalls.add(project.id);
    final error = _error;
    if (error != null) throw error;
    state = state.copyWith(activeProject: project);
  }
}

class _RecordingReporter implements ErrorReporter {
  final List<Object> reported = [];
  final List<StackTrace?> stacks = [];

  @override
  void reportError(
    Object error,
    StackTrace? stackTrace, {
    Map<String, String>? tags,
    Map<String, Object?>? context,
    ErrorLevel level = ErrorLevel.error,
  }) {
    reported.add(error);
    stacks.add(stackTrace);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {}
}

class _FakeRoleNotifier extends RoleNotifier {
  @override
  RoleState build() => const RoleState();

  @override
  bool canManageProject(String projectId) => true;

  @override
  Future<void> fetchRoleForProject(String projectId) async {}
}

class _FakeMemberNotifier extends MemberNotifier {
  @override
  MemberState build() => const MemberState();

  @override
  Future<void> fetchMembers(String projectId) async {}
}

class _FakeSyncNotifier extends SyncNotifier {
  @override
  SyncState build() => const SyncState(isOnline: true);

  @override
  Future<void> processQueue() async {}
}

class _FakeGenreNotifier extends GenreNotifier {
  @override
  GenreState build() => const GenreState();

  @override
  Future<void> fetchGenres() async {}
}

class _FakeAuthNotifier extends AuthNotifier {
  @override
  AuthState build() => const AuthState(
    currentUser: User(id: 'u1', email: 'a@b.c', isPlatformAdmin: false),
  );
}

class _FakeRecordingApi implements RecordingApiRepository {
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
    _fetches.add((projectId, anyReviewFlag));
    return const [];
  }

  @override
  Future<int> countRecordings(
    String projectId, {
    bool anyReviewFlag = false,
    RecordingFilter filter = noRecordingFilter,
    String search = '',
  }) async => 0;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not expected in test');
}

class _FakeLocalRepository implements LocalRecordingRepository {
  @override
  Future<List<LocalRecording>> getAllRecordings(String projectId) async =>
      const [];

  @override
  Future<List<LocalRecording>> getPendingWebUploads() async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not expected in test');
}

Future<ProviderContainer> pumpSettings(
  WidgetTester tester, {
  required Project? activeProject,
  Object? setActiveError,
  ErrorReporter? reporter,
  bool web = false,
  bool recording = false,
}) async {
  tester.view.physicalSize = kPhoneSize * 3.0;
  tester.view.devicePixelRatio = 3.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  final container = ProviderContainer(
    overrides: [
      authNotifierProvider.overrideWith(_FakeAuthNotifier.new),
      syncNotifierProvider.overrideWith(_FakeSyncNotifier.new),
      genreNotifierProvider.overrideWith(_FakeGenreNotifier.new),
      projectRepositoryProvider.overrideWithValue(_FakeProjectRepository()),
      projectNotifierProvider.overrideWith(
        () => _FakeProjectNotifier(
          ProjectState(
            projects: const [_thisProject, _otherProject],
            activeProject: activeProject,
          ),
          setActiveError,
        ),
      ),
      if (reporter != null) errorReporterProvider.overrideWithValue(reporter),
      roleNotifierProvider.overrideWith(_FakeRoleNotifier.new),
      memberNotifierProvider.overrideWith(_FakeMemberNotifier.new),
      homeNotifierProvider.overrideWith(_QuietHome.new),
      isWebPlatformProvider.overrideWithValue(web),
      if (recording)
        recordingSessionNotifierProvider.overrideWith(_Recording.new),
      recordingApiRepositoryProvider.overrideWithValue(_FakeRecordingApi()),
      localRecordingRepositoryProvider.overrideWithValue(
        _FakeLocalRepository(),
      ),
    ],
  );
  addTearDown(container.dispose);

  final router = container.read(routerProvider);
  router.go(web ? '/project/p1/settings' : '/recordings');

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        routerConfig: router,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
      ),
    ),
  );
  await _settle(tester);
  if (!web) {
    unawaited(router.push<void>('/project/p1/settings'));
    await _settle(tester);
  }
  _fetches.clear();
  return container;
}

String _location(WidgetTester tester) => GoRouterState.of(
  tester.element(find.byType(RecordingsListScreen)),
).uri.toString();

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Finder _semFicha() => find.text(_l10n.projectPage_incomplete);

void main() {
  setUp(() {
    _setActiveCalls.clear();
    _fetches.clear();
  });

  testWidgets('a tap on «sem ficha» of a project that is not the active one '
      'switches to it, then opens «Falta algo»', (tester) async {
    final container = await pumpSettings(tester, activeProject: _otherProject);

    await tester.tap(_semFicha());
    await _settle(tester);

    expect(_setActiveCalls, ['p1']);
    expect(container.read(projectNotifierProvider).activeProject?.id, 'p1');
    expect(_location(tester), '/recordings?view=missing');
    expect(find.byType(ProjectSettingsScreen), findsNothing);
    expect(_fetches.every((fetch) => fetch.$1 == 'p1'), isTrue);
    expect(_fetches.last, ('p1', true));
    expect(
      container.read(recordingsListNotifierProvider).view,
      RecordingsView.missing,
    );
  });

  testWidgets('a switch that fails stops there: the page stays, nothing is '
      'narrowed, the error is reported once and the notice says it', (
    tester,
  ) async {
    final reporter = _RecordingReporter();
    final error = Exception('prefs unavailable');
    final container = await pumpSettings(
      tester,
      activeProject: _otherProject,
      setActiveError: error,
      reporter: reporter,
    );

    await tester.tap(_semFicha());
    await _settle(tester);

    expect(find.byType(ProjectSettingsScreen), findsOneWidget);
    expect(
      container.read(recordingsListNotifierProvider).view,
      RecordingsView.all,
    );
    expect(
      noticeFill(tester, friendlyErrorFor(error, _l10n)),
      AppColors.light.error,
    );
    expect(reporter.reported, [same(error)]);
    expect(reporter.stacks.single, isNotNull);
  });

  testWidgets('the page of the active project opens «Falta algo» and asks no '
      'switch', (tester) async {
    final container = await pumpSettings(tester, activeProject: _thisProject);

    await tester.tap(_semFicha());
    await _settle(tester);

    expect(_setActiveCalls, isEmpty);
    expect(find.byType(RecordingsListScreen), findsOneWidget);
    expect(
      container.read(recordingsListNotifierProvider).view,
      RecordingsView.missing,
    );
  });

  testWidgets('the door opens «Falta algo» for the whole project, whatever '
      'was narrowed before', (tester) async {
    final container = await pumpSettings(tester, activeProject: _thisProject);
    final list = container.read(recordingsListNotifierProvider.notifier);
    await list.setStorytellerFilter('st-of-p2');
    list.setSearchQuery('abc');

    await tester.tap(_semFicha());
    await _settle(tester);

    final state = container.read(recordingsListNotifierProvider);
    expect(state.view, RecordingsView.missing);
    expect(state.filter, noRecordingFilter);
    expect(state.searchQuery, isEmpty);
  });

  testWidgets('a second tap on the web opens «Falta algo» again, not «Tudo»', (
    tester,
  ) async {
    final container = await pumpSettings(
      tester,
      activeProject: _thisProject,
      web: true,
    );
    await tester.tap(_semFicha());
    await _settle(tester);
    await container
        .read(recordingsListNotifierProvider.notifier)
        .setView(RecordingsView.all);
    container.read(routerProvider).go('/project/p1/settings');
    await _settle(tester);

    await tester.tap(_semFicha());
    await _settle(tester);

    expect(
      container.read(recordingsListNotifierProvider).view,
      RecordingsView.missing,
    );
  });

  testWidgets('a recording in progress keeps the project it started in', (
    tester,
  ) async {
    final container = await pumpSettings(
      tester,
      activeProject: _otherProject,
      recording: true,
    );

    await tester.tap(_semFicha());
    await _settle(tester);

    expect(_setActiveCalls, isEmpty);
    expect(container.read(projectNotifierProvider).activeProject?.id, 'p2');
    expect(find.byType(ProjectSettingsScreen), findsOneWidget);
    expect(find.text(_l10n.recording_finishFirst), findsOneWidget);
  });

  testWidgets('a second refused tap while recording updates the one notice, '
      'it does not queue another', (tester) async {
    await pumpSettings(tester, activeProject: _otherProject, recording: true);

    await tester.tap(_semFicha());
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(_semFicha());
    await tester.pumpAndSettle(const Duration(milliseconds: 10));
    await tester.pump(MotionScale.noticeStayAction);
    await tester.pumpAndSettle();

    expect(find.text(_l10n.recording_finishFirst), findsNothing);
  });

  testWidgets('the system back from «Falta algo» returns to the project page, '
      'still the active project', (tester) async {
    final container = await pumpSettings(tester, activeProject: _otherProject);
    await tester.tap(_semFicha());
    await _settle(tester);

    await tester.binding.handlePopRoute();
    await _settle(tester);

    expect(find.byType(ProjectSettingsScreen), findsOneWidget);
    expect(find.byType(RecordingsListScreen), findsNothing);
    expect(container.read(projectNotifierProvider).activeProject?.id, 'p1');
  });

  testWidgets('leaving «Falta algo» by a tab forgets the project page', (
    tester,
  ) async {
    final container = await pumpSettings(tester, activeProject: _thisProject);
    await tester.tap(_semFicha());
    await _settle(tester);

    container.read(routerProvider).go('/home');
    await _settle(tester);

    expect(container.read(recordingsBackToProvider), isNull);
  });

  group('the address of «Falta algo»', () {
    for (final address in [
      '/recordings?view=missing',
      '/recordings?reviewFlag=missing_storyteller',
    ]) {
      testWidgets('$address opens the list in «Falta algo»', (tester) async {
        final container = await pumpSettings(
          tester,
          activeProject: _thisProject,
        );

        container.read(routerProvider).go(address);
        await _settle(tester);

        expect(
          container.read(recordingsListNotifierProvider).view,
          RecordingsView.missing,
        );
      });
    }

    testWidgets('no view opens the list in «Tudo»', (tester) async {
      final container = await pumpSettings(tester, activeProject: _thisProject);

      container.read(routerProvider).go('/recordings');
      await _settle(tester);

      expect(
        container.read(recordingsListNotifierProvider).view,
        RecordingsView.all,
      );
    });
  });
}
