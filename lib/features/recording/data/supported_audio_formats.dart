import 'package:path/path.dart' as p;

const kSupportedAudioExtensions = <String>{'mp3', 'wav', 'm4a', 'ogg'};

const kSupportedAudioMimeTypes = <String, String>{
  'mp3': 'audio/mpeg',
  'wav': 'audio/wav',
  'm4a': 'audio/mp4',
  'ogg': 'audio/ogg',
  'webm': 'audio/webm',
};

String audioMimeTypeOf(String format) =>
    kSupportedAudioMimeTypes[format.toLowerCase()] ?? 'audio/mp4';

String audioFormatOfKey(String key) =>
    p.extension(key).replaceFirst('.', '').toLowerCase();

const kImportFileByteLimit = 2000000000;
