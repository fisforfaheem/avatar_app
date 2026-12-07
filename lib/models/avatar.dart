import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

/// Sentinel so copyWith can tell "leave this field" from "set this field to null".
const Object _keep = Object();

// --- Avatar Class --- //

/// Represents a collection of voice recordings, kind of like a character or profile.
/// Think of it as the main folder for a set of sounds! 📁
class Avatar {
  // Unique identifier for this avatar. Generated automatically if not provided.
  final String id;
  // The name you give this avatar (e.g., "Funny Robot", "Serious Narrator").
  final String name;
  // A color string (like 'blue', 'red') used for visual distinction in the UI.
  // Gets a random color if you don't specify one.
  final String color;
  // The list of actual voice recordings associated with this avatar.
  final List<Voice> voices;
  // The icon displayed for this avatar in the UI (e.g., a person icon).
  // Defaults to Icons.person if not set.
  final IconData icon;
  // Optional path to a custom image file to represent the avatar instead of an icon.
  final String? imagePath;

  // Constructor for creating a new Avatar instance.
  Avatar({
    String? id, // You can provide an ID, or we'll make one up.
    required this.name, // An avatar MUST have a name.
    String? color, // Optional color.
    List<Voice>? voices, // Optional list of starting voices.
    IconData? icon, // Optional icon.
    this.imagePath, // Optional custom image path.
  }) : id =
           id ??
           const Uuid().v4(), // If no ID is given, generate a unique v4 UUID.
       color =
           color ??
           _getRandomColor(), // If no color is given, pick a random one.
       voices =
           voices ?? [], // Start with an empty list if no voices are provided.
       icon =
           icon ??
           _getDefaultIcon(); // Use the default icon if none is specified.

  /// Creates a copy of this Avatar but allows you to change specific properties.
  /// Super useful for updating state immutably (without changing the original object).
  Avatar copyWith({
    Object? name = _keep,
    Object? color = _keep,
    Object? voices = _keep,
    Object? icon = _keep,
    Object? imagePath = _keep,
  }) {
    return Avatar(
      id: id,
      name: identical(name, _keep) ? this.name : name as String,
      color: identical(color, _keep) ? this.color : color as String,
      voices:
          identical(voices, _keep)
              ? this.voices
              : List<Voice>.from(voices as List<Voice>),
      icon: identical(icon, _keep) ? this.icon : icon as IconData,
      imagePath:
          identical(imagePath, _keep) ? this.imagePath : imagePath as String?,
    );
  }

  /// Helper method to pick a random color from our predefined palette.
  /// Keeps things visually interesting! 🎨
  static String _getRandomColor() {
    // A nice selection of color names.
    const colors = [
      // Green Palette
      'green', 'light_green', 'forest_green',
      // Orange/Yellow Palette
      'orange', 'amber', 'warm_orange', 'sand',
      // Blue Palette
      'blue', 'teal', 'cyan', 'sky_blue', 'light_blue',
      // Red/Pink Palette
      'red', 'pink', 'coral', 'rose',
      // Purple/Indigo Palette
      'purple', 'indigo', 'deep_purple',
    ];
    // Pick a color based on the current microsecond - simple randomness!
    return colors[DateTime.now().microsecond % colors.length];
  }

  /// Helper method to get the default icon.
  /// Just a simple person icon for now. 🧑
  static IconData _getDefaultIcon() {
    return Icons.person;
  }
}

// --- Voice Class --- //

/// Represents a single voice recording file and its metadata.
/// This is the actual sound bite! 🔊
class Voice {
  // Unique identifier for this specific voice recording.
  final String id;
  // The name of the voice recording (e.g., "Greeting", "Laugh Track").
  final String name;
  // The path or URL where the audio file is stored.
  final String audioUrl;
  // The raw audio data, primarily used for web uploads before saving.
  final Uint8List? audioBytes;
  // How long the audio recording is.
  final Duration duration;
  // When this voice recording was added/created.
  final DateTime createdAt;
  // A category for organization (e.g., "Greetings", "Sound Effects").
  final String category;
  // How many times this voice has been played. Popularity contest! 🏆
  final int playCount;
  // When this voice was last played (if ever).
  final DateTime? lastPlayed;
  // Optional color specifically for this voice item in the UI.
  final String? color;

  // Constructor for creating a new Voice instance.
  Voice({
    String? id, // Optional ID, will be generated if missing.
    required this.name, // A voice MUST have a name.
    required this.audioUrl, // A voice MUST have an audio source.
    this.audioBytes, // Not required, used for uploads.
    Duration? duration, // Optional duration (defaults to zero).
    DateTime? createdAt, // Optional creation time (defaults to now).
    this.category = 'Uncategorized', // Default category if none provided.
    this.playCount = 0, // Starts with zero plays.
    this.lastPlayed, // Starts as null (never played).
    this.color, // Optional color for this specific voice.
  }) : id = id ?? const Uuid().v4(), // Generate unique ID if needed.
       duration = duration ?? Duration.zero, // Default to zero duration.
       createdAt = createdAt ?? DateTime.now(); // Default to current time.

  /// Creates a copy of this Voice with updated properties.
  /// Again, great for immutable state updates.
  Voice copyWith({
    Object? name = _keep,
    Object? audioUrl = _keep,
    Object? audioBytes = _keep,
    Object? duration = _keep,
    Object? category = _keep,
    Object? playCount = _keep,
    Object? lastPlayed = _keep,
    Object? color = _keep,
  }) {
    return Voice(
      id: id,
      name: identical(name, _keep) ? this.name : name as String,
      audioUrl: identical(audioUrl, _keep) ? this.audioUrl : audioUrl as String,
      audioBytes:
          identical(audioBytes, _keep)
              ? this.audioBytes
              : audioBytes as Uint8List?,
      duration:
          identical(duration, _keep) ? this.duration : duration as Duration,
      createdAt: createdAt,
      category: identical(category, _keep) ? this.category : category as String,
      playCount: identical(playCount, _keep) ? this.playCount : playCount as int,
      lastPlayed:
          identical(lastPlayed, _keep)
              ? this.lastPlayed
              : lastPlayed as DateTime?,
      color: identical(color, _keep) ? this.color : color as String?,
    );
  }

  /// Creates a *new* Voice instance with the play count increased by one
  /// and the `lastPlayed` time updated to now.
  Voice incrementPlayCount() {
    return copyWith(
      playCount: playCount + 1, // Bump the count!
      lastPlayed: DateTime.now(), // Mark it as played right now.
    );
  }
}
