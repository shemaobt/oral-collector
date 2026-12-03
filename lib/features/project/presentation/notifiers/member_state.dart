import '../../domain/entities/project_member.dart';

class MemberState {
  final List<ProjectMember> members;
  final String? listedFor;
  final bool isLoading;
  final Object? error;

  const MemberState({
    this.members = const [],
    this.listedFor,
    this.isLoading = false,
    this.error,
  });

  MemberState copyWith({
    List<ProjectMember>? members,
    String? listedFor,
    bool? isLoading,
    Object? error,
    bool clearError = false,
  }) {
    return MemberState(
      members: members ?? this.members,
      listedFor: listedFor ?? this.listedFor,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}
