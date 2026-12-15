import 'dart:math';

const int _maxAacBitRate = 128000;
const double _aacBitsPerSample = 3.5;

class AudioFormat {
  const AudioFormat({required this.sampleRate, required this.channels});

  final int sampleRate;
  final int channels;

  int get aacBitRate =>
      min(_maxAacBitRate, (_aacBitsPerSample * sampleRate * channels).round());
}

typedef AudioFormatReader = Future<AudioFormat?> Function(String path);

Future<int> readAacBitRate(String path, AudioFormatReader readFormat) async {
  final format = await readFormat(path);
  if (format == null) throw Exception('Could not read the audio of $path');
  return format.aacBitRate;
}
