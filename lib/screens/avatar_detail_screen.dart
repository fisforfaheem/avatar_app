import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/theme_config.dart';
import '../models/avatar.dart';
import '../providers/avatar_provider.dart';
import '../screens/avatar_edit_screen.dart';
import '../services/storage_service.dart';
import '../utils/clip_transport.dart';
import '../widgets/audio_uploader.dart';
import '../widgets/bulk_audio_uploader.dart';
import '../widgets/clip_pad.dart';
import '../widgets/persona_editor.dart';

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
              tooltip: 'Back',
              constraints: BoxConstraints(
                minWidth: isMobile ? 44 : 40,
                minHeight: isMobile ? 44 : 40,
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => _showEditDialog(context, avatar),
                tooltip: 'Edit avatar',
                constraints: BoxConstraints(
                  minWidth: isMobile ? 44 : 40,
                  minHeight: isMobile ? 44 : 40,
                ),
              ),
              IconButton(
                icon: Icon(
                  Icons.delete_outline,
                  color: theme.colorScheme.error,
                ),
                onPressed: () => _showDeleteDialog(context, avatar),
                tooltip: 'Delete avatar',
                constraints: BoxConstraints(
                  minWidth: isMobile ? 44 : 40,
                  minHeight: isMobile ? 44 : 40,
                ),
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
              BoardPersonaRow(
                color: color,
                icon: avatar.icon,
                imagePath: avatar.imagePath,
                name: avatar.name,
                subtitle:
                    '${avatar.voices.length} ${avatar.voices.length == 1 ? 'clip' : 'clips'}',
              ),
              SizedBox(height: isDesktop ? 28 : 20),
              if (avatar.voices.isEmpty)
                Padding(
                  padding: EdgeInsets.only(top: isDesktop ? 12 : 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('No clips yet.', style: theme.textTheme.bodyMedium),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          minimumSize: Size(
                            isMobile ? double.infinity : 0,
                            isMobile ? 48 : 44,
                          ),
                        ),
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
                )
              else ...[
                if (isMobile)
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                    ),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add voice'),
                    onPressed:
                        () => _showAddVoiceBottomSheet(
                          context,
                          avatarProvider,
                          avatarId,
                        ),
                  )
                else
                  Row(
                    children: [
                      Text('Voices', style: theme.textTheme.titleMedium),
                      const Spacer(),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 40),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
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
                _DetailPads(
                  voices: avatar.voices,
                  color: color,
                  colorName: avatar.color,
                  isMobile: isMobile,
                  wide: screenSize.width >= 1000,
                  onDelete:
                      (voice) =>
                          _showDeleteVoiceDialog(context, avatar, voice),
                ),
              ],
            ],
          ),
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

class _DetailPads extends StatefulWidget {
  final List<Voice> voices;
  final Color color;
  final String colorName;
  final bool isMobile;
  final bool wide;
  final ValueChanged<Voice> onDelete;

  const _DetailPads({
    required this.voices,
    required this.color,
    required this.colorName,
    required this.isMobile,
    required this.wide,
    required this.onDelete,
  });

  @override
  State<_DetailPads> createState() => _DetailPadsState();
}

class _DetailPadsState extends State<_DetailPads> {
  final AudioPlayer _player = AudioPlayer();
  String? _playingId;
  String? _pausedId;

  @override
  void initState() {
    super.initState();
    _player.onPlayerStateChanged.listen((state) {
      if (state == PlayerState.completed && mounted) {
        setState(() {
          _playingId = null;
          _pausedId = null;
        });
      }
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _toggle(Voice voice) async {
    final isCurrent = _playingId == voice.id || _pausedId == voice.id;
    final action = nextClipTransport(
      isCurrentClip: isCurrent,
      isPlaying:
          _playingId == voice.id && _player.state == PlayerState.playing,
    );
    try {
      switch (action) {
        case ClipTransport.pause:
          await _player.pause();
          if (!mounted) return;
          setState(() {
            _pausedId = voice.id;
            _playingId = null;
          });
        case ClipTransport.resume:
          await _player.resume();
          if (!mounted) return;
          setState(() {
            _playingId = voice.id;
            _pausedId = null;
          });
        case ClipTransport.start:
          if (_playingId != null || _pausedId != null) {
            await _player.stop();
          }
          if (voice.audioUrl.startsWith('indexeddb://')) {
            final bytes = await loadLibraryAsset(voice.audioUrl);
            if (bytes == null) {
              throw Exception('Missing clip');
            }
            await _player.play(BytesSource(bytes));
          } else if (kIsWeb) {
            await _player.play(UrlSource(voice.audioUrl));
          } else {
            await _player.play(DeviceFileSource(voice.audioUrl));
          }
          if (!mounted) return;
          setState(() {
            _playingId = voice.id;
            _pausedId = null;
          });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not play that clip.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pads = [
      for (final voice in widget.voices)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: ClipPad(
            name: voice.name,
            duration: voice.duration,
            personaColor: widget.color,
            personaColorName: widget.colorName,
            isPlaying: _playingId == voice.id,
            onTap: () => _toggle(voice),
            trailing: IconButton(
              tooltip: 'Delete clip',
              constraints: BoxConstraints(
                minWidth: widget.isMobile ? 44 : 40,
                minHeight: widget.isMobile ? 44 : 40,
              ),
              onPressed: () => widget.onDelete(voice),
              icon: Icon(
                Icons.delete_outline,
                color: theme.colorScheme.error,
              ),
            ),
          ),
        ),
    ];

    if (!widget.wide || pads.length < 2) {
      return Column(children: pads);
    }

    return Column(
      children: [
        for (var i = 0; i < pads.length; i += 2)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: pads[i]),
              const SizedBox(width: 12),
              Expanded(
                child:
                    i + 1 < pads.length
                        ? pads[i + 1]
                        : const SizedBox.shrink(),
              ),
            ],
          ),
      ],
    );
  }
}
