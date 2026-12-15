import 'audio_format.dart';

typedef FFmpegRunner = Future<bool> Function(String command);

Future<bool> executeFFmpegCommand(String command) async {
  throw UnsupportedError('FFmpeg is not available on web');
}

Future<bool> compressToM4a(String inputPath, String outputPath) async {
  throw UnsupportedError('FFmpeg is not available on web');
}

Future<AudioFormat?> readAudioFormat(String path) async {
  throw UnsupportedError('FFmpeg is not available on web');
}
