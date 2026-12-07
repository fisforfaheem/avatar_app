import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:window_manager/legacy.dart';

/// Sizes and shows the native desktop window. Not compiled for web.
Future<void> configureDesktopWindow() async {
  if (!(Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
    return;
  }

  await windowManager.ensureInitialized();

  const windowOptions = WindowOptions(
    size: Size(1280, 720),
    center: true,
    backgroundColor: Colors.transparent,
    skipTaskbar: false,
    titleBarStyle: TitleBarStyle.normal,
    title: 'Voice Avatar Hub',
    minimumSize: Size(800, 600),
  );

  await windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
  });
}
