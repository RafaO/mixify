import 'package:flutter/material.dart';

/// Artwork from Spotify, or a placeholder if there is none. Nothing may cover
/// the artwork: Spotify's design guidelines do not allow it.
class CoverArt extends StatelessWidget {
  final String? url;
  final bool isCircle;
  final double radius;
  final IconData placeholder;

  const CoverArt(
    this.url, {
    super.key,
    this.isCircle = false,
    this.radius = 8,
    this.placeholder = Icons.music_note_rounded,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final empty = ColoredBox(
      color: colors.surfaceContainerHigh,
      child: Center(child: Icon(placeholder, color: colors.onSurfaceVariant)),
    );
    final image = url == null
        ? empty
        : Image.network(
            url!,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => empty,
            frameBuilder: (_, child, frame, wasLoaded) =>
                frame == null && !wasLoaded ? empty : child,
          );
    return AspectRatio(
      aspectRatio: 1,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(isCircle ? 1000 : radius),
        child: image,
      ),
    );
  }
}
