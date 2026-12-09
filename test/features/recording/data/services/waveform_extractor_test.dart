import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/recording/data/services/waveform_extractor.dart';

final _pcm = Int16List.fromList([
  0, 100, -200, 32767, -32768, 5, -7, 16384, 9, 1, //
]).buffer.asUint8List();

const _bars = [0.0030518509475997192, 1.0, 1.0, 0.500015259254738];

Future<bool> _decode(String command) async {
  final pcmPath = RegExp('"([^"]*)"\$').firstMatch(command)!.group(1)!;
  await File(pcmPath).writeAsBytes(_pcm);
  return true;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory dir;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('waveform');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => dir.path,
        );
  });

  tearDown(() => dir.deleteSync(recursive: true));

  test('reduces samples to the loudest of each bar', () {
    expect(binPeaks(_pcm, 4), _bars);
  });

  test('leaves the bars past the end of a short buffer flat', () {
    final short = Int16List.fromList([-300, 600]).buffer.asUint8List();

    expect(binPeaks(short, 4), [
      0.009155552842799158,
      0.018311105685598315,
      0.0,
      0.0,
    ]);
  });

  test('gives the editor the same bars from the background', () async {
    final result = await WaveformExtractor.extractPeaks(
      '${dir.path}/background.m4a',
      targetCount: 4,
      runner: _decode,
    );

    expect(result.peaks, _bars);
  });

  test('hands the reading and the reducing to the worker', () async {
    final result = await WaveformExtractor.extractPeaks(
      '${dir.path}/worker.m4a',
      targetCount: 4,
      runner: _decode,
      worker: (task, request) async => [0.25],
    );

    expect(result.peaks, [0.25]);
  });
}
