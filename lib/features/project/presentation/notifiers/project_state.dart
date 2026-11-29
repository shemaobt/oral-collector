import '../../domain/entities/language.dart';
import '../../domain/entities/project.dart';

class ProjectState {
  final List<Project> projects;
  final List<Language> languages;
  final Project? activeProject;
  final bool isLoading;
  final Object? error;
  final DateTime? lastFetched;
  final bool cacheRead;

  const ProjectState({
    this.projects = const [],
    this.languages = const [],
    this.activeProject,
    this.isLoading = false,
    this.error,
    this.lastFetched,
    this.cacheRead = false,
  });

  ProjectState copyWith({
    List<Project>? projects,
    List<Language>? languages,
    Project? activeProject,
    bool? isLoading,
    Object? error,
    DateTime? lastFetched,
    bool? cacheRead,
    bool clearActiveProject = false,
    bool clearError = false,
  }) {
    return ProjectState(
      projects: projects ?? this.projects,
      languages: languages ?? this.languages,
      activeProject: clearActiveProject
          ? null
          : (activeProject ?? this.activeProject),
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      lastFetched: lastFetched ?? this.lastFetched,
      cacheRead: cacheRead ?? this.cacheRead,
    );
  }
}
