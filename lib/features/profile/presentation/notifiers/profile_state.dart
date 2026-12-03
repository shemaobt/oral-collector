class ProfileState {
  final bool isUploadingAvatar;

  const ProfileState({this.isUploadingAvatar = false});

  ProfileState copyWith({bool? isUploadingAvatar}) {
    return ProfileState(
      isUploadingAvatar: isUploadingAvatar ?? this.isUploadingAvatar,
    );
  }
}
