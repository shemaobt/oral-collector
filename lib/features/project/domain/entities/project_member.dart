import '../../../../core/serialization/safe_read.dart';

const _rolesAManagerTakesOut = {'member', 'facilitator', 'mentor'};

class ProjectMember {
  final String id;
  final String projectId;
  final String userId;
  final String email;
  final String? displayName;
  final String? avatarUrl;
  final String role;
  final DateTime? grantedAt;

  const ProjectMember({
    required this.id,
    required this.projectId,
    required this.userId,
    required this.email,
    this.displayName,
    this.avatarUrl,
    this.role = 'member',
    this.grantedAt,
  });

  String? get givenName {
    final given = displayName?.trim() ?? '';
    return given.isEmpty ? null : given;
  }

  String get name => givenName ?? email;

  bool get managerMayTakeOut => _rolesAManagerTakesOut.contains(role);

  factory ProjectMember.fromJson(Map<String, dynamic> json) {
    return ProjectMember(
      id: json['id'] as String,
      projectId: json['project_id'] as String,
      userId: json['user_id'] as String,
      email: json['email'] as String,
      displayName: json['display_name'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      role: json['role'] as String? ?? 'member',
      grantedAt: readDateOrNull(json, 'granted_at'),
    );
  }
}
