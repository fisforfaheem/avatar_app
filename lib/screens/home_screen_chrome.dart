part of 'home_screen.dart';

// Helper widget for keyboard shortcut row
class _ShortcutRow extends StatefulWidget {
  final String shortcut;
  final String description;
  final bool isDarkMode;

  const _ShortcutRow({
    required this.shortcut,
    required this.description,
    this.isDarkMode = false,
  });

  @override
  State<_ShortcutRow> createState() => _ShortcutRowState();
}

class _ShortcutRowState extends State<_ShortcutRow> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        decoration: BoxDecoration(
          color:
              _isHovering
                  ? (widget.isDarkMode
                      ? theme.colorScheme.surfaceContainerHighest.withAlpha(128)
                      : theme.colorScheme.primaryContainer.withAlpha(20))
                  : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color:
                    widget.isDarkMode
                        ? theme.colorScheme.surfaceContainerHighest
                        : _isHovering
                        ? theme.colorScheme.primaryContainer.withAlpha(32)
                        : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color:
                      widget.isDarkMode
                          ? _isHovering
                              ? theme.colorScheme.primary.withAlpha(80)
                              : theme.colorScheme.outline
                          : _isHovering
                          ? theme.colorScheme.primary.withAlpha(32)
                          : Colors.grey.shade300,
                  width: _isHovering ? 1.5 : 1.0,
                ),
                boxShadow:
                    _isHovering
                        ? [
                          BoxShadow(
                            color: theme.colorScheme.primary.withAlpha(20),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ]
                        : null,
              ),
              child: Text(
                widget.shortcut,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontWeight: _isHovering ? FontWeight.w700 : FontWeight.w600,
                  color:
                      _isHovering
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurface,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              widget.description,
              style: TextStyle(
                color: theme.colorScheme.onSurface,
                fontWeight: _isHovering ? FontWeight.w500 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Custom badge widget
class _CustomBadge extends StatelessWidget {
  final Widget child;
  final String label;

  const _CustomBadge({required this.child, required this.label});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        Positioned(
          top: -8,
          right: -8,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              shape: BoxShape.circle,
            ),
            constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
            child: Center(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 10,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// Hover animated container widget
class _HoverAnimatedContainer extends StatefulWidget {
  final Widget Function(BuildContext, bool) builder;

  const _HoverAnimatedContainer({required this.builder});

  @override
  State<_HoverAnimatedContainer> createState() =>
      _HoverAnimatedContainerState();
}

class _HoverAnimatedContainerState extends State<_HoverAnimatedContainer> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    // Only use hover effect on desktop/web platforms
    final bool isMobile = MediaQuery.of(context).size.width < 600;

    return MouseRegion(
      onEnter: (_) => isMobile ? null : setState(() => _isHovering = true),
      onExit: (_) => isMobile ? null : setState(() => _isHovering = false),
      cursor: SystemMouseCursors.click,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: _isHovering ? 1.0 : 0.0),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutBack,
        builder: (context, value, child) {
          return Transform.translate(
            offset: Offset(0, value * -4.0),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              child: widget.builder(context, _isHovering),
            ),
          );
        },
      ),
    );
  }
}

// Hover button widget
class _HoverButton extends StatefulWidget {
  final Widget Function(BuildContext, bool) builder;
  final VoidCallback onPressed;

  const _HoverButton({required this.builder, required this.onPressed});

  @override
  State<_HoverButton> createState() => _HoverButtonState();
}

class _HoverButtonState extends State<_HoverButton> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    // Only use hover effect on desktop/web platforms
    final bool isMobile = MediaQuery.of(context).size.width < 600;

    return MouseRegion(
      onEnter: (_) => isMobile ? null : setState(() => _isHovering = true),
      onExit: (_) => isMobile ? null : setState(() => _isHovering = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onPressed,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: _isHovering ? 1.0 : 0.0),
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutBack,
          builder: (context, value, child) {
            return Transform.scale(
              scale: 1.0 + (value * 0.05),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                child: widget.builder(context, _isHovering),
              ),
            );
          },
        ),
      ),
    );
  }
}

// Hover icon button widget
class _HoverIconButton extends StatefulWidget {
  final IconData icon;
  final double size;
  final Color color;
  final Color hoverColor;
  final String tooltip;
  final VoidCallback onPressed;

