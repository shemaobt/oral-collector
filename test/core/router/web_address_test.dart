import 'dart:async';

import 'package:cross_file/cross_file.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lucide_icons/lucide_icons.dart';
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/auth/auth_state.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/router/app_router.dart';
import 'package:oral_collector/core/theme/app_motion.dart';
import 'package:oral_collector/features/admin/presentation/admin_dashboard_screen.dart';
import 'package:oral_collector/features/auth/domain/entities/user.dart';
import 'package:oral_collector/features/project/data/providers.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/project/domain/entities/project_stats.dart';
import 'package:oral_collector/features/project/domain/repositories/project_repository.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_notifier.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_state.dart';
import 'package:oral_collector/features/project/presentation/project_settings_screen.dart';
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/domain/entities/recording_filter.dart';
import 'package:oral_collector/features/recording/domain/entities/server_recording.dart';
import 'package:oral_collector/features/recording/presentation/file_import_screen.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_state.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recordings_list_notifier.dart';
import 'package:oral_collector/features/recording/presentation/recording_detail_screen.dart';
import 'package:oral_collector/features/recording/presentation/recordings_list_screen.dart';
import 'package:oral_collector/features/recording/presentation/trim_editor_screen.dart';
import 'package:oral_collector/features/recording/presentation/widgets/import_drop_zone.dart';
import 'package:oral_collector/features/recording/presentation/widgets/recording_row.dart';
import 'package:oral_collector/features/recording/presentation/widgets/recording_step.dart';
import 'package:oral_collector/features/storyteller/domain/entities/storyteller.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/project_storytellers_notifier.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/project_storytellers_state.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/recent_storytellers.dart';
import 'package:oral_collector/features/storyteller/presentation/storyteller_form_screen.dart';
import 'package:oral_collector/features/storyteller/presentation/widgets/storyteller_picker.dart';

import 'package:oral_collector/shared/widgets/app_field.dart';
import 'package:oral_collector/shared/widgets/app_sheet.dart';
import 'package:oral_collector/shared/widgets/app_shell/floating_nav_bar.dart';
import 'package:oral_collector/shared/widgets/app_shell/web_sidebar.dart';
import 'package:oral_collector/shared/widgets/app_tick.dart';
import 'package:oral_collector/shared/widgets/brush_sign.dart';
import 'package:oral_collector/shared/widgets/brush_signs.dart';
import 'package:oral_collector/shared/widgets/pressable.dart';
import 'package:oral_collector/shared/widgets/round_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/router_app.dart';
import '../../support/system_back.dart';

class _WebLocal extends FakeLocal {
  @override
  Future<List<LocalRecording>> getPendingWebUploads() async => const [];

  @override
  Future<List<LocalRecording>> getAllLocalRecordings() async => const [];

  @override
  Future<({int count, double durationSeconds})> getLocalOnlyStats(
    String _,
    String _,
  ) async => (count: 0, durationSeconds: 0.0);

  @override
  Future<({int count, double durationSeconds})> getLocalUnclassifiedStats(
    String _,
    String _,
  ) async => (count: 0, durationSeconds: 0.0);
}

class _AskedApi extends FakeApi {
  final asked = <RecordingFilter>[];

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
    asked.add(filter);
    return [serverRecording];
  }
}

class _LoadedProject implements ProjectRepository {
  @override
  Future<Project> getProject(String id) async => const Project(
    id: 'p1',
    name: 'Project',
    languageId: 'l1',
    languageName: 'English',
    languageCode: 'en',
  );

  @override
  Future<ProjectStats> getProjectStats(String projectId) async =>
      const ProjectStats();

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not expected');
}

class _NoProject extends FakeProjectNotifier {
  @override
  ProjectState build() => const ProjectState(projects: <Project>[]);
}

class _Api extends FakeApi {
  bool deleted = false;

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
  }) async => deleted ? [] : [serverRecording];
}

String addressOf(ProviderContainer c) =>
    c.read(routerProvider).routerDelegate.currentConfiguration.uri.toString();

