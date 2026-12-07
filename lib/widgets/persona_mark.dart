import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../config/theme_config.dart';
import '../services/web_db_service.dart';
import 'future_asset_builder.dart';

/// 40px photo or monogram with a 2px persona-color ring.
class PersonaMark extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String? imagePath;
  final Uint8List? imageBytes;
  final String? name;
  final double size;

  const PersonaMark({
    super.key,
    required this.color,
    required this.icon,
    this.imagePath,
    this.imageBytes,
    this.name,
    this.size = 40,
  });

  String get _monogram {
    final raw = (name ?? '').trim();
    if (raw.isEmpty) return '';
    final parts = raw.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '';
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final inner = size - 4;

    Widget content;
    if (imageBytes != null) {
      content = Image.memory(
        imageBytes!,
        fit: BoxFit.cover,
        width: inner,
        height: inner,
      );
    } else if (imagePath != null && imagePath!.isNotEmpty) {
      content = ClipOval(
        child: FutureAssetBuilder(
          assetKey: imagePath!,
          loader: (key) async {
            if (key.startsWith('indexeddb://')) {
              final dbKey = key.substring('indexeddb://'.length);
              return WebDbService.instance.loadAsset(dbKey);
            }
            if (kIsWeb) {
              return null;
            }
            return File(key).readAsBytes();
          },
          loadingWidget: _fallback(theme, inner),
          errorWidget: _fallback(theme, inner),
          builder: (context, data) {
            if (data == null) {
              return _fallback(theme, inner);
            }
            return Image.memory(
              data,
              fit: BoxFit.cover,
              width: inner,
              height: inner,
            );
          },
        ),
      );
    } else {
      content = _fallback(theme, inner);
    }

    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 2),
      ),
      child: ClipOval(child: content),
    );
  }

  Widget _fallback(ThemeData theme, double inner) {
    final monogram = _monogram;
    return Container(
      width: inner,
      height: inner,
      color: color.withAlpha(38),
      alignment: Alignment.center,
      child:
          monogram.isNotEmpty
              ? Text(
                monogram,
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontWeight: FontWeight.w600,
                  fontSize: inner * 0.38,
                  letterSpacing: 0,
                  color: color,
                ),
              )
              : Icon(icon, size: inner * 0.48, color: color),
    );
  }
}
