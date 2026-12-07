import 'package:flutter/material.dart';

import '../models/avatar_icons.dart';

/// Stable storage key for an [IconData] from [predefinedAvatarIcons].
String iconStorageKey(IconData icon) {
  return '${icon.codePoint}:${icon.fontFamily ?? ''}:${icon.fontPackage ?? ''}';
}

/// Restores an icon saved by [iconStorageKey], including the older `null` token.
IconData iconFromStorageKey(String? key) {
  if (key == null || key.isEmpty) return Icons.person;

  for (final icon in predefinedAvatarIcons) {
    if (iconStorageKey(icon) == key) return icon;
    final legacy =
        '${icon.codePoint}:${icon.fontFamily ?? 'null'}:${icon.fontPackage ?? 'null'}';
    if (legacy == key) return icon;
  }
  return Icons.person;
}
