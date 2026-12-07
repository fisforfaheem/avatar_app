import 'package:flutter/material.dart';

import '../config/theme_config.dart';
import '../models/avatar.dart';
import 'persona_mark.dart';

class AvatarGrid extends StatelessWidget {
  final List<Avatar> avatars;
  final VoidCallback onAddAvatar;

  const AvatarGrid({
    super.key,
    required this.avatars,
    required this.onAddAvatar,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 900;
    final isMobile = screenWidth < 600;

    final crossAxisCount =
        screenWidth > 1200
            ? 4
            : screenWidth > 900
            ? 3
            : screenWidth > 600
            ? 2
            : 1;

    final totalItems = avatars.length + 1;
    final rowCount = (totalItems / crossAxisCount).ceil();
    final minHeight = rowCount * (isMobile ? 160.0 : 180.0);

    return Container(
      constraints: BoxConstraints(minHeight: minHeight),
      child: GridView.count(
        crossAxisCount: crossAxisCount,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: isMobile ? 12 : 16,
        crossAxisSpacing: isMobile ? 12 : 16,
        childAspectRatio:
            isDesktop
                ? 1.4
                : isMobile
                ? 1.5
                : 1.35,
        children: [
          ...avatars.map((avatar) => AvatarTile(avatar: avatar)),
          AddAvatarTile(onTap: onAddAvatar),
        ],
      ),
    );
  }
}

class AvatarTile extends StatelessWidget {
  final Avatar avatar;

  const AvatarTile({super.key, required this.avatar});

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

  @override
  Widget build(BuildContext context) {
    final color = _getColorFromString(avatar.color);
    final theme = Theme.of(context);
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(AppTheme.padRadius),
      child: InkWell(
        onTap: () {
          Navigator.pushNamed(context, '/avatar/${avatar.id}');
        },
        borderRadius: BorderRadius.circular(AppTheme.padRadius),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.padRadius),
            border: Border.all(color: theme.colorScheme.outline),
          ),
          padding: EdgeInsets.all(isMobile ? 12.0 : 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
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
                  const Spacer(),
                  Text(
                    '${avatar.voices.length}',
                    style: theme.textTheme.labelMedium,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                avatar.name,
                style: theme.textTheme.titleMedium?.copyWith(
                  letterSpacing: 0,
                  fontSize: isMobile ? 15 : 16,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                '${avatar.voices.length} ${avatar.voices.length == 1 ? 'clip' : 'clips'}',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AddAvatarTile extends StatelessWidget {
  final VoidCallback onTap;

  const AddAvatarTile({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isMobile = MediaQuery.of(context).size.width < 600;
    final primaryColor = theme.colorScheme.primary;

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(AppTheme.padRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.padRadius),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.padRadius),
            border: Border.all(color: theme.colorScheme.outline),
          ),
          padding: EdgeInsets.all(isMobile ? 12.0 : 16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add, size: isMobile ? 28 : 32, color: primaryColor),
              const SizedBox(height: 8),
              Text(
                'Create avatar',
                style: theme.textTheme.titleMedium?.copyWith(
                  letterSpacing: 0,
                  color: primaryColor,
                  fontSize: isMobile ? 14 : 15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
