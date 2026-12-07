import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/theme_config.dart';
import '../models/avatar.dart';
import '../providers/avatar_provider.dart';
import '../screens/avatar_edit_screen.dart';
import '../widgets/audio_uploader.dart';
import '../widgets/bulk_audio_uploader.dart';
import '../widgets/clip_pad.dart';
import '../widgets/persona_mark.dart';

class AvatarDetailScreen extends StatelessWidget {
  final String avatarId;

  const AvatarDetailScreen({super.key, required this.avatarId});

  @override
  Widget build(BuildContext context) {
    return Consumer<AvatarProvider>(
      builder: (context, avatarProvider, child) {
        final avatar = avatarProvider.avatars.firstWhere(
          (a) => a.id == avatarId,
          orElse: () => throw Exception('Avatar not found'),
        );

        final color = _getColorFromString(avatar.color);
        final theme = Theme.of(context);
        final screenSize = MediaQuery.of(context).size;
        final isDesktop = screenSize.width > 1024;
        final isMobile = screenSize.width < 600;

        return Scaffold(
          backgroundColor: theme.colorScheme.surfaceContainerHighest,
          appBar: AppBar(
            title: Text(
              avatar.name,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontSize: isMobile ? 16 : 17,
                letterSpacing: 0,
              ),
            ),
            centerTitle: false,
            backgroundColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            foregroundColor: theme.colorScheme.onSurface,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.of(context).pop(),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => _showEditDialog(context, avatar),
                tooltip: 'Edit avatar',
              ),
              IconButton(
                icon: Icon(
                  Icons.delete_outline,
                  color: theme.colorScheme.error,
                ),
                onPressed: () => _showDeleteDialog(context, avatar),
                tooltip: 'Delete avatar',
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: ListView(
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 32 : 16,
              vertical: 16,
            ),
            children: [
              // Quiet persona header — mark + bar, no glow
              Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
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
                        color: color,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    PersonaMark(
                      color: color,
                      icon: avatar.icon,
                      imagePath: avatar.imagePath,
                      name: avatar.name,
                      size: 40,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            avatar.name,
                            style: theme.textTheme.titleMedium?.copyWith(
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
                  ],
                ),
              ),
              SizedBox(height: isDesktop ? 28 : 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Voices',
                    style: theme.textTheme.titleMedium?.copyWith(
                      letterSpacing: 0,
                    ),
                  ),
                  if (avatar.voices.isNotEmpty)
                    FilledButton.icon(
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Add voice'),
                      onPressed:
                          () => _showAddVoiceBottomSheet(
                            context,
                            avatarProvider,
                            avatarId,
                          ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              if (avatar.voices.isEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: isDesktop ? 48.0 : 32.0,
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.music_note_outlined,
                        size: 48,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No voices yet',
                        style: theme.textTheme.titleMedium?.copyWith(
                          letterSpacing: 0,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Add your first voice sample below',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        icon: const Icon(Icons.upload_file, size: 18),
                        label: const Text('Upload your first voice'),
                        onPressed:
                            () => _showAddVoiceBottomSheet(
                              context,
                              avatarProvider,
                              avatarId,
                            ),
                      ),
                    ],
                  ),
                )
              else
                ...avatar.voices.map(
                  (voice) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: ClipPad(
                      name: voice.name,
                      duration: voice.duration,
                      personaColor: color,
                      personaColorName: avatar.color,
                      onTap: () => _playVoice(context, voice.audioUrl),
                      trailing: IconButton(
                        icon: Icon(
                          Icons.delete_outline,
                          size: 18,
                          color: theme.colorScheme.error,
                        ),
                        tooltip: 'Delete voice',
                        onPressed:
                            () =>
                                _showDeleteVoiceDialog(context, avatar, voice),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed:
                () =>
                    _showAddVoiceBottomSheet(context, avatarProvider, avatarId),
            tooltip: 'Add voice',
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: theme.colorScheme.onPrimary,
            elevation: 0,
            icon: const Icon(Icons.add),
            label: const Text('Add voice'),
          ),
          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        );
      },
    );
  }

  void _showAddVoiceBottomSheet(
    BuildContext context,
    AvatarProvider avatarProvider,
    String avatarId,
  ) {
    final theme = Theme.of(context);
    final avatar = avatarProvider.avatars.firstWhere((a) => a.id == avatarId);
    final avatarColor = _getColorFromString(avatar.color);
    final screenSize = MediaQuery.of(context).size;
    final isMobile = screenSize.width < 600;
    final hasVoices = avatar.voices.isNotEmpty;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: theme.colorScheme.surface,
      constraints: BoxConstraints(
        maxHeight: isMobile ? screenSize.height * 0.9 : screenSize.height * 0.7,
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTheme.padRadius),
        ),
      ),
      builder:
          (context) => Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: Container(
              padding: EdgeInsets.all(isMobile ? 16 : 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Add voice',
                        style: theme.textTheme.titleMedium?.copyWith(
                          letterSpacing: 0,
                        ),
                      ),
                      Row(
                        children: [
                          if (hasVoices)
                            IconButton(
                              icon: Icon(
                                Icons.delete_sweep,
                                color: theme.colorScheme.error,
                              ),
                              onPressed:
                                  () =>
                                      _showDeleteAllVoicesDialog(context, avatar),
                              tooltip: 'Delete all voices',
                            ),
                          IconButton(
                            icon: Icon(
                              Icons.close,
                              color: theme.colorScheme.onSurface,
                            ),
                            onPressed: () => Navigator.pop(context),
                            tooltip: 'Close',
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: DefaultTabController(
                      length: 2,
                      child: Column(
                        children: [
                          TabBar(
                            tabs: const [
                              Tab(text: 'Single upload'),
                              Tab(text: 'Bulk upload'),
                            ],
                            labelColor: theme.colorScheme.onSurface,
                            unselectedLabelColor:
                                theme.colorScheme.onSurfaceVariant,
                            indicatorColor: avatarColor,
                            dividerColor: theme.colorScheme.outline,
                          ),
                          const SizedBox(height: 16),
                          Expanded(
                            child: TabBarView(
                              children: [
                                SingleChildScrollView(
                                  child: AudioUploader(
                                    onUpload: (name, audioPath, duration) {
                                      final voice = Voice(
                                        name: name,
                                        audioUrl: audioPath,
                                        duration: duration,
                                      );
                                      avatarProvider.addVoiceToAvatar(
                                        avatarId,
                                        voice,
                                      );
                                      Navigator.pop(context);
                                    },
                                  ),
                                ),
                                SingleChildScrollView(
                                  child: BulkAudioUploader(
                                    avatarColor: avatar.color,
                                    onUpload: (voices) {
                                      avatarProvider.addMultipleVoicesToAvatar(
                                        avatarId,
                                        voices,
                                      );
                                      Navigator.pop(context);
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }

  Future<void> _showEditDialog(BuildContext context, Avatar avatar) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => AvatarEditScreen(avatar: avatar)),
    );
  }

  Color _getColorFromString(String colorName) {
    switch (colorName.toLowerCase()) {
      case 'green':
        return const Color(0xFF34C759);
      case 'light_green':
        return const Color(0xFF7BC67E);
      case 'forest_green':
        return const Color(0xFF3E8948);
      case 'orange':
        return const Color(0xFFFF9500);
      case 'amber':
        return const Color(0xFFFFCC00);
      case 'warm_orange':
        return const Color(0xFFEBA53F);
      case 'sand':
        return const Color(0xFFE5B165);
      case 'blue':
        return const Color(0xFF007AFF);
      case 'teal':
        return const Color(0xFF5AC8FA);
      case 'cyan':
        return const Color(0xFF32ADE6);
      case 'sky_blue':
        return const Color(0xFF69C4E2);
      case 'light_blue':
        return const Color(0xFF7ACDDE);
      case 'red':
        return const Color(0xFFFF3B30);
      case 'pink':
        return const Color(0xFFFF2D55);
      case 'coral':
        return const Color(0xFFE57373);
      case 'rose':
        return const Color(0xFFD66D75);
      case 'purple':
        return const Color(0xFF5856D6);
      case 'indigo':
        return const Color(0xFF5E5CE6);
      case 'deep_purple':
        return const Color(0xFF4A4AE6);
      default:
        return const Color(0xFF007AFF);
    }
  }

  Future<void> _showDeleteDialog(BuildContext context, Avatar avatar) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Delete avatar'),
            content: Text(
              'Are you sure you want to delete "${avatar.name}"? This action cannot be undone.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: FilledButton.styleFrom(backgroundColor: Colors.red),
                child: const Text('Delete'),
              ),
            ],
          ),
    );

    if (confirmed == true && context.mounted) {
      try {
        final avatarProvider = context.read<AvatarProvider>();
        final avatarName = avatar.name;

        Navigator.of(context).pop();

        await Future.delayed(const Duration(milliseconds: 100));

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text('Deleting "$avatarName"...'),
                ],
              ),
              duration: const Duration(seconds: 10),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }

        await avatarProvider.removeAvatar(avatarId);

        if (context.mounted) {
          ScaffoldMessenger.of(context).clearSnackBars();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Avatar "$avatarName" has been deleted.'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error deleting avatar: ${e.toString()}'),
              behavior: SnackBarBehavior.floating,
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _showDeleteVoiceDialog(
    BuildContext context,
    Avatar avatar,
    Voice voice,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Delete voice'),
            content: Text(
              'Are you sure you want to delete "${voice.name}"? This action cannot be undone.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: FilledButton.styleFrom(backgroundColor: Colors.red),
                child: const Text('Delete'),
              ),
            ],
          ),
    );

    if (confirmed == true && context.mounted) {
      context.read<AvatarProvider>().removeVoiceFromAvatar(avatar.id, voice.id);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Voice "${voice.name}" has been deleted.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _playVoice(BuildContext context, String audioUrl) {
    // Playback is handled from the home board; detail keeps the same hook.
  }

  Future<void> _showDeleteAllVoicesDialog(
    BuildContext context,
    Avatar avatar,
  ) async {
    final theme = Theme.of(context);
    final voiceCount = avatar.voices.length;

    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Delete all voices'),
            content: Text(
              'Are you sure you want to delete all $voiceCount voices from "${avatar.name}"? This action cannot be undone.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: FilledButton.styleFrom(
                  backgroundColor: theme.colorScheme.error,
                ),
                child: const Text('Delete all'),
              ),
            ],
          ),
    );

    if (confirmed == true && context.mounted) {
      Navigator.of(context).pop();

      final avatarProvider = Provider.of<AvatarProvider>(
        context,
        listen: false,
      );
      avatarProvider.removeAllVoicesFromAvatar(avatar.id);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'All voices have been deleted from "${avatar.name}".',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}
