import 'dart:io';

import 'package:oral_collector/core/platform/ffmpeg_ops.dart';

Future<bool> runSystemFFmpeg(String command) async {
  final result = await Process.run('sh', [
    '-c',
    'ffmpeg -hide_banner -loglevel error $command',
  ]);
  return result.exitCode == 0;
}

Future<void> writeToneM4a(
  String path, {
  required int seconds,
  int sampleRate = 16000,
  int channels = 1,
}) async {
  final ok = await runSystemFFmpeg(
    '-y -f lavfi -i "sine=frequency=440:duration=$seconds" '
    '-ac $channels -ar $sampleRate -c:a aac -b:a 128k "$path"',
  );
  if (!ok) throw StateError('could not generate $path');
}

Future<void> writeToneMp3(String path, {required int seconds}) async {
  final ok = await runSystemFFmpeg(
    '-y -f lavfi -i "sine=frequency=440:duration=$seconds" '
    '-ac 1 -ar 16000 -c:a libmp3lame -b:a 64k "$path"',
  );
  if (!ok) throw StateError('could not generate $path');
}

Future<double> measuredDurationSeconds(String path) async {
  final result = await Process.run('ffprobe', [
    '-v',
    'error',
    '-show_entries',
    'format=duration',
    '-of',
    'csv=p=0',
    path,
  ]);
  return double.parse((result.stdout as String).trim());
}

Future<double> measuredMeanVolumeDb(String path) async {
  final result = await Process.run('ffmpeg', [
    '-hide_banner',
    '-i',
    path,
    '-af',
    'volumedetect',
    '-f',
    'null',
    '-',
  ]);
  final match = RegExp(
    r'mean_volume: (-?[\d.]+) dB',
  ).firstMatch(result.stderr as String);
  if (match == null) throw StateError('no volume measured for $path');
  return double.parse(match.group(1)!);
}

const loudVoice =
    "aevalsrc='0.54*(2*mod(t*(130+25*sin(2*PI*3*t)),1)-1)':s=16000,"
    'tremolo=f=4:d=0.8';

Future<void> writeLoudVoice(String path, {required int seconds}) async {
  final ok = await runSystemFFmpeg(
    '-y -f lavfi -i "$loudVoice" -t $seconds -ac 1 -ar 16000 "$path"',
  );
  if (!ok) throw StateError('could not generate $path');
}

Future<int> largestFrameBytes(String path) async {
  final result = await Process.run('ffprobe', [
    '-v',
    'error',
    '-select_streams',
    'a',
    '-show_entries',
    'packet=size',
    '-of',
    'csv=p=0',
    path,
  ]);
  return (result.stdout as String)
      .split('\n')
      .map((line) => int.tryParse(line.split(',').first.trim()))
      .whereType<int>()
      .reduce((a, b) => a > b ? a : b);
}

Future<AudioFormat?> readSystemAudioFormat(String path) async {
  final result = await Process.run('ffprobe', [
    '-v',
    'error',
    '-select_streams',
    'a:0',
    '-show_entries',
    'stream=sample_rate,channels',
    '-of',
    'csv=p=0',
    path,
  ]);
  final fields = (result.stdout as String).trim().split(',');
  if (result.exitCode != 0 || fields.length < 2) return null;
  final sampleRate = int.tryParse(fields[0]);
  final channels = int.tryParse(fields[1]);
  if (sampleRate == null || channels == null) return null;
  return AudioFormat(sampleRate: sampleRate, channels: channels);
}

Future<int> measuredBitRate(String path) async {
  final result = await Process.run('ffprobe', [
    '-v',
    'error',
    '-select_streams',
    'a:0',
    '-show_entries',
    'stream=bit_rate',
    '-of',
    'csv=p=0',
    path,
  ]);
  return int.parse((result.stdout as String).trim());
}
