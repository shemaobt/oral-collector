import 'dart:io';
import 'dart:typed_data';

Future<bool> fileExists(String path) => File(path).exists();

Future<int> fileLength(String path) => File(path).length();

Future<Uint8List> readFileBytes(String path) => File(path).readAsBytes();

Future<void> writeFileBytes(String path, Uint8List bytes) =>
    File(path).writeAsBytes(bytes);

Future<void> deleteFile(String path) async {
  final f = File(path);
  if (await f.exists()) await f.delete();
}

Future<List<String>> listStoredKeys() => throw UnsupportedError(
  'listStoredKeys is web-only; native audio lives in directories, '
  'list those instead',
);

Future<void> copyFile(String from, String to) =>
    File(from).copy(to).then((_) {});

Future<void> createDir(String path) => Directory(path).create(recursive: true);

Future<bool> dirExists(String path) => Directory(path).exists();

Future<Uint8List> readFileChunk(String path, int offset, int length) async {
  final raf = await File(path).open(mode: FileMode.read);
  try {
    await raf.setPosition(offset);
    return await raf.read(length);
  } finally {
    await raf.close();
  }
}

bool get isAndroidPlatform => Platform.isAndroid;

bool get isIOSPlatform => Platform.isIOS;

Future<bool> keepsTestFile() async => true;

String get operatingSystemVersion => Platform.operatingSystemVersion;
