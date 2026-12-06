import '../../../project/domain/entities/project.dart';
import '../../../recording/domain/entities/recording.dart';
import '../../domain/entities/admin_stats.dart';

enum AdminPart { stats, projects, cleaningQueue }

class AdminState {
  final AdminStats? stats;
  final List<Project> projects;
  final List<Recording> cleaningQueue;
  final bool isLoading;
  final Object? error;
  final Set<AdminPart> failedParts;

  const AdminState({
    this.stats,
    this.projects = const [],
    this.cleaningQueue = const [],
    this.isLoading = false,
    this.error,
    this.failedParts = const {},
  });

  AdminState copyWith({
    AdminStats? stats,
    List<Project>? projects,
    List<Recording>? cleaningQueue,
    bool? isLoading,
    Object? error,
    bool clearError = false,
  }) {
    return AdminState(
      stats: stats ?? this.stats,
      projects: projects ?? this.projects,
      cleaningQueue: cleaningQueue ?? this.cleaningQueue,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      failedParts: failedParts,
    );
  }
}
