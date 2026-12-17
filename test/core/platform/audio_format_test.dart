import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/platform/audio_format.dart';

void main() {
  test('the bit rate follows the source, never above 128k', () {
    int rate(int sampleRate, int channels) =>
        AudioFormat(sampleRate: sampleRate, channels: channels).aacBitRate;

    expect(rate(8000, 1), 28000);
    expect(rate(8000, 2), 56000);
    expect(rate(16000, 1), 56000);
    expect(rate(22050, 1), 77175);
    expect(rate(32000, 1), 112000);
    expect(rate(44100, 1), 128000);
    expect(rate(44100, 2), 128000);
  });
}