  const _HoverIconButton({
    required this.icon,
    required this.size,
    required this.color,
    required this.hoverColor,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  State<_HoverIconButton> createState() => _HoverIconButtonState();
}

class _HoverIconButtonState extends State<_HoverIconButton> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    // Only use hover effect on desktop/web platforms
    final bool isMobile = MediaQuery.of(context).size.width < 600;

    return MouseRegion(
      onEnter: (_) => isMobile ? null : setState(() => _isHovering = true),
      onExit: (_) => isMobile ? null : setState(() => _isHovering = false),
      cursor: SystemMouseCursors.click,
      child: Tooltip(
        message: widget.tooltip,
        child: IconButton(
          icon: TweenAnimationBuilder<double>(
            tween: Tween<double>(
              begin: 0,
              end: _isHovering && !isMobile ? 1.0 : 0.0,
            ),
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutBack,
            builder: (context, value, child) {
              Widget iconWidget = Icon(
                widget.icon,
                size: widget.size,
                color: _isHovering ? widget.hoverColor : widget.color,
              );

              if (isMobile) {
                return iconWidget;
              } else {
                return Transform.scale(
                  scale: 1.0 + (value * 0.2),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color:
                          _isHovering
                              ? widget.hoverColor.withAlpha(20)
                              : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(4),
                    child: iconWidget,
                  ),
                );
              }
            },
          ),
          onPressed: widget.onPressed,
          padding: EdgeInsets.zero,
          constraints: BoxConstraints(
            minWidth: widget.size + 12,
            minHeight: widget.size + 12,
          ),
        ),
      ),
    );
  }
}

// Hover text button widget
class _HoverTextButton extends StatefulWidget {
  final String text;
  final VoidCallback onPressed;
  final Color primaryColor;

  const _HoverTextButton({
    required this.text,
    required this.onPressed,
    required this.primaryColor,
  });

  @override
  State<_HoverTextButton> createState() => _HoverTextButtonState();
}

class _HoverTextButtonState extends State<_HoverTextButton> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: TextButton(
        onPressed: widget.onPressed,
        style: TextButton.styleFrom(
          foregroundColor: widget.primaryColor,
          backgroundColor:
              _isHovering
                  ? widget.primaryColor.withAlpha(20)
                  : Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Text(
          widget.text,
          style: TextStyle(
            color: widget.primaryColor,
            fontWeight: _isHovering ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

// Hover list tile widget
class _HoverListTile extends StatefulWidget {
  final String title;
  final Widget subtitle;
  final Widget leading;
  final Widget Function(BuildContext, bool) trailing;
  final VoidCallback onTap;

  const _HoverListTile({
    required this.title,
    required this.subtitle,
    required this.leading,
    required this.trailing,
    required this.onTap,
  });

  @override
  State<_HoverListTile> createState() => _HoverListTileState();
}

class _HoverListTileState extends State<_HoverListTile> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color:
              _isHovering
                  ? (isDarkMode
                      ? theme.colorScheme.surfaceContainerHighest
                      : theme.colorScheme.primaryContainer.withAlpha(20))
                  : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: ListTile(
          title: Text(
            widget.title,
            style: TextStyle(
              fontWeight: _isHovering ? FontWeight.w600 : FontWeight.w500,
              color: theme.colorScheme.onSurface,
            ),
          ),
          subtitle: widget.subtitle,
          leading: widget.leading,
          trailing: widget.trailing(context, _isHovering),
          onTap: widget.onTap,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }
}

// Animated Icon Button for app bar icons
class _AnimatedIconButton extends StatefulWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color color;
  final Color hoverColor;
  final double size;
  final bool isDisabled;
  final bool useContainer;
  final Color? containerColor;
  final Color? containerHoverColor;
  final bool useAnimatedSwitcher;
  final Key? switcherKey;

  const _AnimatedIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    required this.color,
    required this.hoverColor,
    required this.size,
    this.isDisabled = false,
    this.useContainer = false,
    this.containerColor,
    this.containerHoverColor,
    this.useAnimatedSwitcher = false,
    this.switcherKey,
  });

  @override
  State<_AnimatedIconButton> createState() => _AnimatedIconButtonState();
}

