import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/auth/auth_notifier.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../sync/presentation/notifiers/sync_notifier.dart';
import 'profile_state.dart';

final profileNotifierProvider = NotifierProvider<ProfileNotifier, ProfileState>(
  ProfileNotifier.new,
);

final deviceSpaceProvider = FutureProvider.autoDispose(
  (ref) => ref.read(syncNotifierProvider.notifier).getStorageSnapshot(),
);

class ProfileNotifier extends Notifier<ProfileState> {
  @override
  ProfileState build() {
    return const ProfileState();
  }

  Future<bool> pickAndUploadAvatar() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
    );
    if (image == null) return false;

    state = const ProfileState(uploadShare: 0);
    try {
      await ref
          .read(authNotifierProvider.notifier)
          .uploadAvatar(
            image.path,
            onSent: () => state = const ProfileState(uploadShare: 50),
          );
      state = const ProfileState(uploadShare: 100);
      await Future<void>.delayed(MotionScale.base);
      return true;
    } finally {
      state = const ProfileState();
    }
  }

  Future<void> updateDisplayName(String name) async {
    await ref
        .read(authNotifierProvider.notifier)
        .updateProfile(displayName: name);
  }

  /// Returns what the clear kept and why, so the screen can say so.
  Future<ClearCacheOutcome> clearCacheAndRefresh() async {
    final kept = await ref
        .read(syncNotifierProvider.notifier)
        .clearLocalCache();
    ref.invalidate(deviceSpaceProvider);
    return kept;
  }
}
