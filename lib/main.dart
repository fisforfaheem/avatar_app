// Hey there! 👋 Welcome to the main entry point of our Voice Avatar Hub!
// This is where the magic begins when you launch the app. ✨
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'config/theme_config.dart';
import 'desktop_window.dart' if (dart.library.io) 'desktop_window_io.dart';
import 'platform/file_store.dart';
import 'providers/audio_routing_provider.dart';
import 'providers/avatar_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/add_avatar_screen.dart';
import 'screens/avatar_detail_screen.dart';
import 'screens/avatar_edit_screen.dart';
import 'screens/avatars_screen.dart';
import 'screens/home_screen.dart';
import 'screens/settings_screen.dart';

// The main function - the very first thing that runs! 🚀
Future<void> main() async {
  // Flutter needs its engine initialized before we can do much. Think of it like warming up the car. 🚗
  WidgetsFlutterBinding.ensureInitialized();

  // Desktop only. The web build uses an empty stub so window_manager's
  // dart:ffi code is not compiled for the browser.
  await configureDesktopWindow();

  // --- Quick Note for Developers ---
  // If you see strange "Failed to update ui::AXTree" errors in your console,
  // especially on Windows, don't panic! 😅
  // These are usually related to Flutter's accessibility features and generally
  // don't break anything important in the app. You can usually ignore them.
  // --- End Note ---

  // Initialize some essential plugins we need.
  // We wrap this in a function to keep `main` cleaner.
  await _initializePlugins();

  // Time to actually run the app! We wrap our main app widget (`MainApp`)
  // with `MultiProvider`. This is like giving our app superpowers! 💪
  // It lets different parts of the app access shared data and services easily.
  runApp(
    MultiProvider(
      providers: [
        // The AvatarProvider manages all the voice avatar data.
        ChangeNotifierProvider(create: (_) => AvatarProvider()),
        // The ThemeProvider handles switching between light and dark mode. 🌙☀️
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        // The AudioRoutingProvider deals with where the audio plays. 🎧🔊
        ChangeNotifierProvider(create: (_) => AudioRoutingProvider()),
      ],
      // The actual root widget of our application UI.
      child: const MainApp(),
    ),
  );
}

// Helper function to initialize plugins needed by the app.
// Keeps the `main` function tidy! ✨
Future<void> _initializePlugins() async {
  try {
    if (!kIsWeb) {
      await ensureAppSubdir('audio_files');
    }

    AudioLogger.logLevel = AudioLogLevel.error;
    final player = AudioPlayer();
    await player.dispose();
  } catch (e) {
    if (kDebugMode) {
      debugPrint('Error initializing plugins: $e');
    }
  }
}

// This is the main application widget - the root of our UI tree. 🌳
class MainApp extends StatelessWidget {
  // Constructor - nothing fancy here, just passing the key.
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Grab the ThemeProvider so we know whether to use light or dark mode.
    // `Provider.of<ThemeProvider>(context)` is how we access the providers we set up earlier.
    final themeProvider = Provider.of<ThemeProvider>(context);

    // The MaterialApp is the core widget that sets up navigation, themes, etc.
    return MaterialApp(
      // Hides the little "Debug" banner in the top-right corner.
      debugShowCheckedModeBanner: false,
      // The title of the application (often used by the OS).
      title: 'Voice Avatar Hub',
      // Define the light theme (from our config file).
      theme:
          themeProvider.look == AppLook.original
              ? AppTheme.originalLightTheme
              : AppTheme.lightTheme,
      darkTheme:
          themeProvider.look == AppLook.original
              ? AppTheme.originalDarkTheme
              : AppTheme.darkTheme,
      // Tell MaterialApp which theme mode to use based on the ThemeProvider's state.
      themeMode: themeProvider.themeMode,

      // --- Navigation Logic ---
      // `onGenerateRoute` handles routes that aren't explicitly defined in `routes`.
      // This is perfect for dynamic routes like showing details for a specific avatar.
      onGenerateRoute: (settings) {
        // Check if the requested route path looks like '/avatar/<some_id>'.
        if (settings.name?.startsWith('/avatar/') ?? false) {
          // Extract the avatar ID from the route path.
          final avatarId = settings.name!.substring('/avatar/'.length);
          // Create and return the route for the AvatarDetailScreen, passing the ID.
          return MaterialPageRoute(
            builder: (context) => AvatarDetailScreen(avatarId: avatarId),
          );
        }

        // Check if the requested route path looks like '/edit-avatar/<some_id>'.
        if (settings.name?.startsWith('/edit-avatar/') ?? false) {
          // Extract the avatar ID.
          final avatarId = settings.name!.substring('/edit-avatar/'.length);
          return MaterialPageRoute(
            builder: (context) {
              final avatarProvider = Provider.of<AvatarProvider>(
                context,
                listen: false,
              );
              return FutureBuilder<void>(
                future: avatarProvider.ready,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Scaffold(
                      body: Center(child: CircularProgressIndicator()),
                    );
                  }
                  final matches = avatarProvider.avatars.where(
                    (avatar) => avatar.id == avatarId,
                  );
                  if (matches.isEmpty) {
                    return Scaffold(
                      appBar: AppBar(title: const Text('Avatar')),
                      body: const Center(
                        child: Text('That avatar is not in this library.'),
                      ),
                    );
                  }
                  return AvatarEditScreen(avatar: matches.first);
                },
              );
            },
          );
        }

        // If the route didn't match any of our dynamic patterns, return null.
        // Flutter will then check the `routes` map.
        return null;
      },

      // `routes` defines the standard, named routes for our app.
      // Easier for simple navigation between main screens.
      routes: {
        // Route to the screen for adding a new avatar.
        '/add-avatar': (context) => const AddAvatarScreen(),
        // Route to the screen showing the list/grid of avatars.
        '/avatars': (context) => const AvatarsScreen(),
        // Route to the settings screen. ⚙️
        '/settings': (context) => const SettingsScreen(),
        // Note: '/' (the home route) is handled by the `home` property below.
      },

      // The default screen to show when the app starts.
      home: const HomeScreen(),
    );
  }
}
