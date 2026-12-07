import 'dart:io';

import 'package:flutter/foundation.dart';

/// Windows checks for a virtual-cable style playback device.
class AudioRoutingUtil {
  static Future<bool> isVirtualAudioCableInstalled() async {
    if (!Platform.isWindows) return false;
    try {
      final result = await Process.run('powershell', [
        '-command',
        'Get-WmiObject Win32_SoundDevice | Select-Object -ExpandProperty Name',
      ]);
      final output = result.stdout.toString().toLowerCase();
      return output.contains('cable') ||
          output.contains('virtual') ||
          output.contains('voicemeeter') ||
          output.contains('vac');
    } catch (e) {
      debugPrint('Error checking virtual audio cable: $e');
      return false;
    }
  }

  static Future<bool> isCallCenterSoftwareRunning() async {
    if (!Platform.isWindows) return false;
    try {
      final result = await Process.run('tasklist', []);
      final output = result.stdout.toString().toLowerCase();
      return output.contains('vici') ||
          output.contains('zoiper') ||
          output.contains('3cxphone') ||
          output.contains('softphone') ||
          output.contains('microsip');
    } catch (e) {
      debugPrint('Error checking call center software: $e');
      return false;
    }
  }

  static Future<String?> getCurrentAudioDevice() async {
    if (!Platform.isWindows) return null;
    try {
      final result = await Process.run('powershell', [
        '-command',
        'Get-WmiObject Win32_SoundDevice | Select-Object -First 1 -ExpandProperty Name',
      ]);
      final output = result.stdout.toString().trim();
      if (output.isEmpty) return 'Unknown audio device';
      return output;
    } catch (e) {
      debugPrint('Error getting current audio device: $e');
      return null;
    }
  }
}
