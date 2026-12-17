import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/auth/auth_notifier.dart';
import '../../../../core/errors/api_exception.dart';
import '../../../../core/errors/app_exception.dart' as app;
import '../../../../core/network/error_boundary.dart';
import '../../../../core/observability/error_reporter.dart';
import '../../data/project_cache.dart';
import '../../data/providers.dart';
import '../../domain/entities/language.dart';
import '../../domain/entities/project.dart';
import '../../domain/entities/project_update.dart';
import '../../domain/repositories/project_repository.dart';
import 'project_state.dart';

final projectNotifierProvider = NotifierProvider<ProjectNotifier, ProjectState>(
  ProjectNotifier.new,
);

class ProjectNotifier extends Notifier<ProjectState> {
  ({String name, String languageId, Set<String> listedBefore})? _unanswered;
  Future<void> _cacheLoaded = Future.value();
  int _owner = 0;
  Future<void>? _reading;

  ProjectRepository get _repo => ref.read(projectRepositoryProvider);
  ProjectCache get _cache => ref.read(projectCacheProvider);

  Future<void> waitForCache() => _cacheLoaded;

  @override
  ProjectState build() {
    ref.onDispose(() => _owner++);
    _unanswered = null;
    _reading = null;
    _cacheLoaded = _hydrateFromCache().onError<Object>(
      (e, st) => ref.read(errorReporterProvider).reportError(e, st),
    );
    return const ProjectState();
  }

  Future<void> _hydrateFromCache() async {
    final owner = _owner;
    final cached = await _cache.read();
    if (owner != _owner) return;
    if (cached == null) {
      state = state.copyWith(cacheRead: true);
      return;
    }
    // A completed fetch is authoritative: never let a late hydration clobber it.
    if (state.lastFetched != null) return;

    final active = await _restoreActiveProject(cached.projects);
    // _restoreActiveProject awaits prefs; a fetch can complete during that gap.
    // Re-check so the late hydration still can't clobber fresh server data.
    if (owner != _owner || state.lastFetched != null) return;

    state = state.copyWith(
      projects: cached.projects,
      languages: cached.languages,
      activeProject: active,
      clearActiveProject: active == null,
      cacheRead: true,
    );
  }

  Future<void> fetchProjects() {
    final running = _reading;
    if (running != null) return running;
    late final Future<void> reading;
    reading = _readProjects().whenComplete(() {
      if (identical(_reading, reading)) _reading = null;
    });
    return _reading = reading;
  }

