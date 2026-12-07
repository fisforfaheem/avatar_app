import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:avatar_app/models/avatar.dart';
import 'package:avatar_app/providers/avatar_provider.dart';
import 'package:avatar_app/services/library_archive.dart';
import 'package:avatar_app/services/storage_service.dart';
import 'package:avatar_app/utils/audio_file_name.dart';
import 'package:avatar_app/utils/clip_transport.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory documents;

  setUp(() {
    documents = Directory.systemTemp.createTempSync('avatar_hub_test');
    PathProviderPlatform.instance = _FakeDocumentsDirectory(documents.path);
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() {
    if (documents.existsSync()) {
      documents.deleteSync(recursive: true);
    }
  });

  test('clearing an avatar image removes the stored path', () {
    final avatar = Avatar(name: 'A', imagePath: 'pic.png');

    expect(avatar.copyWith(imagePath: null).imagePath, isNull);
    expect(avatar.copyWith(name: 'B').imagePath, 'pic.png');
  });

  test('clearing voice bytes and color removes them', () {
    final voice = Voice(
      name: 'Hi',
      audioUrl: 'a.mp3',
      audioBytes: Uint8List.fromList([1, 2, 3]),
      color: 'blue',
    );

    final cleared = voice.copyWith(audioUrl: 'saved.wav', audioBytes: null);

    expect(cleared.audioBytes, isNull);
    expect(cleared.audioUrl, 'saved.wav');
    expect(voice.copyWith(color: null).color, isNull);
    expect(voice.copyWith(name: 'Hello').audioBytes, isNotNull);
    expect(voice.copyWith(name: 'Hello').color, 'blue');
  });

  test('a chosen icon survives save and load', () async {
    final storage = StorageService();
    final avatar = Avatar(
      id: 'scout',
      name: 'Scout',
      icon: Icons.sports_esports,
    );

    await storage.saveAvatars([avatar]);
    final loaded = await storage.loadAvatars();

    expect(loaded.single.icon, Icons.sports_esports);
  });

  test('legacy icon keys for the full picker still restore', () async {
    final icon = Icons.face_2;
    final legacy =
        '${icon.codePoint}:${icon.fontFamily ?? 'null'}:${icon.fontPackage ?? 'null'}';
    final json = jsonEncode([
      {
        'id': '1',
        'name': 'A',
        'color': 'blue',
        'icon': legacy,
        'voices': <Map<String, dynamic>>[],
      },
    ]);
    SharedPreferences.setMockInitialValues({'avatars_data_v2': json});

    final loaded = await StorageService().loadAvatars();

    expect(loaded.single.icon, Icons.face_2);
  });

  test('audio file names keep the source extension and do not collide', () {
    final first = audioStorageFileName(
      displayName: 'Hello/There',
      originalFileName: 'clips/hello.wav',
    );
    final second = audioStorageFileName(
      displayName: 'Hello/There',
      originalFileName: 'clips/hello.wav',
    );

    expect(first, endsWith('.wav'));
    expect(first.contains('/'), isFalse);
    expect(first.contains('..'), isFalse);
    expect(first, isNot(second));
  });

  test('uploaded wav bytes are stored as wav and then dropped from memory', () async {
    final provider = AvatarProvider();
    await provider.ready;
    final avatar = await provider.addAvatar('A');
    await provider.addVoiceToAvatar(
      avatar.id,
      Voice(
        name: 'Hello/There',
        audioUrl: 'clips/hello.wav',
        audioBytes: Uint8List.fromList([1, 2, 3, 4]),
      ),
    );

    final voice = provider.avatars.single.voices.single;
    expect(p.extension(voice.audioUrl), '.wav');
    expect(voice.audioBytes, isNull);
    expect(File(voice.audioUrl).existsSync(), isTrue);
  });

  test('removing an avatar image clears the saved path', () async {
    final provider = AvatarProvider();
    await provider.ready;
    final avatar = await provider.addAvatar(
      'A',
      imageBytes: Uint8List.fromList([9, 9, 9]),
      imageName: 'face.png',
    );

    expect(avatar.imagePath, isNotNull);
    await provider.updateAvatar(avatar.id, clearImagePath: true);

    expect(provider.avatars.single.imagePath, isNull);
  });

  test('a corrupt library is restored from the backup', () async {
    final storage = StorageService();
    await storage.saveAvatars([
      Avatar(id: 'kept', name: 'Kept', icon: Icons.pets),
    ]);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('avatars_data_v2', '{');

    final loaded = await storage.loadAvatars();

    expect(loaded.single.name, 'Kept');
    expect(prefs.getString('avatars_data_v2'), isNot('{'));
  });

  test('a failed load does not let a later edit overwrite the saved library', () async {
    SharedPreferences.setMockInitialValues({'avatars_data_v2': '{'});
    final provider = AvatarProvider();
    await provider.ready;

    expect(provider.persistBlocked, isTrue);
    await expectLater(provider.addAvatar('New'), throwsA(isA<StateError>()));

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('avatars_data_v2'), '{');
  });

  test('a library file round-trips avatars and audio bytes', () {
    final avatar = Avatar(
      id: 'a',
      name: 'Narrator',
      color: 'blue',
      icon: Icons.music_note,
      voices: [
        Voice(
          id: 'v',
          name: 'Hello',
          audioUrl: 'old/hello.wav',
          duration: const Duration(seconds: 3),
          category: 'Greetings',
          playCount: 2,
        ),
      ],
    );
    final encoded = encodeLibrary(
      avatars: [avatar],
      audioByUrl: {'old/hello.wav': Uint8List.fromList([9, 8])},
      imageByPath: {},
    );
    final decoded = decodeLibrary(encoded);

    expect(decoded.avatars.single.name, 'Narrator');
    expect(decoded.avatars.single.icon, Icons.music_note);
    expect(decoded.avatars.single.voices.single.playCount, 2);
    expect(decoded.audioByUrl['old/hello.wav'], Uint8List.fromList([9, 8]));
  });

  test('the next tap pauses, resumes, or starts a clip', () {
    expect(
      nextClipTransport(isCurrentClip: true, isPlaying: true),
      ClipTransport.pause,
    );
    expect(
      nextClipTransport(isCurrentClip: true, isPlaying: false),
      ClipTransport.resume,
    );
    expect(
      nextClipTransport(isCurrentClip: false, isPlaying: false),
      ClipTransport.start,
    );
  });
}

class _FakeDocumentsDirectory extends PathProviderPlatform {
  _FakeDocumentsDirectory(this.root);

  final String root;

  @override
  Future<String?> getApplicationDocumentsPath() async => root;
}
