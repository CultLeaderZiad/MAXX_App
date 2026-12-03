import 'package:material_ui/material_ui.dart';
import 'package:maxx/core/theme/maxx_colors.dart';
import 'package:maxx/core/theme/maxx_theme.dart';

/// A designed placeholder: a dark gold gradient, an icon and a short label.
///
/// Used as the visual for supplements and as the fallback when a network
/// image (a YouTube thumbnail, a cover) is missing or fails to load, so a
/// card never shows a broken image.
class CoverArt extends StatelessWidget {
  const CoverArt({
    required this.icon,
    this.label,
    this.imageUrl,
    this.height = 120,
    this.width,
    this.overlay,
    super.key,
  });

  final IconData icon;
  final String? label;
  final String? imageUrl;
  final double height;
  final double? width;

  /// Drawn on top of the image or placeholder, centred (a play button).
  final Widget? overlay;

  @override
  Widget build(BuildContext context) {
    final colors = context.maxx;
    final labelText = Text(
      (label ?? '').toUpperCase(),
      maxLines: 1,
      style: TextStyle(
        color: colors.gold,
        fontSize: 11,
        letterSpacing: 1.6,
        fontWeight: FontWeight.w700,
      ),
    );
    final placeholder = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors.gold.withValues(alpha: 0.28),
            colors.bgElevated,
            colors.bgSurface,
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -18,
            bottom: -18,
            child: Icon(
              icon,
              size: height * 0.9,
              color: colors.gold.withValues(alpha: 0.08),
            ),
          ),
          if (overlay == null)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: height * 0.3, color: colors.gold),
                    if (label != null) ...[
                      const SizedBox(height: 6),
                      FittedBox(fit: BoxFit.scaleDown, child: labelText),
                    ],
                  ],
                ),
              ),
            )
          else if (label != null)
            PositionedDirectional(start: 12, bottom: 10, child: labelText),
        ],
      ),
    );
    final url = imageUrl;
    final picture = url == null || url.isEmpty
        ? placeholder
        : Image.network(
            url,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => placeholder,
          );
    return Semantics(
      image: true,
      label: label,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(MaxxRadius.md),
        child: SizedBox(
          height: height,
          width: width ?? double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              picture,
              if (overlay != null) Center(child: overlay),
            ],
          ),
        ),
      ),
    );
  }
}

/// Round play button drawn over a video thumbnail.
class PlayBadge extends StatelessWidget {
  const PlayBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.maxx;
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colors.bgPrimary.withValues(alpha: 0.75),
        border: Border.all(color: colors.gold, width: 1.5),
      ),
      child: Icon(Icons.play_arrow_rounded, color: colors.gold, size: 34),
    );
  }
}

/// Icon for a supplement, picked from its category.
IconData supplementIcon(String category) {
  final lower = category.toLowerCase();
  if (lower.contains('sleep')) return Icons.bedtime_outlined;
  if (lower.contains('focus')) return Icons.bolt_outlined;
  if (lower.contains('hormone')) return Icons.wb_sunny_outlined;
  if (lower.contains('jaw')) return Icons.face_outlined;
  if (lower.contains('perform')) return Icons.fitness_center;
  return Icons.favorite_border;
}
