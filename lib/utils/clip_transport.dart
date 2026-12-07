/// What the next tap on a voice clip should do.
enum ClipTransport { pause, resume, start }

/// Pause the clip that is playing, resume it if it is the paused clip, otherwise start it.
ClipTransport nextClipTransport({
  required bool isCurrentClip,
  required bool isPlaying,
}) {
  if (!isCurrentClip) return ClipTransport.start;
  if (isPlaying) return ClipTransport.pause;
  return ClipTransport.resume;
}
