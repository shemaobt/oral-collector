import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

Future<List<double>> averageRim(String path) async {
  final codec = await ui.instantiateImageCodec(File(path).readAsBytesSync());
  final image = (await codec.getNextFrame()).image;
  final pixels = (await image.toByteData())!;
  final side = image.width;
  final last = side - 1;
  final rim = [
    for (var i = 0; i < side; i++) ...[(i, 0), (i, last), (0, i), (last, i)],
  ];
  return [
    for (var channel = 0; channel < 3; channel++)
      rim
              .map((p) => pixels.getUint8((p.$2 * side + p.$1) * 4 + channel))
              .reduce((a, b) => a + b) /
          rim.length,
  ];
}

void main() {
  test(
    'the iPhone names the app Oral Collector, under the icon and inside',
    () {
      final plist = File('ios/Runner/Info.plist').readAsStringSync();
      String? valueOf(String key) => RegExp(
        '<key>$key</key>\\s*<string>(.*)</string>',
      ).firstMatch(plist)?.group(1);

      expect(valueOf('CFBundleDisplayName'), 'Oral Collector');
      expect(valueOf('CFBundleName'), 'Oral Collector');
    },
  );

  for (final (name, drawing) in [
    (
      'Android',
      'android/app/src/main/res/drawable-xxxhdpi/ic_launcher_foreground.png',
    ),
    (
      'iPhone',
      'ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png',
    ),
  ]) {
    testWidgets('behind the Android icon is the cream of the $name drawing', (
      tester,
    ) async {
      final hex = RegExp('name="ic_launcher_background">#([0-9A-F]{6})<')
          .firstMatch(
            File(
              'android/app/src/main/res/values/colors.xml',
            ).readAsStringSync(),
          )!
          .group(1)!;

      final rim = (await tester.runAsync(() => averageRim(drawing)))!;

      for (final (channel, average) in rim.indexed) {
        final behind = int.parse(
          hex.substring(channel * 2, channel * 2 + 2),
          radix: 16,
        );
        expect(
          behind,
          closeTo(average, 2),
          reason: 'channel $channel of #$hex',
        );
      }
    });
  }
}
