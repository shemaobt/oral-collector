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
        await _ask(owed.serverId);
        await localRepo.settleRemoval(owed);
      } on Exception catch (e) {
        _log.warning('removal of ${owed.serverId} stays owed', e);
        final onlyThisOne = e is ServerException || e is ValidationException;
        if (!onlyThisOne) return;
      }
    }
  }

  Future<void> _ask(String serverId) async {
    try {
      await guard(() => apiRepo.deleteRecording(serverId));
    } on ForbiddenException catch (e) {
      _log.warning('removal of $serverId refused for good', e);
    }
  }
}
