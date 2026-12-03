import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

import 'supported_audio_formats.dart';

Future<FilePickerResult?> pickAudioFilesFromDevice({
  required bool allowMultiple,
}) {
  // Android filters by the type it guesses for an extension and greys out
  // every .m4a, so it offers any file and the caller checks what was chosen.
  final anyFile = defaultTargetPlatform == TargetPlatform.android;
  return FilePicker.platform.pickFiles(
    type: anyFile ? FileType.any : FileType.custom,
    allowedExtensions: anyFile ? null : kSupportedAudioExtensions.toList(),
    allowMultiple: allowMultiple,
    withData: false,
  );
}
