import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import 'recording_player_notifier.dart';

final trimPlayerProvider = Provider.autoDispose.family<AudioPlayer, String>((
  ref,
  recordingId,
) {
  final player = ref.read(audioPlayerFactoryProvider)();
  ref.onDispose(player.dispose);
  return player;
});
