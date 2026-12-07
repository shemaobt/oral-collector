sealed class ReplaceAudioOutcome {
  const ReplaceAudioOutcome();
}

final class AudioReplaced extends ReplaceAudioOutcome {
  const AudioReplaced({
    required this.recordingId,
    required this.oldPath,
    required this.oldDurationSeconds,
    required this.oldSizeBytes,
    required this.newPath,
    required this.trashedPath,
  });

  final String recordingId;
  final String oldPath;
  final double oldDurationSeconds;
  final int oldSizeBytes;
  final String newPath;
  final String? trashedPath;
}

enum AudioRefusal { otherFormat, unreadable, declined, failed }

final class AudioRefused extends ReplaceAudioOutcome {
  const AudioRefused(this.reason);

  final AudioRefusal reason;
}