class _AnimatedIconButtonState extends State<_AnimatedIconButton> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    // Only use hover effect on desktop/web platforms
    final bool isMobile = MediaQuery.of(context).size.width < 600;
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return MouseRegion(
      onEnter:
          (_) =>
              isMobile || widget.isDisabled
                  ? null
                  : setState(() => _isHovering = true),
      onExit:
          (_) =>
              isMobile || widget.isDisabled
                  ? null
                  : setState(() => _isHovering = false),
      cursor:
          widget.isDisabled
              ? SystemMouseCursors.forbidden
              : SystemMouseCursors.click,
      child: Tooltip(
        message: widget.tooltip,
        child: IconButton(
          icon: TweenAnimationBuilder<double>(
            tween: Tween<double>(
              begin: 0,
              end: _isHovering && !widget.isDisabled ? 1.0 : 0.0,
            ),
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutBack,
            builder: (context, value, child) {
              Widget iconWidget =
                  widget.useAnimatedSwitcher
                      ? AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        transitionBuilder: (
                          Widget child,
                          Animation<double> animation,
                        ) {
                          return ScaleTransition(
                            scale: animation,
                            child: child,
                          );
                        },
                        child: Icon(
                          widget.icon,
                          key: widget.switcherKey,
                          size: widget.size,
                          color:
                              widget.isDisabled
                                  ? theme.colorScheme.onSurface.withAlpha(64)
                                  : Color.lerp(
                                    widget.color,
                                    widget.hoverColor,
                                    value,
                                  ),
                        ),
                      )
                      : Icon(
                        widget.icon,
                        size: widget.size,
                        color:
                            widget.isDisabled
                                ? theme.colorScheme.onSurface.withAlpha(64)
                                : Color.lerp(
                                  widget.color,
                                  widget.hoverColor,
                                  value,
                                ),
                      );

              if (widget.useContainer) {
                return Transform.scale(
                  scale: 1.0 + (value * 0.15),
                  child: Container(
                    padding: EdgeInsets.all(widget.size * 0.3),
                    decoration: BoxDecoration(
                      color:
                          widget.isDisabled
                              ? (widget.containerColor ?? Colors.transparent)
                                  .withAlpha(128)
                              : widget.containerColor,
                      shape: BoxShape.circle,
                      boxShadow:
                          _isHovering && !widget.isDisabled
                              ? [
                                BoxShadow(
                                  color: widget.hoverColor.withAlpha(20),
                                  blurRadius: 4,
                                  spreadRadius: 1,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                              : null,
                    ),
                    child: iconWidget,
                  ),
                );
              } else {
                return Transform.scale(
                  scale: 1.0 + (value * 0.2),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color:
                          _isHovering && !widget.isDisabled
                              ? widget.hoverColor.withAlpha(20)
                              : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(4),
                    child: iconWidget,
                  ),
                );
              }
            },
          ),
          onPressed: widget.isDisabled ? null : widget.onPressed,
          splashRadius: 24,
        ),
      ),
    );
  }
}

// Animated Popup Menu Button
class _AnimatedPopupMenuButton<T> extends StatefulWidget {
  final String tooltip;
  final IconData icon;
  final double iconSize;
  final Color color;
  final Color hoverColor;
  final bool enabled;
  final PopupMenuItemBuilder<T> itemBuilder;
  final PopupMenuItemSelected<T>? onSelected;

  const _AnimatedPopupMenuButton({
    required this.tooltip,
    required this.icon,
    required this.iconSize,
    required this.color,
    required this.hoverColor,
    required this.enabled,
    required this.itemBuilder,
    this.onSelected,
  });

  @override
  State<_AnimatedPopupMenuButton<T>> createState() =>
      _AnimatedPopupMenuButtonState<T>();
}

class _AnimatedPopupMenuButtonState<T>
    extends State<_AnimatedPopupMenuButton<T>> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    // Only use hover effect on desktop/web platforms
    final bool isMobile = MediaQuery.of(context).size.width < 600;
    final theme = Theme.of(context);

    return MouseRegion(
      onEnter:
          (_) =>
              isMobile || !widget.enabled
                  ? null
                  : setState(() => _isHovering = true),
      onExit:
          (_) =>
              isMobile || !widget.enabled
                  ? null
                  : setState(() => _isHovering = false),
      cursor:
          widget.enabled
              ? SystemMouseCursors.click
              : SystemMouseCursors.forbidden,
      child: PopupMenuButton<T>(
        tooltip: widget.tooltip,
        enabled: widget.enabled,
        itemBuilder: widget.itemBuilder,
        onSelected: widget.onSelected,
        icon: TweenAnimationBuilder<double>(
          tween: Tween<double>(
            begin: 0,
            end: _isHovering && widget.enabled ? 1.0 : 0.0,
          ),
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutBack,
          builder: (context, value, child) {
            return Transform.scale(
              scale: 1.0 + (value * 0.2),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  color:
                      _isHovering && widget.enabled
                          ? widget.hoverColor.withAlpha(20)
                          : Colors.transparent,
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(4),
                child: Icon(
                  widget.icon,
                  size: widget.iconSize,
                  color:
                      widget.enabled
                          ? Color.lerp(widget.color, widget.hoverColor, value)
                          : theme.colorScheme.onSurface.withAlpha(64),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// Custom shimmer animation for text
class AnimatedShimmer extends StatefulWidget {
  final Widget child;

  const AnimatedShimmer({super.key, required this.child});

  @override
  State<AnimatedShimmer> createState() => _AnimatedShimmerState();
}

class _AnimatedShimmerState extends State<AnimatedShimmer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);

    _animation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Opacity(opacity: _animation.value, child: widget.child);
      },
    );
  }
}

// Animated AppBar that slides in from the top with fade effect
class AnimatedAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Animation<double> animation;
  final String title;
  final bool isMobile;
  final List<Widget> actions;
  final ThemeData theme;

  const AnimatedAppBar({
    super.key,
    required this.animation,
    required this.title,
    required this.isMobile,
    required this.actions,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, -1),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutQuint)),
      child: FadeTransition(
        opacity: animation,
        child: AppBar(
          title: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
              fontSize: isMobile ? 16 : 18,
              color: theme.colorScheme.onSurface,
            ),
          ),
          centerTitle: true,
          elevation: 0,
          backgroundColor: Colors.transparent,
          foregroundColor: theme.colorScheme.onSurface,
          actions: actions,
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
