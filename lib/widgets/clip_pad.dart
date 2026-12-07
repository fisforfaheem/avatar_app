import 'package:flutter/material.dart';
import '../config/theme_config.dart';

/// Quiet-desk clip pad. Owns no audio player — only paints idle/playing state.
class ClipPad extends StatefulWidget {
  final String name;
  final Duration duration;
  final Color personaColor;
  final String? personaColorName;
  final bool isPlaying;
  final Duration? elapsed;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onSecondaryTap;
  final Widget? trailing;

  const ClipPad({
    super.key,
    required this.name,
    required this.duration,
    required this.personaColor,
    this.personaColorName,
    this.isPlaying = false,
    this.elapsed,
    this.onTap,
    this.onLongPress,
    this.onSecondaryTap,
    this.trailing,
  });

  @override
  State<ClipPad> createState() => _ClipPadState();
}

class _ClipPadState extends State<ClipPad> {
  bool _pressed = false;

  String _formatDuration(Duration duration) {
    final total = duration.inSeconds;
    final minutes = total ~/ 60;
    final seconds = total % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  Color _inkOnFill() {
    final name = widget.personaColorName;
    if (name != null) {
      return AppTheme.inkOnPersonaFill(name);
    }
    // Fall back on luminance when only a Color is provided.
    return widget.personaColor.computeLuminance() > 0.55
        ? AppTheme.lightInk
        : Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final isMobile = MediaQuery.sizeOf(context).width < 600;
    final minHeight =
        isMobile
            ? AppTheme.padMinHeightMobile
            : AppTheme.padMinHeightDesktop;

    final playing = widget.isPlaying;
    final fill =
        playing
            ? widget.personaColor
            : AppTheme.padSurface(brightness);
    final ink = playing ? _inkOnFill() : theme.colorScheme.onSurface;
    final muted = playing ? ink.withAlpha(200) : theme.colorScheme.onSurfaceVariant;
    final markColor = playing ? ink : widget.personaColor;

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

    final scale = (!reduceMotion && _pressed) ? 0.98 : 1.0;
    final duration =
        reduceMotion ? Duration.zero : AppTheme.motionDuration;

    return GestureDetector(
      onTapDown: widget.onTap == null ? null : (_) => setState(() => _pressed = true),
      onTapUp: widget.onTap == null ? null : (_) => setState(() => _pressed = false),
      onTapCancel: widget.onTap == null ? null : () => setState(() => _pressed = false),
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      onSecondaryTap: widget.onSecondaryTap,
      child: AnimatedScale(
        scale: scale,
        duration: duration,
        curve: AppTheme.motionCurve,
        child: AnimatedContainer(
          duration: duration,
          curve: AppTheme.motionCurve,
          constraints: BoxConstraints(minHeight: minHeight),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(AppTheme.padRadius),
            border: Border.all(
              color:
                  playing
                      ? widget.personaColor
                      : AppTheme.hairline(brightness),
              width: 1,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppTheme.padRadius),
            child: Stack(
              children: [
                // 3px persona bar on the left when idle
                if (!playing)
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    child: Container(
                      width: 3,
                      color: widget.personaColor,
                    ),
                  ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    playing ? 16 : 18,
                    14,
                    16,
                    14,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        playing
                            ? Icons.stop_rounded
                            : Icons.play_arrow_rounded,
                        size: 22,
                        color: markColor,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          widget.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: isMobile ? 14 : 15,
                            fontWeight:
                                playing ? FontWeight.w600 : FontWeight.w500,
                            letterSpacing: 0,
                            color: ink,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        durationLabel,
                        style: TextStyle(
                          fontFamily: AppTheme.monoFontFamily,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0,
                          color: muted,
                        ),
                      ),
                      if (widget.trailing != null) ...[
                        const SizedBox(width: 8),
                        widget.trailing!,
                      ],
                    ],
                  ),
                ),
                if (progress != null)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: SizedBox(
                      height: 2,
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 2,
                        backgroundColor: ink.withAlpha(40),
                        valueColor: AlwaysStoppedAnimation<Color>(ink),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
