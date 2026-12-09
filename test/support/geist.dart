import 'dart:io';

import 'package:flutter/services.dart';

Future<void> loadGeist() async {
  final bytes = File('assets/fonts/Geist-Medium.ttf').readAsBytesSync();
  await (FontLoader(
    'Geist',
  )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
}
