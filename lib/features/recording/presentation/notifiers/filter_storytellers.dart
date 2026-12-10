import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../storyteller/presentation/notifiers/recent_storytellers.dart';
import 'recording_session_notifier.dart';
import 'recordings_list_notifier.dart';

typedef FilterStoryteller = ({String id, String name});

final filterStorytellersProvider =
    Provider.autoDispose<List<FilterStoryteller>>((ref) {
      if (!ref.watch(isWebPlatformProvider)) {
        final onDevice = ref.watch(recentStorytellersProvider).valueOrNull;
        return [for (final s in onDevice ?? const []) (id: s.id, name: s.name)];
      }
      final rows = [
        ...ref.watch(
          recordingsListNotifierProvider.select(
            (s) => s.unnarrowed ?? s.recordings,
          ),
        ),
      ]..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
      return {
        for (final r in rows)
          if ((r.storytellerId, r.storytellerName) case (
            final id?,
            final name?,
          ))
            (id: id, name: name),
      }.take(recentStorytellerCount).toList();
    });
