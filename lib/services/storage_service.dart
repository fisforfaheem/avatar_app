import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models/avatar.dart';
import '../platform/file_store.dart';
import 'avatar_codec.dart';
import 'web_db.dart';

/// Loads bytes for an avatar image or clip, from IndexedDB or the local file.
Future<Uint8List?> loadLibraryAsset(String key) {
  return StorageService().loadAssetBytes(key);
}

/// Saves and loads the avatar catalog, audio files, and images.
class StorageService {
  static const String _avatarsKey = 'avatars_data_v2';
  static const String _lastSyncKey = 'last_storage_sync';
  static const String _audioDirName = 'audio_files';
  static const String _imgDirName = 'avatar_images';
  static const String _backupFileName = 'avatars_backup.json';
  static const String _catalogKey = 'catalog_json';

  final Uuid _uuid;
  final Future<void> Function(String json) _writeBackup;
  final Future<String?> Function() _readBackup;

  StorageService({
    Uuid? uuid,
    Future<void> Function(String json)? writeBackup,
    Future<String?> Function()? readBackup,
  }) : _uuid = uuid ?? const Uuid(),
       _writeBackup = writeBackup ?? _writePlatformBackup,
       _readBackup = readBackup ?? _readPlatformBackup;

  /// Writes the full catalog. Throws instead of saving a partial list.
  Future<void> saveAvatars(List<Avatar> avatars) async {
    final jsonString = encodeAvatarList(avatars);
    final prefs = await SharedPreferences.getInstance();
    final saved = await prefs.setString(_avatarsKey, jsonString);
    if (!saved) {
      throw StateError('Could not write the avatar library.');
    }
    await prefs.setString(_lastSyncKey, DateTime.now().toIso8601String());
    await _writeBackup(jsonString);
  }

  /// Loads the catalog. A corrupt primary copy is replaced from the backup.
  Future<List<Avatar>> loadAvatars() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_avatarsKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        return decodeAvatarList(raw);
      } catch (e, stackTrace) {
        debugPrint('Avatar library could not be read: $e\n$stackTrace');
        final backup = await _readBackup();
        if (backup != null && backup.isNotEmpty) {
          final restored = decodeAvatarList(backup);
          await prefs.setString(_avatarsKey, backup);
          return restored;
        }
        throw StateError(
          'Avatar library is unreadable and no backup is available.',
        );
      }
    }

    final backup = await _readBackup();
    if (backup == null || backup.isEmpty) return [];
    final restored = decodeAvatarList(backup);
    await prefs.setString(_avatarsKey, backup);
    return restored;
  }

  Future<DateTime?> getLastSyncTime() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastSyncString = prefs.getString(_lastSyncKey);
      if (lastSyncString == null || lastSyncString.isEmpty) return null;
      return DateTime.parse(lastSyncString);
    } catch (e, stackTrace) {
      debugPrint('Error getting last sync time: $e\n$stackTrace');
      return null;
    }
  }

  Future<String> saveAudioFile(String fileName, Uint8List audioBytes) async {
    if (kIsWeb) {
      final key = 'audio_${_uuid.v4()}';
      await WebDbService.instance.saveAsset(key, audioBytes);
      return 'indexeddb://$key';
    }

    final saved = await saveBytesInAppDir(_audioDirName, fileName, audioBytes);
    if (saved == null) {
      throw StateError('Could not save audio file.');
    }
    return saved;
  }

  Future<void> deleteStoredAsset(String filePath) async {
    if (filePath.isEmpty) return;
    if (filePath.startsWith('indexeddb://')) {
      final key = filePath.substring('indexeddb://'.length);
      await WebDbService.instance.deleteAsset(key);
      return;
    }
    if (kIsWeb) return;
    await deleteStoredFile(filePath);
  }

  Future<String> saveAvatarImage(Uint8List imageBytes, String imageName) async {
    if (kIsWeb) {
      final key = 'image_${_uuid.v4()}';
      await WebDbService.instance.saveAsset(key, imageBytes);
      return 'indexeddb://$key';
    }

    final saved = await saveBytesInAppDir(
      _imgDirName,
      '${_uuid.v4()}_$imageName',
      imageBytes,
    );
    if (saved == null) {
      throw StateError('Could not save avatar image.');
    }
    return saved;
  }

  Future<Uint8List?> loadAssetBytes(String key) async {
    if (key.startsWith('indexeddb://')) {
      return WebDbService.instance.loadAsset(
        key.substring('indexeddb://'.length),
      );
    }
    if (kIsWeb) return null;
    return readStoredFile(key);
  }

  Future<bool> clearAllData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_avatarsKey);
      await prefs.remove(_lastSyncKey);
      if (kIsWeb) {
        await WebDbService.instance.clearAllAssets();
      } else {
        await deleteAppSubdir(_audioDirName);
        await deleteAppSubdir(_imgDirName);
        await deleteAppFile(_backupFileName);
      }
      return true;
    } catch (e, stackTrace) {
      debugPrint('Error clearing all data: $e\n$stackTrace');
      return false;
    }
  }
}

Future<void> _writePlatformBackup(String json) async {
  final bytes = Uint8List.fromList(utf8.encode(json));
  if (kIsWeb) {
    await WebDbService.instance.saveAsset(StorageService._catalogKey, bytes);
    return;
  }
  await writeAppFile(StorageService._backupFileName, bytes);
}

Future<String?> _readPlatformBackup() async {
  if (kIsWeb) {
    final bytes = await WebDbService.instance.loadAsset(
      StorageService._catalogKey,
    );
    if (bytes == null) return null;
    return utf8.decode(bytes);
  }
  return readAppFileString(StorageService._backupFileName);
}
