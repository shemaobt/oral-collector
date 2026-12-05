import 'package:oral_collector/core/auth/auth_state.dart';
import 'package:oral_collector/features/admin/domain/entities/admin_stats.dart';
import 'package:oral_collector/features/admin/domain/repositories/admin_repository.dart';
import 'package:oral_collector/features/auth/domain/entities/user.dart';
import 'package:oral_collector/features/genre/domain/entities/genre.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/recording/domain/entities/recording.dart';

import 'router_app.dart';

class PlatformAdmin extends FakeAuthNotifier {
  @override
  AuthState build() => const AuthState(
    currentUser: User(id: 'u1', email: 'a@b.c', isPlatformAdmin: true),
  );
}

class FakeAdminData implements AdminRepository {
  final asked = <Symbol>[];

  @override
  Future<AdminStats> fetchStats() async {
    asked.add(#stats);
    return const AdminStats();
  }

  @override
  Future<List<Project>> fetchAllProjects() async {
    asked.add(#projects);
    return const [];
  }

  @override
  Future<List<Genre>> fetchAllGenres() async {
    asked.add(#genres);
    return const [];
  }

  @override
  Future<List<Recording>> fetchCleaningQueue() async {
    asked.add(#cleaning);
    return const [];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not expected in test');
}