  Future<void> _readProjects() async {
    final owner = _owner;
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final results = await Future.wait([
        _repo.listProjects(),
        _repo.listLanguages(),
      ]);
      final projects = results[0] as List<Project>;
      final languages = results[1] as List<Language>;
      if (owner != _owner) return;

      final enriched = _enrichWithLanguageNames(projects, languages);
      final active = await _restoreActiveProject(enriched);

      state = state.copyWith(
        projects: enriched,
        languages: languages,
        activeProject: active,
        isLoading: false,
        clearActiveProject: active == null,
        lastFetched: DateTime.now(),
      );
      await _cache.write(enriched, languages);
    } on UnauthorizedException {
      state = state.copyWith(isLoading: false);
      // Fire-and-forget: handleUnauthorized pode propagar uma falha transitória
      // de refresh (ENG-141); aqui ela é ignorada (sessão preservada). Só
      // Exceptions, não Errors, para não mascarar bugs.
      unawaited(
        ref
            .read(authNotifierProvider.notifier)
            .handleUnauthorized()
            .catchError((_) => false, test: (e) => e is Exception),
      );
    } on Exception catch (e, st) {
      ref.read(errorReporterProvider).reportError(e, st);
      if (owner != _owner) return;
      state = state.copyWith(isLoading: false, error: e);
    }
  }

  Future<void> setActiveProject(Project project) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(activeProjectIdKey, project.id);
    state = state.copyWith(activeProject: project);
  }

  void setLanguages(List<Language> languages) {
    state = state.copyWith(languages: languages);
  }

  Future<void> fetchLanguages() async {
    try {
      final languages = await _repo.listLanguages();
      state = state.copyWith(languages: languages);
    } on Exception catch (e, st) {
      ref.read(errorReporterProvider).reportError(e, st);
      state = state.copyWith(error: e);
    }
  }

  Future<Object?> createProject({
    required String name,
    required String languageId,
    String? description,
    required String clientKey,
  }) async {
    final unanswered = _unanswered;
    final retried =
        unanswered != null &&
            unanswered.name == name &&
            unanswered.languageId == languageId
        ? unanswered.listedBefore
        : null;
    final listedBefore = retried ?? _listedFromServer;
    state = state.copyWith(isLoading: true, clearError: true);
    Future<Project> asTyped(Project created) => _asTyped(
      created,
      name: name,
      languageId: languageId,
      description: description,
    );

    if (retried != null) {
      try {
        final created = await _createdWithoutAnswer(
          name: name,
          languageId: languageId,
          listedBefore: retried,
        );
        if (created != null) return _adopt(created);
      } on Exception catch (e, st) {
        return _fail(e, st);
      }
    }

    try {
      return await _adopt(
        await asTyped(
          await _repo.createProject(
            name: name,
            languageId: languageId,
            description: description,
            clientKey: clientKey,
          ),
        ),
      );
    } on Exception catch (e, st) {
      final noAnswer = e is app.TimeoutException || e is app.NetworkException;
      if (noAnswer && listedBefore != null) {
        _unanswered = (
          name: name,
          languageId: languageId,
          listedBefore: listedBefore,
        );
        try {
          final created = await _createdWithoutAnswer(
            name: name,
            languageId: languageId,
            listedBefore: listedBefore,
          );
          if (created != null) return _adopt(created);
        } on Exception catch (lookError, lookStack) {
          ref.read(errorReporterProvider).reportError(lookError, lookStack);
        }
      }
      return _fail(e, st);
    }
  }

  Future<Project> _asTyped(
    Project created, {
    required String name,
    required String languageId,
    String? description,
  }) async {
    final describedOtherwise =
        (created.description ?? '') != (description ?? '');
    final update = ProjectUpdate(
      name: created.name == name ? null : name,
      languageId: created.languageId == languageId ? null : languageId,
      description: describedOtherwise ? description : null,
      clearDescription: describedOtherwise && description == null,
    );
    return update.isEmpty ? created : _repo.updateProject(created.id, update);
  }

  Set<String>? get _listedFromServer =>
      state.lastFetched == null ? null : {for (final p in state.projects) p.id};

  Future<Object?> _adopt(Project project) async {
    _unanswered = null;
    state = state.copyWith(
      projects: [
        for (final p in state.projects)
          if (p.id != project.id) p,
        project,
      ],
      isLoading: false,
    );
    await setActiveProject(project);
    return null;
  }

  Object _fail(Exception e, StackTrace st) {
    ref.read(errorReporterProvider).reportError(e, st);
    state = state.copyWith(isLoading: false, error: e);
    return e;
  }

  Future<Project?> _createdWithoutAnswer({
    required String name,
    required String languageId,
    required Set<String> listedBefore,
  }) async {
    final onServer = await guard(_repo.listProjects);
    return onServer
        .where(
          (p) =>
              !listedBefore.contains(p.id) &&
              p.name == name &&
              p.languageId == languageId,
        )
        .firstOrNull;
  }

  Future<void> holdFromServer(Project project) async {
    if (!state.projects.any((p) => p.id == project.id)) return;
    Project latest(Project p) => p.id == project.id ? project : p;
    final projects = state.projects.map(latest).toList();
    final active = state.activeProject;
    state = state.copyWith(
      projects: projects,
      activeProject: active == null ? null : latest(active),
    );
    await _cache.write(projects, state.languages);
  }

  Future<void> updateProject(String id, ProjectUpdate update) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final updated = await _repo.updateProject(id, update);
      Project edited(Project p) => p.id == id
          ? p.withDetails(name: updated.name, description: updated.description)
          : p;
      final updatedList = state.projects.map(edited).toList();
      final active = state.activeProject;
      final activeUpdated = active == null ? null : edited(active);

      state = state.copyWith(
        projects: updatedList,
        activeProject: activeUpdated,
        isLoading: false,
      );
    } on Exception catch (e, st) {
      ref.read(errorReporterProvider).reportError(e, st);
      state = state.copyWith(isLoading: false, error: e);
    }
  }

  List<Project> _enrichWithLanguageNames(
    List<Project> projects,
    List<Language> languages,
  ) {
    final langMap = {for (final l in languages) l.id: l};
    return projects.map((p) {
      final lang = langMap[p.languageId];
      if (lang != null && p.languageName == null) {
        return Project(
          id: p.id,
          name: p.name,
          languageId: p.languageId,
          languageName: lang.name,
          languageCode: lang.code,
          description: p.description,
          memberCount: p.memberCount,
          recordingCount: p.recordingCount,
          totalDurationSeconds: p.totalDurationSeconds,
          storytellerCount: p.storytellerCount,
          createdAt: p.createdAt,
        );
      }
      return p;
    }).toList();
  }

  Future<Project?> _restoreActiveProject(List<Project> projects) async {
    final prefs = await SharedPreferences.getInstance();
    final savedId = prefs.getString(activeProjectIdKey);
    Project? active;
    if (savedId != null) {
      active = projects.where((p) => p.id == savedId).firstOrNull;
    }
    if (active == null && projects.isNotEmpty) {
      active = projects.first;
      await prefs.setString(activeProjectIdKey, active.id);
    }
    return active;
  }
}
