import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/auth/auth_notifier.dart';
import '../../../recording/data/providers.dart';
import '../../../storyteller/data/providers.dart';

final unownedPendingClaimProvider = FutureProvider<void>((ref) async {
  final userId = ref.watch(
    authNotifierProvider.select((s) => s.currentUser?.id),
  );
  if (userId == null) return;
  final recordings = ref.read(localRecordingRepositoryProvider);
  await Future.wait([
    recordings
        .claimUnowned(userId)
        .then((_) => recordings.requeueExhaustedOf(userId)),
    ref.read(recordingSessionRepositoryProvider).claimUnowned(userId),
    ref.read(localStorytellerRepositoryProvider).claimUnowned(userId),
  ]);
});