Future<ProviderContainer> _pumpWeb(
  WidgetTester tester, {
  required String at,
  List<Override> overrides = const [],
  bool settled = true,
}) => pumpApp(
  tester,
  at: at,
  settled: settled,
  overrides: [
    isWebPlatformProvider.overrideWithValue(true),
    localRecordingRepositoryProvider.overrideWithValue(_WebLocal()),
    ...overrides,
  ],
);

Storyteller _storyteller(String id, String name) => Storyteller(
  id: id,
  projectId: 'p1',
  name: name,
  sex: StorytellerSex.female,
  externalAcceptanceConfirmed: true,
  createdByUserId: 'u1',
  createdAt: DateTime(2026, 1, 1),
);

class _Server extends ProjectStorytellersNotifier {
  final _stored = [_storyteller('s1', 'Ana Mbala')];

  @override
  Future<void> fetch(String projectId) async =>
      state = ProjectStorytellersState(
        projectId: projectId,
        storytellers: [..._stored],
      );

  @override
  Future<Storyteller?> create({
    required String projectId,
    required String name,
    required StorytellerSex sex,
    int? age,
    String? location,
    String? dialect,
    required bool externalAcceptanceConfirmed,
  }) async {
    _stored.add(_storyteller('new', name));
    return null;
  }

  @override
  Future<Storyteller?> update(
    String id, {
    String? name,
    StorytellerSex? sex,
    int? age,
    String? location,
    String? dialect,
  }) async => null;
}

class _Admin extends FakeAuthNotifier {
  @override
  AuthState build() => const AuthState(
    currentUser: User(id: 'u1', email: 'a@b.c', isPlatformAdmin: true),
  );
}

final _asAdmin = authNotifierProvider.overrideWith(_Admin.new);

const _recording = RecordingState(isRecording: true);

class _Recording extends RecordingSessionNotifier {
  _Recording([this._initial = _recording]);

  final RecordingState _initial;

  @override
  RecordingState build() => _initial;

  void start() => state = _recording;
}

const _finishFirst = "You're recording. Finish first.";

