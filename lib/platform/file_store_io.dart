import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

Future<Directory> _documents() async {
  return getApplicationDocumentsDirectory();
}

String _safeName(String fileName) {
  final base = p.basename(fileName.replaceAll('\\', '/'));
  final cleaned = base.replaceAll(RegExp(r'[^A-Za-z0-9._-]+'), '_');
  if (cleaned.isEmpty || cleaned == '.' || cleaned == '..') return 'file.bin';
  return cleaned;
}

Future<String?> saveBytesInAppDir(
  String dirName,
  String fileName,
  Uint8List bytes,
) async {
  final root = await _documents();
  final dir = Directory(p.join(root.path, dirName));
  if (!await dir.exists()) {
    await dir.create(recursive: true);
  }
  final file = File(p.join(dir.path, _safeName(fileName)));
  await file.writeAsBytes(bytes, flush: true);
  return file.path;
}

Future<void> deleteStoredFile(String path) async {
  if (path.isEmpty) return;
  final file = File(path);
  if (await file.exists()) {
    await file.delete();
  }
}

Future<void> deleteAppSubdir(String dirName) async {
  final root = await _documents();
  final dir = Directory(p.join(root.path, dirName));
  if (await dir.exists()) {
    await dir.delete(recursive: true);
  }
}

Future<Uint8List?> readStoredFile(String path) async {
  if (path.isEmpty) return null;
  final file = File(path);
  if (!await file.exists()) return null;
  return file.readAsBytes();
}

Future<void> ensureAppSubdir(String dirName) async {
  final root = await _documents();
  final dir = Directory(p.join(root.path, dirName));
  if (!await dir.exists()) {
    await dir.create(recursive: true);
  }
}

Future<void> writeAppFile(String fileName, Uint8List bytes) async {
  final root = await _documents();
  final file = File(p.join(root.path, _safeName(fileName)));
  await file.writeAsBytes(bytes, flush: true);
}

Future<void> deleteAppFile(String fileName) async {
  final root = await _documents();
  final file = File(p.join(root.path, _safeName(fileName)));
  if (await file.exists()) {
    await file.delete();
  }
}

Future<String?> readAppFileString(String fileName) async {
  final root = await _documents();
  final file = File(p.join(root.path, _safeName(fileName)));
  if (!await file.exists()) return null;
  return file.readAsString();
}
