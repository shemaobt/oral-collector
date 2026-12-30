import 'package:flutter/services.dart' show PlatformException;
import 'package:logging/logging.dart';

import '../../../../core/database/app_database.dart' show OwedRemoval;
import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/error_boundary.dart';
import '../../domain/repositories/recording_api_repository.dart';
import '../repositories/local_recording_repository.dart';

/// Asks the server to remove the originals of the splits the signed-in person
/// made on this phone, each once its parts are there, and forgets each one the
/// server settles.
class OwedRemovalSender {
  static final _log = Logger('OwedRemovalSender');
  static const _waitAfterFailure = Duration(minutes: 15);

  OwedRemovalSender({
    required this.localRepo,
    required this.apiRepo,
    required this.signedInUserId,
    required this.now,
  });

  final LocalRecordingRepository localRepo;
  final RecordingApiRepository apiRepo;
  final String? Function() signedInUserId;
  final DateTime Function() now;
  final _failedAt = <OwedRemoval, DateTime>{};

  /// Whether a removal is worth a pass of its own. One that has just
  /// failed waits, but a pass started by anything else still asks for it.
  Future<bool> hasDue(String userId) async =>
      (await localRepo.removalsToAskOf(userId)).any((owed) {
        final at = _failedAt[owed];
        return at == null || now().difference(at).abs() >= _waitAfterFailure;
      });

  Future<void> run() async {
    final userId = signedInUserId();
    if (userId == null) return;
    final all = await localRepo.removalsToAskOf(userId);
    for (final owed in all) {
      if (signedInUserId() != userId) return;
      try {
        await guard(() => apiRepo.deleteRecording(owed.serverId));
      } on ForbiddenException catch (e) {
        _log.warning('removal of ${owed.serverId} refused for good', e);
      } on AppException catch (e) {
        _log.warning('removal of ${owed.serverId} stays owed', e);
        if (e is UnauthorizedException) return;
        if (e is NetworkException) return _wait(all);
        _wait([owed]);
        continue;
      } on PlatformException catch (e) {
        _log.warning('removals not asked, session not read', e);
        return _wait(all);
      }
      // A 401 is sent again with whoever is signed in by then.
      if (signedInUserId() != userId) return;
      await localRepo.settleRemoval(owed);
    }
  }

  void _wait(List<OwedRemoval> failed) {
    for (final owed in failed) {
      _failedAt[owed] = now();
    }
  }
}
