import 'dart:async';

import 'package:just_audio/just_audio.dart';

import 'trim_editor_state.dart';

Future<bool> seekToWhatStays(AudioPlayer player, TrimEditorState state) async {
  final from =
      state.staysFrom(player.position) ?? state.staysFrom(Duration.zero);
  if (from == null) return false;
  if (from != player.position) await player.seek(from);
  return true;
}

StreamSubscription<Duration> watchPlayhead(
  AudioPlayer player,
  void Function(Duration) onPosition,
) => player
    .createPositionStream(
      minPeriod: const Duration(milliseconds: 20),
      maxPeriod: const Duration(milliseconds: 20),
    )
    .listen(onPosition);

Duration? keepToWhatStays(
  AudioPlayer player,
  TrimEditorState state,
  Duration position,
) {
  if (!player.playing) return null;
  final from = state.staysFrom(position);
  if (from == position) return null;
  if (from != null) {
    unawaited(player.seek(from));
    return null;
  }
  final stop = state.lastKeptEnd;
  unawaited(player.pause());
  unawaited(player.seek(stop));
  return stop;
}
