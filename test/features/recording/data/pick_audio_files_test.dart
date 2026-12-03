import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/recording/data/pick_audio_files.dart';

class _Picker extends FilePicker {
  FileType? type;
  List<String>? extensions;
  bool? multiple;

  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    bool allowCompression = true,
    int compressionQuality = 30,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async {
    this.type = type;
    extensions = allowedExtensions;
    multiple = allowMultiple;
    return null;
  }
}

void main() {
  for (final (platform, type, extensions) in [
    (TargetPlatform.android, FileType.any, null),
    (TargetPlatform.iOS, FileType.custom, ['mp3', 'wav', 'm4a', 'ogg']),
  ]) {
    test('what the picker is asked on ${platform.name}', () async {
      debugDefaultTargetPlatformOverride = platform;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final picker = _Picker();
      FilePicker.platform = picker;

      await pickAudioFilesFromDevice(allowMultiple: true);

      expect(picker.type, type);
      expect(picker.extensions, extensions);
      expect(picker.multiple, isTrue);
    });
  }
}
