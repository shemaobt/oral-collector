import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/auth/auth_notifier.dart';
import '../../../sync/presentation/notifiers/sync_notifier.dart';
import '../../data/providers.dart';
import '../../data/shown_to.dart';

final splitOriginTitleProvider = FutureProvider.autoDispose
    .family<String?, String>((ref, id) async {
      final viewer = ref.watch(
        authNotifierProvider.select((s) => s.currentUser?.id),
      );
      final isOnline = ref.watch(
        syncNotifierProvider.select((s) => s.isOnline),
      );
      if (!kIsWeb) {
        final local = ref.read(localRecordingRepositoryProvider);
        final row =
            await local.getRecordingById(id) ??
            await local.getRecordingByServerId(id);
        if (row != null && shownTo(row, viewer)) return row.title;
      }
      if (!isOnline) return null;
      final server = await ref
          .read(recordingApiRepositoryProvider)
          .getRecording(id);
      return server.title;
    });
