import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/avatar.dart';
import '../platform/is_windows.dart';
import '../providers/audio_routing_provider.dart';
import '../providers/avatar_provider.dart';
import '../providers/theme_provider.dart';
import '../services/storage_service.dart';
import '../utils/clip_transport.dart';
import '../config/theme_config.dart';
import '../widgets/audio_routing_status.dart';
import '../widgets/persona_mark.dart';
import '../widgets/reorderable_voice_grid.dart';
import 'add_avatar_screen.dart';
import 'settings_screen.dart';

part 'home_screen_chrome.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Audio player instance
  final AudioPlayer _audioPlayer = AudioPlayer();
  String? _currentlyPlayingVoiceId;
  String? _pausedVoiceId;
  StreamSubscription? _playerStateSubscription;

  // Track which avatars are collapsed
  final Set<String> _collapsedAvatars = {};

  // Toggle avatar collapsed state
  void _toggleAvatarCollapsed(String avatarId) {
    setState(() {
      if (_collapsedAvatars.contains(avatarId)) {
        _collapsedAvatars.remove(avatarId);
      } else {
        _collapsedAvatars.add(avatarId);
      }
    });

    // Add haptic feedback for collapse/expand
    HapticFeedback.selectionClick();
  }

  @override
  void initState() {
    super.initState();

    // Set up player state listener with error handling
    _setupPlayerStateListener();
  }

  void _setupPlayerStateListener() {
    // Cancel any existing subscription first
    _playerStateSubscription?.cancel();

    // Listen for player state changes to update UI when playback completes
    _playerStateSubscription = _audioPlayer.onPlayerStateChanged.listen(
      (state) {
        if (state == PlayerState.completed && mounted) {
          setState(() {
            _currentlyPlayingVoiceId = null;
            _pausedVoiceId = null;
          });
        }
      },
      onError: (error) {
        debugPrint('Player state stream error: $error');
      },
    );
  }

  @override
  void dispose() {
    // Cancel subscription first
    _playerStateSubscription?.cancel();

    // Use try-catch to handle any errors during disposal
    try {
      _audioPlayer.dispose();
    } catch (e) {
      debugPrint('Error disposing audio player: $e');
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 1024;
    final isDesktop = screenWidth >= 1024;

    return Consumer3<AvatarProvider, ThemeProvider, AudioRoutingProvider>(
      builder: (
        context,
        avatarProvider,
        themeProvider,
        audioRoutingProvider,
        child,
      ) {
        final recentVoices = avatarProvider.getRecentlyUsedVoices(limit: 3);
        final popularVoices = avatarProvider.getMostUsedVoices(limit: 3);
        final isDeletingAvatar = avatarProvider.isDeletingAvatar;
        final theme = Theme.of(context);
        final isDarkMode = theme.brightness == Brightness.dark;

        // Check for audio routing issues (only on Windows)
        final bool showAudioRoutingAlert =
            isWindowsDesktop &&
            audioRoutingProvider.hasCheckedRouting &&
            !audioRoutingProvider.isAudioRoutingDetected;

        // Create app bar actions list
        final List<Widget> appBarActions = [
          // Add Avatar button
          if (!isDeletingAvatar)
            _AnimatedIconButton(
              icon: Icons.add_circle_outline,
              tooltip: 'Add New Avatar (Ctrl+N)',
              onPressed: () => _showAddAvatarDialog(context),
              color: theme.colorScheme.onSurface,
              hoverColor: theme.colorScheme.primary,
              size: isMobile ? 20 : 22,
            ),
          // Search button
          _AnimatedIconButton(
            icon: Icons.search,
            tooltip: 'Search Voices (Ctrl+F)',
            onPressed:
                isDeletingAvatar
                    ? null
                    : () => _showGlobalSearchDialog(context, avatarProvider),
            color: theme.colorScheme.onSurface,
            hoverColor: theme.colorScheme.primary,
            size: isMobile ? 20 : 22,
            isDisabled: isDeletingAvatar,
          ),
          // Quick access button
          if (recentVoices.isNotEmpty || popularVoices.isNotEmpty)
            _AnimatedPopupMenuButton<Map<String, dynamic>>(
              tooltip: 'Quick Access',
              icon: Icons.access_time,
              iconSize: isMobile ? 20 : 22,
              color: theme.colorScheme.onSurface,
              hoverColor: theme.colorScheme.primary,
              enabled: !isDeletingAvatar,
              itemBuilder: (context) {
                List<PopupMenuEntry<Map<String, dynamic>>> items = [];

                // Recent voices section
                if (recentVoices.isNotEmpty) {
                  items.add(
                    const PopupMenuItem<Map<String, dynamic>>(
                      enabled: false,
                      height: 24,
                      child: Text(
                        'RECENTLY USED',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.black54,
                        ),
                      ),
                    ),
                  );

                  for (final item in recentVoices) {
                    final avatar = item['avatar'] as Avatar;
                    final voice = item['voice'] as Voice;
                    final avatarColor = _getColorFromString(avatar.color);

                    items.add(
                      PopupMenuItem<Map<String, dynamic>>(
                        value: item,
                        height: 40,
                        child: Row(
                          children: [
                            PersonaMark(
                              color: avatarColor,
                              icon: avatar.icon,
                              imagePath: avatar.imagePath,
                              name: avatar.name,
                              size: 24,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                voice.name,
                                style: const TextStyle(fontSize: 14),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  // Add divider if we have both recent and popular
                  if (popularVoices.isNotEmpty) {
                    items.add(const PopupMenuDivider());
                  }
                }

                return items;
              },
              onSelected: (item) {
                final voice = item['voice'] as Voice;
                _playOrPauseVoice(voice);
              },
            ),
          // Add the audio routing notification bell
          if (showAudioRoutingAlert)
            _AnimatedIconButton(
              icon: Icons.notifications_active,
              tooltip: 'Audio Routing Issue Detected',
              onPressed: () => _showAudioRoutingDialog(context),
              color: theme.colorScheme.error,
              hoverColor: theme.colorScheme.error,
              size: isMobile ? 20 : 22,
              useContainer: true,
              containerColor: theme.colorScheme.errorContainer.withAlpha(51),
              containerHoverColor: theme.colorScheme.errorContainer.withAlpha(
                80,
              ),
            ),
          // Theme toggle button
          _AnimatedIconButton(
            icon:
                themeProvider.themeMode == ThemeMode.light
                    ? Icons.dark_mode
                    : Icons.light_mode,
            tooltip:
                themeProvider.themeMode == ThemeMode.light
                    ? 'Switch to Dark Mode'
                    : 'Switch to Light Mode',
            onPressed: themeProvider.toggleTheme,
            color: theme.colorScheme.onSurface,
            hoverColor: theme.colorScheme.primary,
            size: isMobile ? 18 : 20,
          ),
          // Settings button
          _AnimatedIconButton(
            icon: Icons.settings,
            tooltip: 'Settings',
            onPressed:
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SettingsScreen(),
                  ),
                ),
            color: theme.colorScheme.onSurface,
            hoverColor: theme.colorScheme.primary,
            size: isMobile ? 18 : 20,
          ),
          // Help button for keyboard shortcuts - hide on mobile
          if (!isMobile)
            _AnimatedIconButton(
              icon: Icons.keyboard,
              tooltip: 'Keyboard Shortcuts',
              onPressed: () => _showKeyboardShortcutsDialog(context),
              color: theme.colorScheme.onSurface,
              hoverColor: theme.colorScheme.primary,
              size: 20,
            ),
          // Stop button - only show when audio is playing
          if (_currentlyPlayingVoiceId != null || _pausedVoiceId != null)
            Padding(
              padding: EdgeInsets.only(right: isMobile ? 8.0 : 12.0),
              child: _AnimatedIconButton(
                icon: Icons.stop_rounded,
                tooltip: 'Stop playback (Esc)',
                onPressed: _stopAllPlayback,
                color: Colors.black87,
                hoverColor: theme.colorScheme.error,
                size: isMobile ? 18 : 20,
                useContainer: true,
                containerColor: Colors.black.withAlpha(14),
                containerHoverColor: theme.colorScheme.errorContainer.withAlpha(
                  80,
                ),
              ),
            ),
        ];

        return AnimatedTheme(
          data: theme,
          duration: AppTheme.motionDuration,
          child: Scaffold(
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            appBar: HubAppBar(
              title: 'Voice Avatar Hub',
              isMobile: isMobile,
              actions: appBarActions,
              theme: theme,
            ),
            body: ColoredBox(
              color: theme.colorScheme.surfaceContainerHighest,
              child: SafeArea(
                child: _buildMainContent(
                  context,
                  avatarProvider,
                  theme,
                  isDarkMode,
                  isMobile,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // Show audio routing dialog when notification bell is clicked
  void _showAudioRoutingDialog(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Row(
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(width: 8),
                const Text('Audio Routing Issue'),
              ],
            ),
            content: const SingleChildScrollView(child: AudioRoutingStatus()),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SettingsScreen(),
                    ),
                  );
                },
                child: const Text('Open Settings'),
              ),
            ],
          ),
    );
  }

  // Build view showing all avatars with their voices
  Widget _buildAllAvatarsView(BuildContext context, List<Avatar> avatars) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final horizontalPadding = isMobile ? 12.0 : 16.0;
    final verticalSpacing = isMobile ? 16.0 : 20.0;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: ListView.builder(
        itemCount: avatars.length,
        padding: EdgeInsets.symmetric(vertical: verticalSpacing),
        itemBuilder: (context, index) {
          return Padding(
            padding: EdgeInsets.only(bottom: verticalSpacing),
            child: _buildAvatarWithVoices(context, avatars[index]),
          );
        },
      ),
    );
  }

  // Build an avatar with its voices
  Widget _buildAvatarWithVoices(BuildContext context, Avatar avatar) {
    final theme = Theme.of(context);
    final Color avatarColor = _getColorFromString(avatar.color);
    final isMobile = MediaQuery.sizeOf(context).width < 600;
    final bool isCollapsed = _collapsedAvatars.contains(avatar.id);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: theme.colorScheme.outline),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 3,
                height: 40,
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  color: avatarColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              GestureDetector(
                onTap: () => _toggleAvatarCollapsed(avatar.id),
                child: PersonaMark(
                  color: avatarColor,
                  icon: avatar.icon,
                  imagePath: avatar.imagePath,
                  name: avatar.name,
                  size: 40,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: () => _toggleAvatarCollapsed(avatar.id),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        avatar.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontSize: isMobile ? 15 : 17,
                          letterSpacing: 0,
                        ),
                      ),
                      Text(
                        '${avatar.voices.length} ${avatar.voices.length == 1 ? 'clip' : 'clips'}',
                        style: theme.textTheme.labelMedium,
                      ),
                    ],
                  ),
                ),
              ),
              AnimatedRotation(
                turns: isCollapsed ? -0.25 : 0.25,
                duration:
                    reduceMotion ? Duration.zero : AppTheme.motionDuration,
                curve: AppTheme.motionCurve,
                child: IconButton(
                  tooltip: isCollapsed ? 'Expand' : 'Collapse',
                  onPressed: () => _toggleAvatarCollapsed(avatar.id),
                  icon: Icon(
                    Icons.chevron_right,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed:
                    () => Navigator.pushNamed(context, '/avatar/${avatar.id}'),
                icon: const Icon(Icons.add, size: 18),
                label: Text(isMobile ? 'Add' : 'Add voice'),
                style: TextButton.styleFrom(foregroundColor: avatarColor),
              ),
              IconButton(
                tooltip: 'Edit avatar',
                onPressed:
                    () => Navigator.pushNamed(
                      context,
                      '/edit-avatar/${avatar.id}',
                    ),
                icon: Icon(
                  Icons.edit_outlined,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        AnimatedCrossFade(
          firstChild:
              avatar.voices.isEmpty
                  ? Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 4),
                    child: Text(
                      'No clips yet. Add one with the button above.',
                      style: theme.textTheme.bodySmall,
                    ),
                  )
                  : Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: ReorderableVoiceGrid(
                      voices: avatar.voices,
                      avatarId: avatar.id,
                      avatarColor: avatarColor,
                      onVoiceTap: _playOrPauseVoice,
                      currentlyPlayingVoiceId: _currentlyPlayingVoiceId,
                    ),
                  ),
          secondChild: const SizedBox.shrink(),
          crossFadeState:
              isCollapsed
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
          duration:
              reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 220),
          sizeCurve: AppTheme.motionCurve,
        ),
      ],
    );
  }

  // Play or pause voice
  Future<void> _playOrPauseVoice(Voice voice) async {
    final isCurrent =
        _currentlyPlayingVoiceId == voice.id || _pausedVoiceId == voice.id;
    final action = nextClipTransport(
      isCurrentClip: isCurrent,
      isPlaying:
          _currentlyPlayingVoiceId == voice.id &&
          _audioPlayer.state == PlayerState.playing,
    );

    try {
      switch (action) {
        case ClipTransport.pause:
          await _audioPlayer.pause();
          if (!mounted) return;
          setState(() {
            _pausedVoiceId = voice.id;
            _currentlyPlayingVoiceId = null;
          });
        case ClipTransport.resume:
          await _audioPlayer.resume();
          if (!mounted) return;
          setState(() {
            _currentlyPlayingVoiceId = voice.id;
            _pausedVoiceId = null;
          });
        case ClipTransport.start:
          if (_currentlyPlayingVoiceId != null || _pausedVoiceId != null) {
            await _audioPlayer.stop();
          }
          if (voice.audioUrl.startsWith('indexeddb://')) {
            final bytes = await loadLibraryAsset(voice.audioUrl);
            if (bytes == null) {
              throw Exception('Failed to load audio from DB');
            }
            await _audioPlayer.play(BytesSource(bytes));
          } else if (kIsWeb) {
            await _audioPlayer.play(UrlSource(voice.audioUrl));
          } else {
            await _audioPlayer.play(DeviceFileSource(voice.audioUrl));
          }
          if (!mounted) return;
          setState(() {
            _currentlyPlayingVoiceId = voice.id;
            _pausedVoiceId = null;
          });
          final avatarProvider = Provider.of<AvatarProvider>(
            context,
            listen: false,
          );
          for (final avatar in avatarProvider.avatars) {
            if (avatar.voices.any((item) => item.id == voice.id)) {
              avatarProvider.trackVoiceUsage(avatar.id, voice.id);
              break;
            }
          }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error playing audio: ${e.toString()}'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  // Format duration
  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));

    // Only show hours if needed
    if (duration.inHours > 0) {
      return "${twoDigits(duration.inHours)}:$twoDigitMinutes:$twoDigitSeconds";
    }
    return "$twoDigitMinutes:$twoDigitSeconds";
  }

  // Build empty state
  Widget _buildEmptyState() {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 96,
              height: 96,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.colorScheme.surface,
                border: Border.all(color: theme.colorScheme.outline),
              ),
              child: Text(
                'VA',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontSize: 28,
                  color: theme.colorScheme.primary,
                  letterSpacing: 0,
                ),
              ),
            ),
            const SizedBox(height: 28),
            Text(
              'A board of clips for each person you play.',
              textAlign: TextAlign.center,
              style: theme.textTheme.displaySmall?.copyWith(
                fontSize: 22,
                fontWeight: FontWeight.w400,
                letterSpacing: 0,
              ),
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: () => _showAddAvatarDialog(context),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Create avatar'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddAvatarDialog(BuildContext context) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (BuildContext context) => const AddAvatarScreen(),
    );

    if (result == null || !context.mounted) return;

    final name = result['name'] as String;
    final icon = result['icon'] as IconData;
    final color = result['color'] as String;
    final imagePath = result['imagePath'] as String?;
    final imageBytes = result['imageBytes'] as Uint8List?;
    final imageName = result['imageName'] as String?;

    try {
      final avatarProvider = Provider.of<AvatarProvider>(
        context,
        listen: false,
      );
      await avatarProvider.addAvatar(
        name,
        icon: icon,
        color: color,
        imagePath: imagePath,
        imageBytes: imageBytes,
        imageName: imageName,
      );

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Avatar "$name" created successfully.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error creating avatar: $e')));
    }
  }

  // Helper function to get color from string
  Color _getColorFromString(String colorName) {
    switch (colorName) {
      case 'blue':
        return const Color(0xFF007AFF); // iOS blue
      case 'purple':
        return const Color(0xFF5856D6); // iOS purple
      case 'pink':
        return const Color(0xFFFF2D55); // iOS pink
      case 'orange':
        return const Color(0xFFFF9500); // iOS orange
      case 'green':
        return const Color(0xFF34C759); // iOS green
      case 'teal':
        return const Color(0xFF5AC8FA); // iOS teal
      case 'red':
        return const Color(0xFFFF3B30); // iOS red
      case 'amber':
        return const Color(0xFFFFCC00); // iOS yellow
      case 'indigo':
        return const Color(0xFF5E5CE6); // iOS indigo
      case 'cyan':
        return const Color(0xFF32ADE6); // iOS cyan
      default:
        return const Color(0xFF007AFF); // Default to iOS blue
    }
  }

  // Stop all audio playback
  Future<void> _stopAllPlayback() async {
    try {
      if (_currentlyPlayingVoiceId != null || _pausedVoiceId != null) {
        await _audioPlayer.stop();
        setState(() {
          _currentlyPlayingVoiceId = null;
          _pausedVoiceId = null;
        });
      }
    } catch (e) {
      // Show error message if stopping fails
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error stopping audio: ${e.toString()}'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  // Show keyboard shortcuts dialog
  void _showKeyboardShortcutsDialog(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final theme = Theme.of(context);

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(
              'Keyboard Shortcuts',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
            ),
            backgroundColor: theme.colorScheme.surface,
            elevation: isDarkMode ? 16 : 8,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side:
                  isDarkMode
                      ? BorderSide(color: theme.colorScheme.outline, width: 0.5)
                      : BorderSide.none,
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ShortcutRow(
                  shortcut: 'Esc',
                  description: 'Stop audio playback',
                  isDarkMode: isDarkMode,
                ),
                _ShortcutRow(
                  shortcut: 'Ctrl+F',
                  description: 'Search voices',
                  isDarkMode: isDarkMode,
                ),
                _ShortcutRow(
                  shortcut: 'Ctrl+N',
                  description: 'Create new avatar',
                  isDarkMode: isDarkMode,
                ),
                _ShortcutRow(
                  shortcut: 'Space',
                  description: 'Play/pause selected voice',
                  isDarkMode: isDarkMode,
                ),
                _ShortcutRow(
                  shortcut: '↑/↓',
                  description: 'Navigate between voices',
                  isDarkMode: isDarkMode,
                ),
                _ShortcutRow(
                  shortcut: '←/→',
                  description: 'Navigate between avatars',
                  isDarkMode: isDarkMode,
                ),
              ],
            ),
            actions: [
              _HoverTextButton(
                text: 'Close',
                onPressed: () => Navigator.of(context).pop(),
                primaryColor: theme.colorScheme.primary,
              ),
            ],
          ),
    );
  }

  // Show global search dialog
  void _showGlobalSearchDialog(
    BuildContext context,
    AvatarProvider avatarProvider,
  ) {
    // Define variables outside the builder to maintain state
    String searchQuery = '';
    List<Map<String, dynamic>> searchResults = [];
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final theme = Theme.of(context);

    showDialog(
      context: context,
      builder:
          (context) => StatefulBuilder(
            builder: (context, setState) {
              return AlertDialog(
                title: Text(
                  'Search Voices',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                backgroundColor: theme.colorScheme.surface,
                elevation: isDarkMode ? 16 : 8,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side:
                      isDarkMode
                          ? BorderSide(
                            color: theme.colorScheme.outline,
                            width: 0.5,
                          )
                          : BorderSide.none,
                ),
                content: SizedBox(
                  width: 500,
                  height: 400,
                  child: Column(
                    children: [
                      // Search input
                      TextField(
                        autofocus: true,
                        decoration: InputDecoration(
                          hintText:
                              'Type to search voices by name or category...',
                          hintStyle: TextStyle(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          prefixIcon: Icon(
                            Icons.search,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          filled: isDarkMode,
                          fillColor:
                              isDarkMode
                                  ? theme.colorScheme.surfaceContainerHighest
                                  : null,
                        ),
                        style: TextStyle(color: theme.colorScheme.onSurface),
                        onChanged: (value) {
                          setState(() {
                            searchQuery = value;
                            searchResults = avatarProvider.searchVoices(value);
                          });
                        },
                      ),
                      const SizedBox(height: 16),

                      // Search results
                      Expanded(
                        child:
                            searchQuery.isEmpty
                                ? Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.search,
                                        size: 48,
                                        color: theme
                                            .colorScheme
                                            .onSurfaceVariant
                                            .withAlpha(128),
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        'Start typing to search for voices',
                                        style: TextStyle(
                                          color:
                                              theme
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                          fontSize: 16,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Search by voice name or category',
                                        style: TextStyle(
                                          color: theme
                                              .colorScheme
                                              .onSurfaceVariant
                                              .withAlpha(192),
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                                : searchResults.isEmpty
                                ? Center(
                                  child: Text(
                                    'No voices found for "$searchQuery"',
                                    style: TextStyle(
                                      color: theme.colorScheme.onSurfaceVariant,
                                      fontSize: 16,
                                    ),
                                  ),
                                )
                                : ListView.builder(
                                  itemCount: searchResults.length,
                                  itemBuilder: (context, index) {
                                    final result = searchResults[index];
                                    final avatar = result['avatar'] as Avatar;
                                    final voice = result['voice'] as Voice;
                                    final avatarColor = _getColorFromString(
                                      avatar.color,
                                    );

                                    return _HoverListTile(
                                      title: voice.name,
                                      subtitle: Row(
                                        children: [
                                          Text(
                                            avatar.name,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: avatarColor,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 1,
                                            ),
                                            decoration: BoxDecoration(
                                              color: avatarColor.withAlpha(
                                                isDarkMode ? 32 : 20,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: Text(
                                              voice.category,
                                              style: TextStyle(
                                                fontSize: 10,
                                                color: avatarColor,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      leading: CircleAvatar(
                                        backgroundColor: avatarColor.withAlpha(
                                          isDarkMode ? 48 : 32,
                                        ),
                                        radius: 16,
                                        child: Icon(
                                          avatar.icon,
                                          color: avatarColor,
                                          size: 22,
                                        ),
                                      ),
                                      trailing:
                                          (
                                            BuildContext context,
                                            bool isHovering,
                                          ) => IconButton(
                                            icon: Icon(
                                              Icons.play_arrow,
                                              color:
                                                  isHovering
                                                      ? avatarColor
                                                      : theme
                                                          .colorScheme
                                                          .primary,
                                            ),
                                            onPressed: () {
                                              _playOrPauseVoice(voice);
                                              // Keep dialog open to allow multiple plays
                                            },
                                          ),
                                      onTap: () {
                                        // Navigate to the avatar detail screen
                                        Navigator.of(context).pop();
                                        Navigator.pushNamed(
                                          context,
                                          '/avatar/${avatar.id}',
                                        );
                                      },
                                    );
                                  },
                                ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  _HoverTextButton(
                    text: 'Close',
                    onPressed: () => Navigator.of(context).pop(),
                    primaryColor: theme.colorScheme.primary,
                  ),
                ],
              );
            },
          ),
    );
  }

  // Show search dialog (simple version for keyboard shortcut)
  void _showSearchDialog(BuildContext context) {
    final avatarProvider = Provider.of<AvatarProvider>(context, listen: false);
    _showGlobalSearchDialog(context, avatarProvider);
  }

  void _showThemeDialog(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);

    // First toggle the theme
    themeProvider.toggleTheme();

    // Force a rebuild of the entire screen with animations
    setState(() {});

    // Trigger haptic feedback for theme change
    HapticFeedback.mediumImpact();

    // Show a subtle indicator of the theme change
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              themeProvider.themeMode == ThemeMode.dark
                  ? Icons.dark_mode
                  : Icons.light_mode,
              color: Colors.white,
              size: 16,
            ),
            const SizedBox(width: 8),
            Text(
              themeProvider.themeMode == ThemeMode.dark
                  ? 'Dark mode enabled'
                  : 'Light mode enabled',
            ),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(milliseconds: 1500),
        animation: CurvedAnimation(
          parent: const AlwaysStoppedAnimation(1),
          curve: Curves.easeOutBack,
        ),
      ),
    );
  }

  // Build loading state
  Widget _buildLoadingState() {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: theme.colorScheme.primary),
          const SizedBox(height: 24),
          Text(
            'Loading your avatars',
            style: theme.textTheme.titleMedium?.copyWith(letterSpacing: 0),
          ),
          const SizedBox(height: 8),
          Text(
            'Please wait while we load your voice collection',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  // Build error state
  Widget _buildErrorState(String errorMessage) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 48,
            color: theme.colorScheme.error,
          ),
          const SizedBox(height: 24),
          Text(
            'Something went wrong',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.error,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Text(
              errorMessage,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () {
              final avatarProvider = Provider.of<AvatarProvider>(
                context,
                listen: false,
              );
              avatarProvider.reloadAvatars();
            },
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Try again'),
          ),
        ],
      ),
    );
  }

  // Animated AppBar that slides in from the top with fade effect
  Widget _buildMainContent(
    BuildContext context,
    AvatarProvider avatarProvider,
    ThemeData theme,
    bool isDarkMode,
    bool isMobile,
  ) {
    return Stack(
      children: [
        // Main content
        Focus(
          autofocus: true,
          onKeyEvent: (node, event) {
            // Handle keyboard shortcuts
            if (event is KeyDownEvent) {
              // Escape key to stop playback
              if (event.logicalKey == LogicalKeyboardKey.escape) {
                _stopAllPlayback();
                return KeyEventResult.handled;
              }

              // Ctrl+F to open search
              if (event.logicalKey == LogicalKeyboardKey.keyF &&
                  (HardwareKeyboard.instance.isControlPressed ||
                      HardwareKeyboard.instance.isMetaPressed)) {
                _showGlobalSearchDialog(context, avatarProvider);
                return KeyEventResult.handled;
              }

              // Ctrl+N to create new avatar
              if (event.logicalKey == LogicalKeyboardKey.keyN &&
                  (HardwareKeyboard.instance.isControlPressed ||
                      HardwareKeyboard.instance.isMetaPressed)) {
                _showAddAvatarDialog(context);
                return KeyEventResult.handled;
              }

              // Space to play/pause selected voice
              if (event.logicalKey == LogicalKeyboardKey.space) {
                // If there's a currently selected avatar, play/pause its first voice
                if (avatarProvider.selectedAvatar != null &&
                    avatarProvider.selectedAvatar!.voices.isNotEmpty) {
                  _playOrPauseVoice(
                    avatarProvider.selectedAvatar!.voices.first,
                  );
                  return KeyEventResult.handled;
                }
                return KeyEventResult.ignored;
              }

              // Arrow keys for navigation
              if (event.logicalKey == LogicalKeyboardKey.arrowUp ||
                  event.logicalKey == LogicalKeyboardKey.arrowDown) {
                // Navigate between voices in the selected avatar
                if (avatarProvider.selectedAvatar != null) {
                  // Implementation would depend on your UI structure
                  // This is a placeholder for the navigation logic
                  HapticFeedback.lightImpact();
                  return KeyEventResult.handled;
                }
                return KeyEventResult.ignored;
              }

              if (event.logicalKey == LogicalKeyboardKey.arrowLeft ||
                  event.logicalKey == LogicalKeyboardKey.arrowRight) {
                // Navigate between avatars
                final avatars = avatarProvider.avatars;
                if (avatars.isNotEmpty) {
                  int currentIndex = -1;
                  if (avatarProvider.selectedAvatar != null) {
                    currentIndex = avatars.indexWhere(
                      (a) => a.id == avatarProvider.selectedAvatar!.id,
                    );
                  }

                  int newIndex;
                  if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
                    // Move to previous avatar
                    newIndex =
                        currentIndex > 0
                            ? currentIndex - 1
                            : avatars.length - 1;
                  } else {
                    // Move to next avatar
                    newIndex = (currentIndex + 1) % avatars.length;
                  }

                  avatarProvider.setSelectedAvatar(avatars[newIndex].id);
                  HapticFeedback.lightImpact();
                  return KeyEventResult.handled;
                }
                return KeyEventResult.ignored;
              }
            }
            return KeyEventResult.ignored;
          },
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 12.0 : 16.0,
              ),
              child:
                  avatarProvider.isLoading
                      ? _buildLoadingState()
                      : avatarProvider.errorMessage != null
                      ? _buildErrorState(avatarProvider.errorMessage!)
                      : avatarProvider.avatars.isEmpty
                      ? _buildEmptyState()
                      : _buildAllAvatarsView(context, avatarProvider.avatars),
            ),
          ),
        ),

        if (avatarProvider.isDeletingAvatar)
          ColoredBox(
            color: theme.colorScheme.surfaceContainerHighest.withAlpha(200),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Deleting avatar...',
                    style: theme.textTheme.titleMedium?.copyWith(
                      letterSpacing: 0,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Please wait, this may take a moment.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
