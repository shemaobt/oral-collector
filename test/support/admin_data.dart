import 'dart:async';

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
  FakeAdminData({this.failing = const {}, this.stats = const AdminStats()});

  final Set<Symbol> failing;
  final AdminStats stats;
  Completer<void>? hold;
  final asked = <Symbol>[];

  Future<T> _answer<T>(Symbol part, T value) async {
    asked.add(part);
    await hold?.future;
    if (failing.contains(part)) throw Exception('down');
    return value;
  }

  @override
  Future<AdminStats> fetchStats() => _answer(#stats, stats);

  @override
  Future<List<Project>> fetchAllProjects() => _answer(#projects, const []);

  @override
  Future<List<Genre>> fetchAllGenres() => _answer(#genres, const []);

  @override
  Future<List<Recording>> fetchCleaningQueue() => _answer(#cleaning, const []);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not expected in test');
}
