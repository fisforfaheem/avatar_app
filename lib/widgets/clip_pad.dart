import 'package:flutter/material.dart';
import '../config/theme_config.dart';

/// A cue-sheet line. Owns no audio player — only paints idle, selected, and playing.
class ClipPad extends StatefulWidget {
  final String name;
  final Duration duration;
  final Color personaColor;
  final String? personaColorName;
  final bool isPlaying;
  final Duration? elapsed;
  final bool selected;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onSecondaryTap;
  final Widget? leading;
  final Widget? trailing;

  const ClipPad({
    super.key,
    required this.name,
    required this.duration,
    required this.personaColor,
    this.personaColorName,
    this.isPlaying = false,
    this.selected = false,
    this.elapsed,
    this.onTap,
    this.onLongPress,
    this.onSecondaryTap,
    this.leading,
    this.trailing,
  });

  @override
  State<ClipPad> createState() => _ClipPadState();
}

class _ClipPadState extends State<ClipPad> {
  bool _pressed = false;
  bool _hovered = false;
  bool _focused = false;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    final total = duration.inSeconds;
    final minutes = total ~/ 60;
    final seconds = total % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final isMobile = MediaQuery.sizeOf(context).width < 600;
    final minHeight =
        isMobile
            ? AppTheme.padMinHeightMobile
            : AppTheme.padMinHeightDesktop;

    final playing = widget.isPlaying;
    final ink = theme.colorScheme.onSurface;
    final muted = theme.colorScheme.onSurfaceVariant;
    final showSelection = !playing && (_focused || widget.selected);
    final wash =
        playing
            ? widget.personaColor.withAlpha(28)
            : showSelection
            ? ink.withAlpha(18)
            : _hovered
            ? ink.withAlpha(10)
            : Colors.transparent;

    Duration? progressDuration = widget.duration;
    if (progressDuration == Duration.zero && widget.elapsed != null) {
      progressDuration = null;
    }
    final elapsed = widget.elapsed ?? Duration.zero;
    final progress =
        playing &&
                progressDuration != null &&
                progressDuration.inMilliseconds > 0
            ? (elapsed.inMilliseconds / progressDuration.inMilliseconds).clamp(
              0.0,
              1.0,
            )
            : null;

    final durationLabel =
        playing && widget.elapsed != null
            ? _formatDuration(widget.elapsed!)
            : _formatDuration(widget.duration);

    final duration =
        reduceMotion ? Duration.zero : AppTheme.motionDuration;
    final markColor = playing ? widget.personaColor : muted;

    return Semantics(
      button: true,
      label: playing ? 'Stop ${widget.name}' : 'Play ${widget.name}',
      child: FocusableActionDetector(
        focusNode: _focusNode,
        onShowFocusHighlight: (value) {
          if (_focused == value) return;
          setState(() => _focused = value);
        },
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap?.call();
              return null;
            },
          ),
        },
        child: MouseRegion(
          cursor:
              widget.onTap == null
                  ? MouseCursor.defer
                  : SystemMouseCursors.click,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: GestureDetector(
            onTapDown:
                widget.onTap == null
                    ? null
                    : (_) => setState(() => _pressed = true),
            onTapUp:
                widget.onTap == null
                    ? null
                    : (_) => setState(() => _pressed = false),
            onTapCancel:
                widget.onTap == null
                    ? null
                    : () => setState(() => _pressed = false),
            onTap: widget.onTap,
            onLongPress: widget.onLongPress,
            onSecondaryTap: widget.onSecondaryTap,
            child: AnimatedContainer(
              duration: duration,
              curve: AppTheme.motionCurve,
              constraints: BoxConstraints(minHeight: minHeight),
              decoration: BoxDecoration(
                color: _pressed ? ink.withAlpha(24) : wash,
                borderRadius: BorderRadius.circular(AppTheme.padRadius),
              ),
              child: Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 6, 10, 6),
                    child: Row(
                      children: [
                        if (widget.leading != null) widget.leading!,
                        SizedBox(
                          width: 28,
                          child:
                              playing
                                  ? _PlayMark(
                                    color: markColor,
                                    reduceMotion: reduceMotion,
                                  )
                                  : Icon(
                                    Icons.play_arrow_rounded,
                                    size: 20,
                                    color: markColor,
                                  ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            widget.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontSize: isMobile ? 15 : 16,
                              height: 1.2,
                              fontWeight:
                                  playing || showSelection
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                              color: ink,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          durationLabel,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: playing ? ink : muted,
                            fontFeatures: const [
                              FontFeature.tabularFigures(),
                            ],
                          ),
                        ),
                        if (widget.trailing != null) widget.trailing!,
                      ],
                    ),
                  ),
                  if (playing)
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 0,
                      child: SizedBox(
                        height: 2,
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 2,
                          backgroundColor: widget.personaColor.withAlpha(40),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            widget.personaColor,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ring and center mark used while a clip is playing.
class _PlayMark extends StatelessWidget {
  final Color color;
  final bool reduceMotion;

  const _PlayMark({required this.color, required this.reduceMotion});

  @override
  Widget build(BuildContext context) {
    final mark = Container(
      width: 7,
      height: 7,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(1.5),
      ),
    );
    if (reduceMotion) return mark;
    return SizedBox(
      width: 22,
      height: 22,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            strokeWidth: 2.5,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
          mark,
        ],
      ),
    );
  }
}
