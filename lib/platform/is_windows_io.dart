import 'dart:io' show Platform;

/// True only on Windows desktop builds.
bool get isWindowsDesktop => Platform.isWindows;
