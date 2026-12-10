import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/auth/auth_state.dart';
import 'package:oral_collector/core/router/app_router.dart';
import 'package:oral_collector/features/admin/data/providers.dart';
import 'package:oral_collector/features/home/presentation/notifiers/home_notifier.dart';
import 'package:oral_collector/features/home/presentation/notifiers/home_state.dart';
import 'package:oral_collector/features/home/presentation/notifiers/latest_recordings_provider.dart';
import 'package:oral_collector/features/project/data/providers.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/project/domain/entities/project_stats.dart';
import 'package:oral_collector/features/project/domain/repositories/project_repository.dart';
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/domain/entities/server_recording.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_player_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/project_storytellers_notifier.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/project_storytellers_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/admin_data.dart';
import '../../support/refused_microphone.dart';
import '../../support/router_app.dart';

class _OneRecording extends FakeApi {
  @override
  Future<ServerRecording> getRecording(String id) async => ServerRecording(
    id: recordingId,
    projectId: serverRecording.projectId,
    genreId: serverRecording.genreId,
    title: serverRecording.title,
    durationSeconds: serverRecording.durationSeconds,
    fileSizeBytes: serverRecording.fileSizeBytes,
    format: serverRecording.format,
    uploadStatus: serverRecording.uploadStatus,
    cleaningStatus: serverRecording.cleaningStatus,
    recordedAt: serverRecording.recordedAt,
    gcsUrl: 'https://x.org/r1.m4a',
  );
}

class _MockPlayer extends Mock implements AudioPlayer {}

AudioPlayer _silentPlayer() {
  final player = _MockPlayer();
  when(player.dispose).thenAnswer((_) async {});
  when(() => player.setUrl(any())).thenAnswer((_) async => null);
  when(() => player.pause()).thenAnswer((_) async {});
  when(() => player.durationStream).thenAnswer((_) => const Stream.empty());
  when(() => player.positionStream).thenAnswer((_) => const Stream.empty());
  when(() => player.playerStateStream).thenAnswer((_) => const Stream.empty());
  return player;
}

class _UnheldProject implements ProjectRepository {
  @override
  Future<Project> getProject(String id) async =>
      const Project(id: 'p2', name: 'Elsewhere', languageId: 'l1');

  @override
  Future<ProjectStats> getProjectStats(String projectId) async =>
      throw Exception('no numbers');

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not expected in test');
}

class _QuietHome extends HomeNotifier {
  @override
  HomeState build() => const HomeState();

  @override
  Future<void> refreshAll() async {}
}

class _NoStorytellers extends ProjectStorytellersNotifier {
  @override
  ProjectStorytellersState build() => const ProjectStorytellersState();

  @override
  Future<void> fetch(String projectId) async {}
}

class SignedOut extends AuthNotifier {
  @override
  AuthState build() => const AuthState();
}

List<String> _titles(WidgetTester tester) {
  final titles = <String>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'SystemChrome.setApplicationSwitcherDescription') {
        titles.add((call.arguments as Map)['label'] as String);
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
  return titles;
}

Future<void> Function(String) _opener(
  WidgetTester tester,
  void Function(String) go,
) => (address) async {
  go(address);
  await settle(tester);
};

