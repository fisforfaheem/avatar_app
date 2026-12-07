import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../config/theme_config.dart';
import 'persona_mark.dart';

/// The same persona row the board uses: color bar, mark, name, clip count.
class BoardPersonaRow extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String? imagePath;
  final Uint8List? imageBytes;
  final String name;
  final String subtitle;
  final bool emphasized;
  final bool markBusy;
  final String markTooltip;
  final VoidCallback? onMarkTap;
  final List<Widget> actions;

  const BoardPersonaRow({
    super.key,
    required this.color,
    required this.icon,
    required this.name,
    required this.subtitle,
    this.imagePath,
    this.imageBytes,
    this.emphasized = false,
    this.markBusy = false,
    this.markTooltip = 'Add photo',
    this.onMarkTap,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isMobile = MediaQuery.sizeOf(context).width < 600;
    final target = isMobile ? 44.0 : 40.0;

    Widget mark = PersonaMark(
      color: color,
      icon: icon,
      imagePath: imageBytes == null ? imagePath : null,
      imageBytes: imageBytes,
      name: name,
      size: 40,
    );
    if (markBusy) {
      mark = SizedBox(
        width: 40,
        height: 40,
        child: CircularProgressIndicator(strokeWidth: 2, color: color),
      );
    }
    if (onMarkTap != null) {
      mark = Tooltip(
        message: markTooltip,
        child: InkWell(
          onTap: markBusy ? null : onMarkTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: target,
            height: target,
            child: Center(child: mark),
          ),
        ),
      );
    }

    return Row(
      children: [
        mark,
        const SizedBox(width: 14),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontSize: isMobile ? 16 : 18,
                  height: 1.15,
                  fontWeight: emphasized ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(subtitle, style: theme.textTheme.labelMedium),
            ],
          ),
        ),
        ...actions,
      ],
    );
  }
}

class PersonaIconChoices extends StatelessWidget {
  final List<IconData> icons;
  final IconData selected;
  final Color color;
  final String colorName;
  final ValueChanged<IconData> onSelected;

  const PersonaIconChoices({
    super.key,
    required this.icons,
    required this.selected,
    required this.color,
    required this.colorName,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isMobile = MediaQuery.sizeOf(context).width < 600;
    final target = isMobile ? 44.0 : 40.0;

    return Wrap(
      spacing: isMobile ? 4 : 8,
      runSpacing: 4,
      children: [
        for (final icon in icons)
          SizedBox(
            width: target,
            height: target,
            child: InkWell(
              onTap: () => onSelected(icon),
              customBorder: const CircleBorder(),
              child: Center(
                child: AnimatedContainer(
                  duration: AppTheme.motionDuration,
                  curve: AppTheme.motionCurve,
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: icon == selected ? color : Colors.transparent,
                  ),
                  child: Icon(
                    icon,
                    size: 20,
                    color:
                        icon == selected
                            ? AppTheme.inkOnPersonaFill(colorName)
                            : theme.colorScheme.onSurface.withAlpha(102),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class PersonaColorChoices extends StatelessWidget {
  final List<String> colors;
  final String selected;
  final Color Function(String name) colorFor;
  final ValueChanged<String> onSelected;

  const PersonaColorChoices({
    super.key,
    required this.colors,
    required this.selected,
    required this.colorFor,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isMobile = MediaQuery.sizeOf(context).width < 600;
    final target = isMobile ? 44.0 : 36.0;

    return Wrap(
      spacing: isMobile ? 2 : 6,
      runSpacing: 2,
      children: [
        for (final name in colors)
          Tooltip(
            message: name,
            child: SizedBox(
              width: target,
              height: target,
              child: InkWell(
                onTap: () => onSelected(name),
                customBorder: const CircleBorder(),
                child: Center(
                  child: AnimatedContainer(
                    duration: AppTheme.motionDuration,
                    curve: AppTheme.motionCurve,
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: colorFor(name),
                      shape: BoxShape.circle,
                      border:
                          name == selected
                              ? Border.all(
                                color: theme.colorScheme.onSurface,
                                width: 2,
                              )
                              : null,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
