import 'dart:typed_data';

/// IndexedDB is only available on web. Native builds use the file store.
class WebDbService {
  WebDbService._();

  static final WebDbService instance = WebDbService._();

  Future<void> saveAsset(String key, Uint8List bytes) async {}

  Future<Uint8List?> loadAsset(String key) async => null;

  Future<void> deleteAsset(String key) async {}

  Future<void> clearAllAssets() async {}
}
