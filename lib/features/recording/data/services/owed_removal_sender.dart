import 'package:flutter/services.dart' show PlatformException;
import 'package:logging/logging.dart';

import '../../../../core/database/app_database.dart' show OwedRemoval;
import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/error_boundary.dart';
import '../../domain/repositories/recording_api_repository.dart';
import '../repositories/local_recording_repository.dart';

/// Asks the server to remove the originals of the splits the signed-in person
/// made on this phone, and forgets each one the server settles.
class OwedRemovalSender {
  static final _log = Logger('OwedRemovalSender');
  static const _waitAfterAnswer = Duration(minutes: 15);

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
  final _answeredAt = <OwedRemoval, DateTime>{};

  /// Whether a removal is worth a pass of its own. One the server has just
  /// failed waits, but a pass started by anything else still asks for it.
  Future<bool> hasDue(String userId) async =>
      (await localRepo.owedRemovalsOf(userId)).any((owed) {
        final at = _answeredAt[owed];
        return at == null || now().difference(at).abs() >= _waitAfterAnswer;
      });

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
        if (e is! TimeoutException) _answeredAt[owed] = now();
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
