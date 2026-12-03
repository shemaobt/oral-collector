import '../../domain/entities/project_member.dart';

class MemberState {
  final List<ProjectMember> members;
  final String? listedFor;
  final String? failedFor;
  final bool isLoading;
  final Object? error;

  const MemberState({
    this.members = const [],
    this.listedFor,
    this.failedFor,
    this.isLoading = false,
    this.error,
  });

  MemberState copyWith({
    List<ProjectMember>? members,
    String? listedFor,
    String? failedFor,
    bool? isLoading,
    Object? error,
    bool clearError = false,
    bool clearFailed = false,
  }) {
    return MemberState(
      members: members ?? this.members,
      listedFor: listedFor ?? this.listedFor,
      failedFor: clearFailed ? null : (failedFor ?? this.failedFor),
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}
