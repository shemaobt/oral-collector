import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/router/app_router.dart';
import 'package:oral_collector/features/project/data/project_cache.dart';
import 'package:oral_collector/features/project/data/providers.dart';
import 'package:oral_collector/features/project/domain/entities/language.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/refused_microphone.dart';
import '../../support/router_app.dart';

class _LateCache implements ProjectCache {
  _LateCache(this.saved, {this.failure});

  final ProjectCacheSnapshot? saved;
  final Object? failure;
  final answer = Completer<void>();

  @override
  Future<ProjectCacheSnapshot?> read() async {
    await answer.future;
    if (failure case final failure?) throw failure;
    return saved;
  }

  @override
  Future<void> write(List<Project> projects, List<Language> languages) async {}
}

class _SavedOnly extends ProjectNotifier {
  @override
  Future<void> fetchProjects() async {}
}

const _saved = ProjectCacheSnapshot(projects: [project], languages: []);

Future<String> _refreshedAt(
  WidgetTester tester,
  String address, {
  ProjectCacheSnapshot? saved,
  Object? failure,
}) async {
  SharedPreferences.setMockInitialValues({});
  refuseMicrophone(addTearDown);
  final cache = _LateCache(saved, failure: failure);
  final app = await pumpApp(
    tester,
    at: address,
    settled: false,
    overrides: [
      isWebPlatformProvider.overrideWithValue(true),
      projectNotifierProvider.overrideWith(_SavedOnly.new),
      projectCacheProvider.overrideWithValue(cache),
    ],
  );
  cache.answer.complete();
  await settle(tester);
  return app.read(routerProvider).routerDelegate.currentConfiguration.uri.path;
}

void main() {
  for (final address in ['/record', '/import-file']) {
    testWidgets('a refresh on $address with a saved project stays there', (
      tester,
    ) async {
      expect(await _refreshedAt(tester, address, saved: _saved), address);
    });
  }

  testWidgets('a refresh on /record with no saved project goes Home', (
    tester,
  ) async {
    expect(await _refreshedAt(tester, '/record', saved: null), '/home');
  });

  for (final failure in [Exception('unavailable'), StateError('blocked')]) {
    testWidgets('a store that fails with $failure still lands on Home', (
      tester,
    ) async {
      expect(await _refreshedAt(tester, '/record', failure: failure), '/home');
    });
  }
}
