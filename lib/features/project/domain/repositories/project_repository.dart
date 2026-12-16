import '../entities/language.dart';
import '../entities/project.dart';
import '../entities/project_member.dart';
import '../entities/project_stats.dart';
import '../entities/project_update.dart';

abstract class ProjectRepository {
  Future<List<Project>> listProjects();
  Future<Project> getProject(String id);
  Future<ProjectStats> getProjectStats(String projectId);
  Future<Project> createProject({
    required String name,
    required String languageId,
    String? description,
    required String clientKey,
  });
  Future<Project> updateProject(String id, ProjectUpdate update);
  Future<List<Language>> listLanguages();
  Future<Language> createLanguage({required String name, required String code});
  Future<List<ProjectMember>> listMembers(String projectId);
  Future<void> removeMember(String projectId, String userId);
  Future<void> inviteMember({
    required String projectId,
    required String email,
    required String role,
  });
}
