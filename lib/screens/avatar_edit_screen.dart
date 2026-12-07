import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../models/avatar.dart';
import '../providers/avatar_provider.dart';
import '../widgets/persona_editor.dart';

class AvatarEditScreen extends StatefulWidget {
  final Avatar avatar;

  const AvatarEditScreen({super.key, required this.avatar});

  @override
  State<AvatarEditScreen> createState() => _AvatarEditScreenState();
}

class _AvatarEditScreenState extends State<AvatarEditScreen> {
  late TextEditingController _nameController;
  late IconData _selectedIcon;
  late String _selectedColor;
  Uint8List? _selectedImageBytes;
  String? _selectedImageName;
  String? _existingImagePath;
  bool _imageCleared = false;
  bool _isImageLoading = false;
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.avatar.name);
    _selectedIcon = widget.avatar.icon;
    _selectedColor = widget.avatar.color;
    _existingImagePath = widget.avatar.imagePath;
    _nameController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Color _getColorFromString(String colorName) {
    switch (colorName) {
      case 'blue':
        return const Color(0xFF007AFF);
      case 'purple':
        return const Color(0xFF5856D6);
      case 'pink':
        return const Color(0xFFFF2D55);
      case 'orange':
        return const Color(0xFFFF9500);
      case 'green':
        return const Color(0xFF34C759);
      case 'teal':
        return const Color(0xFF5AC8FA);
      case 'red':
        return const Color(0xFFFF3B30);
      case 'amber':
        return const Color(0xFFFFCC00);
      case 'indigo':
        return const Color(0xFF5E5CE6);
      case 'cyan':
        return const Color(0xFF32ADE6);
      default:
        return const Color(0xFF007AFF);
    }
  }

  Future<void> _pickImage() async {
    if (!mounted) return;
    setState(() {
      _isImageLoading = true;
    });

    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        if (!mounted) return;
        setState(() {
          _selectedImageBytes = bytes;
          _selectedImageName = pickedFile.name;
          _imageCleared = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error picking image: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (!mounted) return;
      setState(() {
        _isImageLoading = false;
      });
    }
  }

  void _removeImage() {
    if (!mounted) return;
    setState(() {
      _selectedImageBytes = null;
      _selectedImageName = null;
      _existingImagePath = null;
      _imageCleared = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final avatarProvider = Provider.of<AvatarProvider>(context, listen: false);
    final isDesktop = MediaQuery.of(context).size.width > 900;
    final theme = Theme.of(context);
    final personaColor = _getColorFromString(_selectedColor);

    void updateAvatar() {
      if (_nameController.text.trim().isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Enter a name.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      if (!mounted) return;
      avatarProvider.updateAvatar(
        widget.avatar.id,
        name: _nameController.text.trim(),
        color: _selectedColor,
        icon: _selectedIcon,
        imageBytes: _selectedImageBytes,
        imageName: _selectedImageName,
        clearImagePath: _imageCleared,
      );

      if (!mounted) return;
      Navigator.of(context).pop();
    }

    void cancelEditing() {
      if (!mounted) return;
      Navigator.of(context).pop();
    }

    void confirmDelete() {
      showDialog(
        context: context,
        builder:
            (context) => AlertDialog(
              title: const Text('Delete avatar?'),
              content: const Text(
                'This will permanently delete this avatar and all associated voice samples. This action cannot be undone.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    if (!mounted) return;
                    avatarProvider.removeAvatar(widget.avatar.id);
                    Navigator.of(context).pop();
                    Navigator.of(context).pop();
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: theme.colorScheme.error,
                  ),
                  child: const Text('Delete'),
                ),
              ],
            ),
      );
    }

    Widget sectionLabel(String text) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text, style: theme.textTheme.titleSmall),
      );
    }

    final displayName =
        _nameController.text.trim().isEmpty
            ? 'New avatar'
            : _nameController.text.trim();
    final shownPath =
        _imageCleared || _selectedImageBytes != null ? null : _existingImagePath;

    Widget boardRow() {
      return BoardPersonaRow(
        color: personaColor,
        icon: _selectedIcon,
        imageBytes: _selectedImageBytes,
        imagePath: shownPath,
        name: displayName,
        subtitle:
            '${widget.avatar.voices.length} ${widget.avatar.voices.length == 1 ? 'clip' : 'clips'}',
        markBusy: _isImageLoading,
        onMarkTap: _pickImage,
      );
    }

    Widget photoAction() {
      final hasPhoto = _selectedImageBytes != null || shownPath != null;
      return TextButton(
        style: TextButton.styleFrom(
          minimumSize: Size(0, isDesktop ? 40 : 44),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          padding: EdgeInsets.zero,
        ),
        onPressed:
            _isImageLoading ? null : (hasPhoto ? _removeImage : _pickImage),
        child: Text(hasPhoto ? 'Remove photo' : 'Add photo'),
      );
    }

    Widget saveButton() {
      return FilledButton(
        style: FilledButton.styleFrom(
          minimumSize: Size(
            isDesktop ? 160 : double.infinity,
            isDesktop ? 44 : 48,
          ),
        ),
        onPressed: updateAvatar,
        child: const Text('Save'),
      );
    }

    Widget buildFormSection({required bool includeBoard}) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (includeBoard) ...[
            boardRow(),
            const SizedBox(height: 4),
            photoAction(),
            const SizedBox(height: 28),
          ],
          TextField(
            controller: _nameController,
            autofocus: true,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(labelText: 'Name'),
            onSubmitted: (_) => updateAvatar(),
          ),
          const SizedBox(height: 28),
          sectionLabel('Icon'),
          PersonaIconChoices(
            icons: avatarProvider.predefinedIcons,
            selected: _selectedIcon,
            color: personaColor,
            colorName: _selectedColor,
            onSelected: (icon) => setState(() => _selectedIcon = icon),
          ),
          const SizedBox(height: 28),
          sectionLabel('Color'),
          PersonaColorChoices(
            colors: avatarProvider.predefinedColors,
            selected: _selectedColor,
            colorFor: _getColorFromString,
            onSelected: (color) => setState(() => _selectedColor = color),
          ),
          const SizedBox(height: 32),
          saveButton(),
          const SizedBox(height: 8),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: theme.colorScheme.error,
              minimumSize: Size(0, isDesktop ? 40 : 48),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: EdgeInsets.zero,
            ),
            onPressed: confirmDelete,
            child: const Text('Delete avatar'),
          ),
        ],
      );
    }

    return Focus(
      autofocus: true,
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent) {
          if (event.logicalKey == LogicalKeyboardKey.escape) {
            cancelEditing();
            return KeyEventResult.handled;
          }
          if (event.logicalKey == LogicalKeyboardKey.enter &&
              (HardwareKeyboard.instance.isControlPressed ||
                  HardwareKeyboard.instance.isMetaPressed)) {
            updateAvatar();
            return KeyEventResult.handled;
          }
        }
        return KeyEventResult.ignored;
      },
      child: Scaffold(
        backgroundColor: theme.colorScheme.surfaceContainerHighest,
        appBar: AppBar(
          title: Text(
            'Edit avatar',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontSize: 17,
              letterSpacing: 0,
            ),
          ),
          centerTitle: false,
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            tooltip: 'Back',
            constraints: BoxConstraints(
              minWidth: isDesktop ? 40 : 44,
              minHeight: isDesktop ? 40 : 44,
            ),
            onPressed: cancelEditing,
          ),
        ),
        body:
            isDesktop
                ? Padding(
                  padding: const EdgeInsets.fromLTRB(32, 8, 32, 32),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 5,
                        child: SingleChildScrollView(
                          child: buildFormSection(includeBoard: false),
                        ),
                      ),
                      const SizedBox(width: 48),
                      Expanded(
                        flex: 4,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            boardRow(),
                            const SizedBox(height: 4),
                            photoAction(),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
                : SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    8,
                    20,
                    24 + MediaQuery.viewInsetsOf(context).bottom,
                  ),
                  child: buildFormSection(includeBoard: true),
                ),
      ),
    );
  }
}
