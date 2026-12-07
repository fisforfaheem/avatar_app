/// Windows device checks are not compiled for web.
class AudioRoutingUtil {
  static Future<bool> isVirtualAudioCableInstalled() async => false;

  static Future<bool> isCallCenterSoftwareRunning() async => false;

  static Future<String?> getCurrentAudioDevice() async => null;
}
