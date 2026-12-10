import '../../../project/domain/entities/project.dart';
import '../../../recording/domain/entities/recording.dart';
import '../entities/admin_stats.dart';

abstract class AdminRepository {
  Future<AdminStats> fetchStats();
  Future<List<Project>> fetchAllProjects();
  Future<List<Recording>> fetchCleaningQueue();
  Future<void> triggerClean(String recordingId);
}
