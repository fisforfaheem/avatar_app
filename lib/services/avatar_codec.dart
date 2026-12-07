import 'dart:convert';

import '../models/avatar.dart';
import '../utils/icon_codec.dart';

/// Encodes the avatar list. Throws if any avatar cannot be encoded.
String encodeAvatarList(List<Avatar> avatars) {
  return jsonEncode(avatars.map(avatarToJson).toList());
}

/// Decodes an avatar list. Throws if the JSON is corrupt or an entry is invalid.
List<Avatar> decodeAvatarList(String raw) {
  final decoded = jsonDecode(raw);
  if (decoded is! List) {
    throw const FormatException('Avatar library is not a list.');
  }
  return decoded.map((item) {
    if (item is! Map) {
      throw const FormatException('Avatar entry is not an object.');
    }
    return avatarFromJson(Map<String, dynamic>.from(item));
  }).toList();
}

Map<String, dynamic> avatarToJson(Avatar avatar) {
  return {
    'id': avatar.id,
    'name': avatar.name,
    'color': avatar.color,
    'icon': iconStorageKey(avatar.icon),
    'voices': avatar.voices.map(voiceToJson).toList(),
    'imagePath': avatar.imagePath,
  };
}

Avatar avatarFromJson(Map<String, dynamic> json) {
  final voices = <Voice>[];
  final rawVoices = json['voices'];
  if (rawVoices is List) {
    for (final voiceJson in rawVoices) {
      if (voiceJson is! Map) {
        throw const FormatException('Voice entry is not an object.');
      }
      voices.add(voiceFromJson(Map<String, dynamic>.from(voiceJson)));
    }
  }

  return Avatar(
    id: json['id'] as String? ?? 'missing_id',
    name: json['name'] as String? ?? 'Unnamed Avatar',
    color: json['color'] as String?,
    icon: iconFromStorageKey(json['icon'] as String?),
    voices: voices,
    imagePath: json['imagePath'] as String?,
  );
}

Map<String, dynamic> voiceToJson(Voice voice) {
  return {
    'id': voice.id,
    'name': voice.name,
    'audioUrl': voice.audioUrl,
    'duration': voice.duration.inMilliseconds,
    'createdAt': voice.createdAt.toIso8601String(),
    'category': voice.category,
    'playCount': voice.playCount,
    'lastPlayed': voice.lastPlayed?.toIso8601String(),
    'color': voice.color,
  };
}

Voice voiceFromJson(Map<String, dynamic> json) {
  return Voice(
    id: json['id'] as String? ?? 'missing_id',
    name: json['name'] as String? ?? 'Unnamed Voice',
    audioUrl: json['audioUrl'] as String? ?? '',
    duration: Duration(milliseconds: (json['duration'] as num?)?.toInt() ?? 0),
    createdAt:
        json['createdAt'] is String
            ? (DateTime.tryParse(json['createdAt'] as String) ??
                DateTime.now())
            : DateTime.now(),
    category: json['category'] as String? ?? 'Uncategorized',
    playCount: (json['playCount'] as num?)?.toInt() ?? 0,
    lastPlayed:
        json['lastPlayed'] is String
            ? DateTime.tryParse(json['lastPlayed'] as String)
            : null,
    color: json['color'] as String?,
  );
}
