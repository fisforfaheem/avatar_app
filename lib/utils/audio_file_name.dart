import 'package:uuid/uuid.dart';

const _allowedExtensions = {'mp3', 'wav', 'ogg', 'm4a', 'mpeg', 'aac', 'flac'};

/// Builds a unique file name that keeps the source extension.
String audioStorageFileName({
  required String displayName,
  String? originalFileName,
}) {
  final extension = audioFileExtension(originalFileName ?? displayName);
  var base = displayName.trim();
  final dotted = '.$extension';
  if (base.toLowerCase().endsWith(dotted)) {
    base = base.substring(0, base.length - dotted.length);
  }
  final safe = base
      .replaceAll(RegExp(r'[^A-Za-z0-9._-]+'), '_')
      .replaceAll(RegExp(r'_+'), '_')
      .replaceAll(RegExp(r'^_|_$'), '');
  final stem = safe.isEmpty ? 'voice' : safe;
  return '${const Uuid().v4()}_$stem.$extension';
}

/// Lowercase extension from a file name, or `mp3` when it is missing or unsafe.
String audioFileExtension(String? fileName) {
  if (fileName == null || fileName.isEmpty || fileName == 'placeholder') {
    return 'mp3';
  }
  final slash = fileName.replaceAll('\\', '/');
  final base = slash.split('/').last;
  final dot = base.lastIndexOf('.');
  if (dot <= 0 || dot == base.length - 1) return 'mp3';
  final raw = base.substring(dot + 1).toLowerCase();
  if (!_allowedExtensions.contains(raw)) return 'mp3';
  return raw == 'mpeg' ? 'mp3' : raw;
}
