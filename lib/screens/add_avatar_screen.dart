import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../config/theme_config.dart';
import '../providers/avatar_provider.dart';
import '../widgets/persona_mark.dart';

class AddAvatarScreen extends StatefulWidget {
  const AddAvatarScreen({super.key});

  @override
  State<AddAvatarScreen> createState() => _AddAvatarScreenState();
}

class _AddAvatarScreenState extends State<AddAvatarScreen> {
  final TextEditingController _nameController = TextEditingController();
  late IconData _selectedIcon;
  late String _selectedColor;
  Uint8List? _selectedImageBytes;
  String? _selectedImageName;
  bool _isImageLoading = false;
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final avatarProvider = Provider.of<AvatarProvider>(context, listen: false);
    _selectedIcon = avatarProvider.predefinedIcons.first;
    _selectedColor = avatarProvider.predefinedColors.first;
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
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking image: $e'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      setState(() {
        _isImageLoading = false;
      });
    }
  }

  void _removeImage() {
    setState(() {
      _selectedImageBytes = null;
      _selectedImageName = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final avatarProvider = Provider.of<AvatarProvider>(context, listen: false);
    final isDesktop = MediaQuery.of(context).size.width > 900;
    final theme = Theme.of(context);
    final personaColor = _getColorFromString(_selectedColor);

    void createAvatar() {
      if (_nameController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enter a name for your avatar'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      Navigator.of(context).pop({
        'name': _nameController.text.trim(),
        'icon': _selectedIcon,
        'color': _selectedColor,
        'imageBytes': _selectedImageBytes,
        'imageName': _selectedImageName,
      });
    }

    void cancelCreation() {
      Navigator.of(context).pop();
    }

    Widget sectionLabel(String text) {
      return Text(
        text,
        style: theme.textTheme.titleMedium?.copyWith(letterSpacing: 0),
      );
    }

    Widget buildFormSection() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionLabel('Avatar image (optional)'),
          const SizedBox(height: 12),
          Center(
            child: GestureDetector(
              onTap: _isImageLoading ? null : _pickImage,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(AppTheme.padRadius),
                  border: Border.all(color: theme.colorScheme.outline),
                ),
                child:
                    _isImageLoading
                        ? Center(
                          child: CircularProgressIndicator(
                            color: theme.colorScheme.primary,
                          ),
                        )
                        : _selectedImageBytes != null
                        ? Stack(
                          fit: StackFit.expand,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(
                                AppTheme.padRadius - 1,
                              ),
                              child: Image.memory(
                                _selectedImageBytes!,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              top: 4,
                              right: 4,
                              child: Material(
                                color: theme.colorScheme.surface.withAlpha(220),
                                shape: const CircleBorder(),
                                child: InkWell(
                                  customBorder: const CircleBorder(),
                                  onTap: _removeImage,
                                  child: Padding(
                                    padding: const EdgeInsets.all(4.0),
                                    child: Icon(
                                      Icons.close,
                                      color: theme.colorScheme.onSurface,
                                      size: 16,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        )
                        : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_photo_alternate_outlined,
                              size: 32,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Tap to add image',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
              ),
            ),
          ),
          const SizedBox(height: 28),
          sectionLabel('Avatar name'),
          const SizedBox(height: 8),
          TextField(
            controller: _nameController,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Enter a name for your avatar',
            ),
            onSubmitted: (_) => createAvatar(),
          ),
          const SizedBox(height: 28),
          sectionLabel('Choose an icon'),
          const SizedBox(height: 12),
          _buildIconRow(avatarProvider.predefinedIcons),
          const SizedBox(height: 28),
          sectionLabel('Choose a color'),
          const SizedBox(height: 12),
          _buildColorRow(avatarProvider.predefinedColors),
          if (!isDesktop) ...[
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: createAvatar,
                child: const Text('Create'),
              ),
            ),
          ],
        ],
      );
    }

    Widget buildPreviewSection() {
      final displayName =
          _nameController.text.trim().isEmpty
              ? 'Your avatar'
              : _nameController.text.trim();

      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(AppTheme.padRadius),
          border: Border.all(color: theme.colorScheme.outline),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Preview',
              style: theme.textTheme.titleMedium?.copyWith(letterSpacing: 0),
            ),
            const SizedBox(height: 24),
            // Same size as home persona mark
            PersonaMark(
              color: personaColor,
              icon: _selectedIcon,
              imageBytes: _selectedImageBytes,
              name: displayName,
              size: 40,
            ),
            const SizedBox(height: 16),
            Text(
              displayName,
              style: theme.textTheme.titleMedium?.copyWith(letterSpacing: 0),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'How this persona appears on the board',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
            if (isDesktop) ...[
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: createAvatar,
                  child: const Text('Create'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: cancelCreation,
                  child: const Text('Cancel'),
                ),
              ),
            ],
          ],
        ),
      );
    }

    return Focus(
      autofocus: true,
      onKeyEvent:
          isDesktop
              ? (node, event) {
                if (event is KeyDownEvent) {
                  if (event.logicalKey == LogicalKeyboardKey.escape) {
                    cancelCreation();
                    return KeyEventResult.handled;
                  }
                  if (event.logicalKey == LogicalKeyboardKey.enter &&
                      (HardwareKeyboard.instance.isControlPressed ||
                          HardwareKeyboard.instance.isMetaPressed)) {
                    createAvatar();
                    return KeyEventResult.handled;
                  }
                }
                return KeyEventResult.ignored;
              }
              : null,
      child: Scaffold(
        backgroundColor: theme.colorScheme.surfaceContainerHighest,
        appBar: AppBar(
          title: Text(
            'Create avatar',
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
            onPressed: cancelCreation,
          ),
          actions: [
            if (!isDesktop)
              TextButton(
                onPressed: createAvatar,
                child: const Text('Create'),
              ),
          ],
        ),
        body:
            isDesktop
                ? Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 3,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(32.0),
                        child: buildFormSection(),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: buildPreviewSection(),
                        ),
                      ),
                    ),
                  ],
                )
                : SingleChildScrollView(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      buildFormSection(),
                      const SizedBox(height: 28),
                      buildPreviewSection(),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
      ),
    );
  }

  Widget _buildIconRow(List<IconData> icons) {
    final theme = Theme.of(context);
    final personaColor = _getColorFromString(_selectedColor);

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children:
          icons.map((icon) {
            final isSelected = _selectedIcon == icon;
            return SizedBox(
              width: 36,
              height: 36,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => setState(() => _selectedIcon = icon),
                  customBorder: const CircleBorder(),
                  child: AnimatedContainer(
                    duration: AppTheme.motionDuration,
                    curve: AppTheme.motionCurve,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected ? personaColor : Colors.transparent,
                    ),
                    child: Icon(
                      icon,
                      size: 20,
                      color:
                          isSelected
                              ? AppTheme.inkOnPersonaFill(_selectedColor)
                              : theme.colorScheme.onSurface.withAlpha(102),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
    );
  }

  Widget _buildColorRow(List<String> colors) {
    final theme = Theme.of(context);

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children:
          colors.map((color) {
            final isSelected = _selectedColor == color;
            return GestureDetector(
              onTap: () => setState(() => _selectedColor = color),
              child: AnimatedContainer(
                duration: AppTheme.motionDuration,
                curve: AppTheme.motionCurve,
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: _getColorFromString(color),
                  shape: BoxShape.circle,
                  border:
                      isSelected
                          ? Border.all(
                            color: theme.colorScheme.onSurface,
                            width: 2,
                          )
                          : null,
                ),
              ),
            );
          }).toList(),
    );
  }
}
