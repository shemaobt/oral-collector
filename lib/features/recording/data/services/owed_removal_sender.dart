import 'package:flutter/services.dart' show PlatformException;
import 'package:logging/logging.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/error_boundary.dart';
import '../../domain/repositories/recording_api_repository.dart';
import '../repositories/local_recording_repository.dart';

/// Asks the server to remove the originals of the splits the signed-in person
/// made on this phone, and forgets each one the server settles.
class OwedRemovalSender {
  static final _log = Logger('OwedRemovalSender');

  const OwedRemovalSender({
    required this.localRepo,
    required this.apiRepo,
    required this.signedInUserId,
  });

  final LocalRecordingRepository localRepo;
  final RecordingApiRepository apiRepo;
  final String? Function() signedInUserId;

  Future<void> run() async {
    final userId = signedInUserId();
    if (userId == null) return;
    for (final owed in await localRepo.owedRemovalsOf(userId)) {
      if (signedInUserId() != userId) return;
      try {
        await guard(() => apiRepo.deleteRecording(owed.serverId));
      } on ForbiddenException catch (e) {
        _log.warning('removal of ${owed.serverId} refused for good', e);
      } on AppException catch (e) {
        _log.warning('removal of ${owed.serverId} stays owed', e);
        if (e is NetworkException || e is UnauthorizedException) return;
        continue;
      } on PlatformException catch (e) {
        _log.warning('removals not asked, session not read', e);
        return;
      }
      // A 401 is sent again with whoever is signed in by then.
      if (signedInUserId() != userId) return;
      await localRepo.settleRemoval(owed);
    }
  }
}
