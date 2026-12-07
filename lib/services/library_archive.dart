import 'dart:convert';
import 'dart:typed_data';

import '../models/avatar.dart';
import 'avatar_codec.dart';

/// A portable snapshot of avatars plus the bytes for their images and clips.
class DecodedLibrary {
  DecodedLibrary({
    required this.avatars,
    required this.audioByUrl,
    required this.imageByPath,
  });

  final List<Avatar> avatars;
  final Map<String, Uint8List> audioByUrl;
  final Map<String, Uint8List> imageByPath;
}

/// Writes one JSON document. Audio and images are base64 so the file stands alone.
String encodeLibrary({
  required List<Avatar> avatars,
  required Map<String, Uint8List> audioByUrl,
  required Map<String, Uint8List> imageByPath,
}) {
  final encoded =
      avatars.map((avatar) {
        final json = avatarToJson(avatar);
        final image =
            avatar.imagePath == null ? null : imageByPath[avatar.imagePath];
        if (image != null) {
          json['imageBase64'] = base64Encode(image);
        }
        final voices = json['voices'];
        if (voices is List) {
          for (var i = 0; i < avatar.voices.length && i < voices.length; i++) {
            final voiceJson = voices[i];
            if (voiceJson is! Map<String, dynamic>) continue;
            final audio = audioByUrl[avatar.voices[i].audioUrl];
            if (audio != null) {
              voiceJson['audioBase64'] = base64Encode(audio);
            }
          }
        }
        return json;
      }).toList();

  return jsonEncode({'version': 1, 'avatars': encoded});
}

/// Reads a document written by [encodeLibrary].
DecodedLibrary decodeLibrary(String raw) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map) {
    throw const FormatException('Library file is not an object.');
  }
  if (decoded['version'] != 1) {
    throw const FormatException('Unsupported library version.');
  }
  final list = decoded['avatars'];
  if (list is! List) {
    throw const FormatException('Library file is missing avatars.');
  }

  final avatars = <Avatar>[];
  final audioByUrl = <String, Uint8List>{};
  final imageByPath = <String, Uint8List>{};

  for (final item in list) {
    if (item is! Map) {
      throw const FormatException('Avatar entry is not an object.');
    }
    final map = Map<String, dynamic>.from(item);
    final avatar = avatarFromJson(map);
    avatars.add(avatar);

    final imageBase64 = map['imageBase64'];
    if (imageBase64 is String && avatar.imagePath != null) {
      imageByPath[avatar.imagePath!] = base64Decode(imageBase64);
    }

    final voices = map['voices'];
    if (voices is List) {
      for (final voice in voices) {
        if (voice is! Map) continue;
        final url = voice['audioUrl'];
        final audioBase64 = voice['audioBase64'];
        if (url is String && url.isNotEmpty && audioBase64 is String) {
          audioByUrl[url] = base64Decode(audioBase64);
        }
      }
    }
  }

  return DecodedLibrary(
    avatars: avatars,
    audioByUrl: audioByUrl,
    imageByPath: imageByPath,
  );
}
