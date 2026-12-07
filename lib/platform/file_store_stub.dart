import 'dart:typed_data';

Future<String?> saveBytesInAppDir(
  String dirName,
  String fileName,
  Uint8List bytes,
) async {
  return null;
}

Future<void> deleteStoredFile(String path) async {}

Future<void> deleteAppSubdir(String dirName) async {}

Future<Uint8List?> readStoredFile(String path) async => null;

Future<void> ensureAppSubdir(String dirName) async {}

Future<void> writeAppFile(String fileName, Uint8List bytes) async {}

Future<void> deleteAppFile(String fileName) async {}

Future<String?> readAppFileString(String fileName) async => null;
