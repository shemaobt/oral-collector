import '../../project/presentation/notifiers/project_state.dart';

typedef ProjectLoad = ({bool waiting, bool failed, bool noProject});

ProjectLoad projectLoadOf(ProjectState project, {required bool knownOffline}) {
  final held = project.activeProject != null;
  final answered = project.lastFetched != null;
  final failed =
      !held &&
      !answered &&
      !project.isLoading &&
      project.cacheRead &&
      (project.error != null || knownOffline);
  return (
    waiting: !held && !answered && !failed,
    failed: failed,
    noProject: !held && answered && project.projects.isEmpty,
  );
}