void main() {
  Future<(List<String>, Future<void> Function(String))> boot(
    WidgetTester tester, {
    required String at,
    bool web = true,
  }) async {
    SharedPreferences.setMockInitialValues({});
    refuseMicrophone(addTearDown);
    tester.platformDispatcher.localesTestValue = const [Locale('pt')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final titles = _titles(tester);
    final app = await pumpApp(
      tester,
      at: at,
      size: const Size(1280, 800),
      auth: PlatformAdmin.new,
      overrides: [
        isWebPlatformProvider.overrideWithValue(web),
        homeNotifierProvider.overrideWith(_QuietHome.new),
        projectStorytellersNotifierProvider.overrideWith(_NoStorytellers.new),
        latestRecordingsProvider.overrideWithValue(const AsyncData([])),
        adminRepositoryProvider.overrideWithValue(FakeAdminData()),
        recordingApiRepositoryProvider.overrideWithValue(_OneRecording()),
        projectRepositoryProvider.overrideWithValue(_UnheldProject()),
        audioPlayerFactoryProvider.overrideWithValue(_silentPlayer),
      ],
    );
    return (titles, _opener(tester, app.read(routerProvider).go));
  }

  testWidgets('each screen of the menu names the tab', (tester) async {
    final (titles, open) = await boot(tester, at: '/home');
    expect(titles.last, 'Início · Oral Collector');

    for (final (address, title) in [
      ('/recordings', 'Gravações · Oral Collector'),
      ('/record', 'Gravar · Oral Collector'),
      ('/profile', 'Perfil · Oral Collector'),
      ('/admin', 'Administração · Oral Collector'),
    ]) {
      await open(address);
      expect(titles.last, title, reason: address);
    }
  });

  testWidgets('each other address names the tab after its screen', (
    tester,
  ) async {
    final (titles, open) = await boot(tester, at: '/home');

    for (final (address, title) in [
      ('/recording/$recordingId/trim', 'Editar áudio · Oral Collector'),
      ('/import-file', 'Importar · Oral Collector'),
      ('/project/p2/hours', 'Horas por subcategoria · Oral Collector'),
      ('/project/p2/storytellers', 'Narradores · Oral Collector'),
      ('/project/p2/storytellers/new', 'Novo narrador · Oral Collector'),
      ('/new-storyteller/p2', 'Novo narrador · Oral Collector'),
      ('/project/p2/storytellers/s1/edit', 'Editar narrador · Oral Collector'),
    ]) {
      await open(address);
      expect(titles.last, title, reason: address);
    }
  });

  testWidgets('each screen of the entrance names the tab', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.platformDispatcher.localesTestValue = const [Locale('pt')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final titles = _titles(tester);
    final app = await pumpApp(
      tester,
      at: '/login',
      auth: SignedOut.new,
      overrides: [isWebPlatformProvider.overrideWithValue(true)],
    );
    expect(titles.last, 'Bem-vindo de volta · Oral Collector');

    for (final (address, title) in [
      ('/signup', 'Criar conta · Oral Collector'),
      ('/forgot-password', 'Esqueci a senha · Oral Collector'),
      ('/reset-password', 'Nova senha · Oral Collector'),
    ]) {
      await _opener(tester, app.read(routerProvider).go)(address);
      expect(titles.last, title, reason: address);
    }
  });

  testWidgets('a recording and a project name the tab, also on return', (
    tester,
  ) async {
    final (titles, open) = await boot(tester, at: '/recording/$recordingId');
    const recording = 'The hunter and the river · Oral Collector';
    expect(titles.last, recording);

    await open('/project/p2/settings');
    expect(titles.last, 'Elsewhere · Oral Collector');

    await tester.tap(find.text('Gravações').first);
    await settle(tester);
    expect(titles.last, recording);

    await tester.tap(find.text('Início').first);
    await settle(tester);
    expect(titles.last, 'Elsewhere · Oral Collector');
  });

  testWidgets('a recording that cannot be shown names nothing', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final titles = _titles(tester);
    await pumpApp(
      tester,
      at: '/recording/$recordingId',
      overrides: [isWebPlatformProvider.overrideWithValue(true)],
    );

    expect(titles.last, 'Oral Collector');
  });

  testWidgets('closing a pushed page gives the title back', (tester) async {
    final (titles, _) = await boot(tester, at: '/home');
    final context = tester.element(find.text('Início').first);

    GoRouter.of(context).push('/project/p2/settings').ignore();
    await settle(tester);
    expect(titles.last, 'Elsewhere · Oral Collector');

    GoRouter.of(context).pop();
    await settle(tester);
    expect(titles.last, 'Início · Oral Collector');
  });

  testWidgets('changing the language changes the title', (tester) async {
    final (titles, _) = await boot(tester, at: '/recordings');

    tester.platformDispatcher.localesTestValue = const [Locale('en')];
    await settle(tester);

    expect(titles.last, 'Recordings · Oral Collector');
  });

  testWidgets('the phone keeps its title', (tester) async {
    final (titles, _) = await boot(tester, at: '/home', web: false);

    expect(titles, isNotEmpty);
    expect(titles, everyElement('Oral Collector'));
  });
}
