import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:idb_shim/idb.dart' show DatabaseError;
import 'package:just_audio/just_audio.dart';
import 'package:logging/logging.dart';

import '../../data/providers.dart';
import '../../data/services/audio_path_resolver.dart';
import '../../data/services/audio_probe.dart'
    show createPlayableBlobUrl, revokePlayableBlobUrl;
import '../../data/supported_audio_formats.dart';
import 'recording_player_state.dart';

final audioPlayerFactoryProvider = Provider<AudioPlayer Function()>(
  (_) => AudioPlayer.new,
);

final audioPathResolverProvider = Provider<Future<String?> Function(String)>(
  (_) => resolveRecordingPath,
);

final playableUrlProvider = Provider<String Function(Uint8List, String)>(
  (_) => createPlayableBlobUrl,
);

bool _isAtEnd(AudioPlayer player, Duration position) {
  final length = player.duration;
  return length == null ||
      position >= length - const Duration(milliseconds: 500);
}

bool hasPlayedToEnd(AudioPlayer player) =>
    player.playerState.processingState == ProcessingState.completed;

final recordingPlayerProvider = NotifierProvider.autoDispose
    .family<RecordingPlayerNotifier, RecordingPlayerState, String>(
      RecordingPlayerNotifier.new,
    );

class RecordingPlayerNotifier
    extends AutoDisposeFamilyNotifier<RecordingPlayerState, String> {
  static final _log = Logger('RecordingPlayerNotifier');

  late final AudioPlayer _player;
  String? _lastKey;
  String? _playingFile;
  Future<void>? _inFlight;
  bool _disposed = false;

  @override
  RecordingPlayerState build(String arg) {
    _player = ref.read(audioPlayerFactoryProvider)();
    // Riverpod 2.6.1 has no ref.mounted; flag dispose so post-await writes can
    // bail instead of mutating a disposed (autoDispose) notifier.
    ref.onDispose(() {
      _disposed = true;
      _player.dispose();
    });
    return const RecordingPlayerState();
  }

  // Exposed as a method (not a field) so the widget can build StreamBuilders on
  // the player's position/duration/playerState streams without tripping
  // avoid_public_notifier_properties.
  AudioPlayer audioPlayer() => _player;

  Future<void> load({String? filePath, String? url}) async {
    if (filePath != null && filePath == _playingFile && state.hasAudio) return;
    final key = '${filePath ?? ''}|${url ?? ''}';

    if (_lastKey == key) {
      if (_inFlight != null) return _inFlight;
      if (state.hasAudio || state.errorKind != null) return;
    }
    _lastKey = key;

    final future = _doLoad(filePath: filePath, url: url);
    _inFlight = future;
    try {
      await future;
    } finally {
      if (identical(_inFlight, future)) _inFlight = null;
    }
  }

  Future<void> _doLoad({String? filePath, String? url}) async {
    final hasFilePath = filePath != null && filePath.isNotEmpty;
    final hasUrl = url != null && url.isNotEmpty;

    state = const RecordingPlayerState(isLoading: true);
    _playingFile = null;

    if (!hasFilePath && !hasUrl) {
      state = const RecordingPlayerState(isLoading: false, hasAudio: false);
      return;
    }

    try {
      if (hasFilePath) {
        final resolver = ref.read(audioPathResolverProvider);
        final resolved = await resolver(filePath);
        if (_disposed) return;
        if (resolved != null) {
          await _player.setFilePath(resolved);
          if (_disposed) return;
          _playingFile = filePath;
          state = const RecordingPlayerState(isLoading: false, hasAudio: true);
          return;
        }
        if (hasUrl) {
          await _player.setUrl(url);
          if (_disposed) return;
          state = const RecordingPlayerState(isLoading: false, hasAudio: true);
          return;
        }
        state = const RecordingPlayerState(
          isLoading: false,
          hasAudio: false,
          errorKind: RecordingPlayerError.fileNotFound,
        );
        return;
      }
      await _player.setUrl(url!);
      if (_disposed) return;
      state = const RecordingPlayerState(isLoading: false, hasAudio: true);
    } on Object catch (e, st) {
      if (_disposed) return;
      _log.warning('load failed', e, st);
      state = const RecordingPlayerState(
        isLoading: false,
        hasAudio: false,
        errorKind: RecordingPlayerError.loadFailed,
      );
    }
  }

  Future<void> loadFiles(List<String> paths) async {
    state = const RecordingPlayerState(isLoading: true);
    _playingFile = null;
    try {
      await _player.setAudioSource(
        ConcatenatingAudioSource(
          children: [for (final path in paths) AudioSource.file(path)],
        ),
      );
      if (_disposed) return;
      state = RecordingPlayerState(
        isLoading: false,
        hasAudio: paths.isNotEmpty,
      );
    } on Object catch (e, st) {
      if (_disposed) return;
      _log.warning('load failed', e, st);
      state = const RecordingPlayerState(
        isLoading: false,
        hasAudio: false,
        errorKind: RecordingPlayerError.loadFailed,
      );
    }
  }

  Future<void> loadStored(String key) async {
    final Uint8List bytes;
    try {
      bytes = await ref.read(readFileBytesProvider)(key);
    } on DatabaseError catch (e, st) {
      if (_disposed) return;
      _log.warning('storage read failed', e, st);
      state = const RecordingPlayerState(
        isLoading: false,
        hasAudio: false,
        errorKind: RecordingPlayerError.loadFailed,
      );
      return;
    }
    if (_disposed) return;
    if (bytes.isEmpty) {
      state = const RecordingPlayerState(
        isLoading: false,
        hasAudio: false,
        errorKind: RecordingPlayerError.fileNotFound,
      );
      return;
    }
    final url = ref.read(playableUrlProvider)(
      bytes,
      audioMimeTypeOf(audioFormatOfKey(key)),
    );
    ref.onDispose(() => revokePlayableBlobUrl(url));
    await load(url: url);
  }

  Future<void> _reloadAt(Duration position, {int? index}) async {
    await _player.pause();
    await _player.setAudioSource(
      _player.audioSource!,
      initialIndex: index,
      initialPosition: position,
    );
  }

  Future<void> togglePlay() async {
    if (hasPlayedToEnd(_player)) {
      await _reloadAt(Duration.zero, index: 0);
      await _player.play();
    } else if (_player.playerState.playing) {
      await _player.pause();
    } else {
      await _player.play();
    }
  }

  Future<void> seek(Duration position) async {
    if (!hasPlayedToEnd(_player)) return _player.seek(position);
    if (_isAtEnd(_player, position)) return;
    await _reloadAt(position, index: _player.currentIndex);
  }

  Future<void> stop() async {
    await _player.stop();
  }
}