void main() {
  testWidgets('opening a recording from the list sets its address', (
    tester,
  ) async {
    final app = await _pumpWeb(tester, at: '/recordings');

    await tester.tap(find.byType(RecordingRow));
    await settle(tester);

    expect(addressOf(app), '/recording/r1');
    expect(find.byType(RecordingDetailScreen), findsOneWidget);
  });

  testWidgets('the app built at a recording shows it, without the list', (
    tester,
  ) async {
    await _pumpWeb(tester, at: '/recording/r1');

    expect(find.byType(RecordingDetailScreen), findsOneWidget);
    expect(find.byType(RecordingsListScreen), findsNothing);
  });

  for (final from in ['/recordings?storytellerId=s1', '/recordings']) {
    testWidgets('/recordings?storytellerId=s1, starting at $from, narrows the '
        'list and the question to that storyteller', (tester) async {
      final api = _AskedApi();
      final app = await _pumpWeb(
        tester,
        at: from,
        overrides: [recordingApiRepositoryProvider.overrideWithValue(api)],
      );

      app.read(routerProvider).go('/recordings?storytellerId=s1');
      await settle(tester);

      expect(
        app.read(recordingsListNotifierProvider).filter.storytellerId,
        's1',
      );
      expect(api.asked.last.storytellerId, 's1');
    });
  }

  testWidgets('back from a recording shows the list without what was deleted', (
    tester,
  ) async {
    final api = _Api();
    final app = await _pumpWeb(
      tester,
      at: '/recordings',
      overrides: [recordingApiRepositoryProvider.overrideWithValue(api)],
    );
    await tester.tap(find.byType(RecordingRow));
    await settle(tester);

    api.deleted = true;
    await tester.tap(find.byType(BackButton));
    await settle(tester);

    expect(addressOf(app), '/recordings');
    expect(find.byType(RecordingRow), findsNothing);
  });

  testWidgets('Recordings returns to the open recording after a visit to Home, '
      'and its own tab goes back to the list', (tester) async {
    SharedPreferences.setMockInitialValues({'app_locale': 'en'});
    final app = await _pumpWeb(tester, at: '/recording/r1');
    Future<void> tapTab(Sign sign) async {
      await tester.tap(
        find.descendant(
          of: find.byType(FloatingNavBar),
          matching: find.byWidgetPredicate(
            (widget) => widget is BrushSign && widget.sign == sign,
          ),
        ),
      );
      await settle(tester);
    }

    await tapTab(Sign.home);
    await tapTab(Sign.layers);
    expect(addressOf(app), '/recording/r1');

    await tapTab(Sign.layers);
    expect(addressOf(app), '/recordings');
  });

  testWidgets('back from the editor returns to its recording', (tester) async {
    final app = await _pumpWeb(tester, at: '/recording/r1/trim');
    expect(find.byType(TrimEditorScreen), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Back'));
    await settle(tester);

    expect(addressOf(app), '/recording/r1');
    expect(find.byType(RecordingDetailScreen), findsOneWidget);
  });

  for (final recording in [true, false]) {
    final session = recording ? _recording : const RecordingState();
    final how = recording ? 'while recording' : 'with no session';

    for (final (from, to, opened) in [
      ('/recordings', '/import-file', FileImportScreen),
      ('/recording/r1', '/recording/r1/trim', TrimEditorScreen),
    ]) {
      testWidgets('$how, $to from $from', (tester) async {
        final app = await _pumpWeb(
          tester,
          at: from,
          overrides: [
            recordingSessionNotifierProvider.overrideWith(
              () => _Recording(session),
            ),
          ],
        );

        app.read(routerProvider).go(to);
        await tester.pump();
        await tester.pump();
        expect(find.byType(opened), recording ? findsNothing : findsOneWidget);
        await settle(tester);

        if (recording) expect(addressOf(app), from);
        expect(
          find.text(_finishFirst),
          recording ? findsOneWidget : findsNothing,
        );
      });
    }

    testWidgets('$how, a file dropped on the empty list', (tester) async {
      final app = await _pumpWeb(
        tester,
        at: '/recordings',
        overrides: [
          recordingSessionNotifierProvider.overrideWith(
            () => _Recording(session),
          ),
          recordingApiRepositoryProvider.overrideWithValue(
            _Api()..deleted = true,
          ),
        ],
      );

      tester.widget<ImportDropZone>(find.byType(ImportDropZone)).onFilesDropped(
        [XFile('/story.m4a')],
      );
      await tester.pump();
      await tester.pump();
      expect(
        find.byType(FileImportScreen),
        recording ? findsNothing : findsOneWidget,
      );
      if (!recording) return;
      await settle(tester);

      expect(addressOf(app), '/recordings');
      expect(
        find.byType(RecordingsListScreen, skipOffstage: false),
        findsOneWidget,
      );
      expect(find.text(_finishFirst), findsOneWidget);
    });
  }

  testWidgets('while recording, /import-file from Home lands on Recordings', (
    tester,
  ) async {
    final app = await _pumpWeb(
      tester,
      at: '/home',
      overrides: [
        recordingSessionNotifierProvider.overrideWith(_Recording.new),
      ],
    );

    app.read(routerProvider).go('/import-file');
    await settle(tester);

    expect(addressOf(app), '/recordings');
    expect(find.byType(FileImportScreen), findsNothing);
    expect(find.text(_finishFirst), findsOneWidget);
  });

  testWidgets('a cut left open on Recordings: during a recording the tab opens '
      'its recording', (tester) async {
    final rec = _Recording(const RecordingState());
    final app = await _pumpWeb(
      tester,
      at: '/recording/r1/trim',
      overrides: [recordingSessionNotifierProvider.overrideWith(() => rec)],
    );
    app.read(routerProvider).go('/home');
    await settle(tester);
    rec.start();

    await tester.tap(
      find.descendant(
        of: find.byType(FloatingNavBar),
        matching: find.byWidgetPredicate(
          (widget) => widget is BrushSign && widget.sign == Sign.layers,
        ),
      ),
    );
    await settle(tester);

    expect(addressOf(app), '/recording/r1');
    expect(find.byType(RecordingDetailScreen), findsOneWidget);
  });

  testWidgets('import without an active project goes home', (tester) async {
    final app = await _pumpWeb(
      tester,
      at: '/import-file',
      settled: false,
      overrides: [projectNotifierProvider.overrideWith(_NoProject.new)],
    );

    expect(addressOf(app), '/home');
  });

  for (final gone in ['/quick-record', '/record-flow?genreId=g1']) {
    testWidgets('$gone is an unknown address and records nothing', (
      tester,
    ) async {
      await _pumpWeb(tester, at: gone);

      expect(find.text('Page Not Found'), findsOneWidget);
      expect(find.byType(RecordingStep), findsNothing);
    });
  }

  testWidgets('the project page by its address goes back to Home', (
    tester,
  ) async {
    final app = await _pumpWeb(
      tester,
      at: '/project/p1/settings',
      settled: false,
    );
    await tester.pump();
    expect(find.byType(ProjectSettingsScreen), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(ProjectSettingsScreen),
        matching: find.byType(RoundButton),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(addressOf(app), '/home');
  });

  testWidgets('the loaded project page by its address goes back to Home', (
    tester,
  ) async {
    final app = await _pumpWeb(
      tester,
      at: '/project/p1/settings',
      settled: false,
      overrides: [
        projectRepositoryProvider.overrideWithValue(_LoadedProject()),
      ],
    );
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.byType(CircularProgressIndicator), findsNothing);

    await tester.tap(
      find.descendant(
        of: find.byType(ProjectSettingsScreen),
        matching: find.byType(RoundButton),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(addressOf(app), '/home');
  });

  testWidgets('the project page opened over Recordings goes back to it', (
    tester,
  ) async {
    final app = await _pumpWeb(tester, at: '/recordings');
    unawaited(app.read(routerProvider).push('/project/p1/settings'));
    await tester.pump();
    await tester.pump();
    expect(find.byType(ProjectSettingsScreen), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(ProjectSettingsScreen),
        matching: find.byType(RoundButton),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(addressOf(app), '/recordings');
  });

  testWidgets('the storytellers and their form each keep an address', (
    tester,
  ) async {
    final app = await _pumpWeb(
      tester,
      at: '/project/p1/storytellers',
      overrides: [
        projectStorytellersNotifierProvider.overrideWith(_Server.new),
        projectRepositoryProvider.overrideWithValue(_LoadedProject()),
      ],
    );

    await tester.tap(find.text('New storyteller'));
    await settle(tester);
    expect(addressOf(app), '/project/p1/storytellers/new');
    expect(find.byType(StorytellerFormScreen), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Close'));
    await settle(tester);
    expect(addressOf(app), '/project/p1/storytellers');

    await tester.tap(find.text('Ana Mbala'));
    await settle(tester);
    expect(addressOf(app), '/project/p1/storytellers/s1/edit');

    await tester.tap(find.bySemanticsLabel('Close'));
    await settle(tester);
    await tester.tap(find.bySemanticsLabel('Back'));
    await settle(tester);
    expect(addressOf(app), '/project/p1/settings');
  });

  testWidgets('a form opened from the project page closes and saves back to '
      'it', (tester) async {
    final app = await _pumpWeb(
      tester,
      at: '/project/p1/storytellers/new?from=project',
      overrides: [
        projectStorytellersNotifierProvider.overrideWith(_Server.new),
        projectRepositoryProvider.overrideWithValue(_LoadedProject()),
      ],
    );

    await tester.tap(find.bySemanticsLabel('Close'));
    await settle(tester);
    expect(addressOf(app), '/project/p1/settings');

    app
        .read(routerProvider)
        .go('/project/p1/storytellers/s1/edit?from=project');
    await settle(tester);
    await tester.tap(find.text('Save'));
    await settle(tester);
    expect(addressOf(app), '/project/p1/settings');
  });

  group('the storytellers list pins its foot', () {
    Future<void> pump(WidgetTester tester, {required double width}) async {
      await _pumpWeb(
        tester,
        at: '/project/p1/storytellers',
        overrides: [
          projectStorytellersNotifierProvider.overrideWith(_Server.new),
          projectRepositoryProvider.overrideWithValue(_LoadedProject()),
        ],
      );
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      await settle(tester);
    }

    testWidgets('under 1024 the bottom bar is gone, and back with the page', (
      tester,
    ) async {
      await pump(tester, width: 600);
      expect(find.byType(FloatingNavBar), findsNothing);

      await tester.tap(find.bySemanticsLabel('Back'));
      await settle(tester);
      expect(find.byType(FloatingNavBar), findsOneWidget);
    });

    testWidgets('from 1024 the menu stays', (tester) async {
      await pump(tester, width: 1280);
      expect(find.byType(WebSidebar), findsOneWidget);
      expect(find.byType(FloatingNavBar), findsNothing);
    });

    testWidgets('a list left behind another tab does not hide the bar', (
      tester,
    ) async {
      await pump(tester, width: 1280);
      await tester.tap(
        find.ancestor(
          of: find.descendant(
            of: find.byType(WebSidebar),
            matching: find.text('Recordings'),
          ),
          matching: find.byType(Pressable),
        ),
      );
      await settle(tester);

      tester.view.physicalSize = const Size(600, 900);
      await settle(tester);
      expect(find.byType(FloatingNavBar), findsOneWidget);
    });
  });

  testWidgets('a list left behind another tab shows its project on return', (
    tester,
  ) async {
    final app = await _pumpWeb(
      tester,
      at: '/project/p1/storytellers',
      overrides: [
        projectStorytellersNotifierProvider.overrideWith(_Server.new),
        projectRepositoryProvider.overrideWithValue(_LoadedProject()),
      ],
    );
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    await settle(tester);
    Future<void> tapMenu(String tab) => tester.tap(
      find.ancestor(
        of: find.descendant(
          of: find.byType(WebSidebar),
          matching: find.text(tab),
        ),
        matching: find.byType(Pressable),
      ),
    );

    await tapMenu('Recordings');
    await settle(tester);
    await app.read(projectStorytellersNotifierProvider.notifier).fetch('p2');
    await tapMenu('Home');
    await tester.pump();
    expect(find.text('No storytellers yet'), findsNothing);

    await settle(tester);
    expect(find.text('Ana Mbala'), findsOneWidget);
  });

  testWidgets('a saved storyteller is in the list, with no refresh', (
    tester,
  ) async {
    final app = await _pumpWeb(
      tester,
      at: '/project/p1/storytellers/new',
      overrides: [
        projectStorytellersNotifierProvider.overrideWith(_Server.new),
      ],
    );
    await tester.enterText(find.byType(AppField).first, 'Beto Nzinga');
    await tester.tap(find.text('Male'));
    await tester.tap(find.byType(AppTick));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await settle(tester);

    expect(addressOf(app), '/project/p1/storytellers');
    expect(find.text('Beto Nzinga'), findsOneWidget);
  });

  group('a sheet from a screen inside a tab, at 600', () {
    Future<ProviderContainer> openSheet(
      WidgetTester tester, {
      bool covered = true,
      bool dismissible = true,
    }) async {
      final app = await _pumpWeb(
        tester,
        at: '/recordings',
        overrides: [
          projectStorytellersNotifierProvider.overrideWith(_Server.new),
          recentStorytellersProvider.overrideWith((_) async => const []),
        ],
      );
      tester.view.physicalSize = const Size(600, 900);
      tester.view.devicePixelRatio = 1;
      await settle(tester);
      if (!covered) return app;
      unawaited(
        showAppSheet<void>(
          context: tester.element(find.byType(RecordingsListScreen)),
          isDismissible: dismissible,
          builder: (_) => const SizedBox(height: 300, child: Text('in sheet')),
        ),
      );
      await settle(tester);
      return app;
    }

    testWidgets('covers the bar, and «Record» there does not answer', (
      tester,
    ) async {
      final app = await openSheet(tester);
      final record = find.descendant(
        of: find.byType(FloatingNavBar),
        matching: find.byWidgetPredicate(
          (widget) => widget is BrushSign && widget.sign == Sign.mic,
        ),
      );
      expect(record.hitTestable(), findsNothing);

      await tester.tapAt(tester.getCenter(record));
      await settle(tester);

      expect(addressOf(app), '/recordings');
    });

    testWidgets('the system back closes it and the page stays', (tester) async {
      final app = await openSheet(tester);

      await simulateSystemBack();
      await settle(tester);

      expect(find.text('in sheet'), findsNothing);
      expect(addressOf(app), '/recordings');
    });

    testWidgets('it stays when only the query of the page changes', (
      tester,
    ) async {
      final app = await openSheet(tester);

      app.read(routerProvider).go('/recordings?storytellerId=s1');
      await settle(tester);

      expect(find.text('in sheet'), findsOneWidget);
    });

    testWidgets('one that cannot be dismissed stays through back and forward', (
      tester,
    ) async {
      final app = await openSheet(tester, dismissible: false);

      for (final to in ['/home', '/recordings']) {
        app.read(routerProvider).go(to);
        await settle(tester);
        expect(find.text('in sheet').hitTestable(), findsOneWidget);
      }
    });

    testWidgets('two moves of the address in one breath break nothing', (
      tester,
    ) async {
      final app = await openSheet(tester);

      app.read(routerProvider).go('/home');
      app.read(routerProvider).go('/recording/r1');
      await settle(tester);

      expect(tester.takeException(), isNull);
      expect(find.text('in sheet', skipOffstage: false), findsNothing);
    });

    for (final over in [false, true]) {
      testWidgets('«New storyteller», picker ${over ? 'over a sheet' : 'alone'}'
          ', opens a form that takes the tap', (tester) async {
        final app = await openSheet(tester, covered: over);
        unawaited(
          showStorytellerPickerSheet(
            tester.element(
              over ? find.text('in sheet') : find.byType(RecordingsListScreen),
            ),
            projectId: 'p1',
            showAddNew: true,
          ),
        );
        await settle(tester);

        await tester.ensureVisible(find.text('New storyteller'));
        await tester.tap(find.text('New storyteller'));
        await settle(tester);

        expect(find.byType(AppField).first.hitTestable(), findsOneWidget);
        expect(addressOf(app), '/recordings');
      });
    }

    for (final to in ['/home', '/recording/r1']) {
      testWidgets('it does not stay when the address goes to $to', (
        tester,
      ) async {
        final app = await openSheet(tester);

        app.read(routerProvider).go(to);
        await settle(tester);

        expect(addressOf(app), to);
        expect(find.text('in sheet', skipOffstage: false), findsNothing);
      });
    }
  });

  testWidgets('the admin opens from Profile at its own address, back returns', (
    tester,
  ) async {
    final app = await _pumpWeb(
      tester,
      at: '/profile',
      settled: false,
      overrides: [_asAdmin],
    );
    await tester.pump();
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
    await tester.pump();

    await tester.tap(find.text('Admin Dashboard'));
    await tester.pump();
    await tester.pump();
    expect(addressOf(app), '/admin');
    expect(find.byType(AdminDashboardScreen), findsOneWidget);

    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(1200, 900);
    await tester.pump(MotionScale.fast);
    await tester.tap(find.byIcon(LucideIcons.arrowLeft));
    await tester.pump();
    expect(addressOf(app), '/profile');
  });
}
