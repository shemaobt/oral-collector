import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/auth/auth_notifier.dart';
import '../../../../core/network/authenticated_client.dart';
import '../../../../core/network/response_decoder.dart';
import '../../../../core/serialization/safe_read.dart';

class RoleState {
  final Map<String, String> projectRoles;
  final bool _fetched;

  const RoleState({this.projectRoles = const {}, bool fetched = false})
    : _fetched = fetched;

  bool isProjectManager(String projectId) {
    return projectRoles[projectId] == 'manager';
  }

  bool get hasAnyManagerRole {
    return projectRoles.values.any((r) => r == 'manager');
  }

  RoleState copyWith({Map<String, String>? projectRoles, bool? fetched}) {
    return RoleState(
      projectRoles: projectRoles ?? this.projectRoles,
      fetched: fetched ?? _fetched,
    );
  }
}

final isPlatformAdminProvider = Provider<bool>(
  (ref) =>
      ref.watch(authNotifierProvider).currentUser?.isPlatformAdmin ?? false,
);

final roleNotifierProvider = NotifierProvider<RoleNotifier, RoleState>(
  RoleNotifier.new,
);

final canManageProjectProvider = Provider.family<bool, String>((
  ref,
  projectId,
) {
  ref
    ..watch(isPlatformAdminProvider)
    ..watch(roleNotifierProvider);
  return ref.read(roleNotifierProvider.notifier).canManageProject(projectId);
});

final canCreateProjectProvider = Provider<bool>(
  (ref) =>
      ref.watch(isPlatformAdminProvider) ||
      ref.watch(roleNotifierProvider).hasAnyManagerRole,
);

class RoleNotifier extends Notifier<RoleState> {
  @override
  RoleState build() {
    ref.watch(authNotifierProvider.select((s) => s.currentUser?.id));
    return const RoleState();
  }

  bool canManageProject(String projectId) {
    if (ref.read(isPlatformAdminProvider)) return true;
    return state.isProjectManager(projectId);
  }

  Future<void> fetchRoleForProject(String projectId) async {
    if (!state._fetched) {
      await _fetchAllProjectRoles();
    }
  }

  Future<void> fetchRolesForProjects(List<String> projectIds) async {
    if (!state._fetched) {
      await _fetchAllProjectRoles();
    }
  }

  Future<void> _fetchAllProjectRoles() async {
    final user = ref.read(authNotifierProvider).currentUser;
    if (user == null) return;

    try {
      final client = ref.read(authenticatedClientProvider);
      final response = await client.get('/api/auth/my-project-roles');

      if (ref.read(authNotifierProvider).currentUser?.id != user.id) return;
      if (response.statusCode == 200) {
        final data = decodeObject(response);
        final rolesMap =
            readMapOrNull(data, 'project_roles') ?? const <String, dynamic>{};
        final projectRoles = rolesMap.map(
          (key, _) => MapEntry(key, readString(rolesMap, key)),
        );
        state = state.copyWith(projectRoles: projectRoles, fetched: true);
      }
    } catch (_) {
      // Best-effort: roles are optional UI enrichment — never let a fetch or
      // parse failure break the app.
    }
  }
}
