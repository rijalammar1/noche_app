import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/theme/app_theme.dart';
import 'package:nocturne/core/widgets/venue_art.dart';

/// Reusable network image for posters and covers.
///
/// - [VenueArt] sits underneath, so it is both the loading placeholder and the
///   error fallback (no layout jump, no broken-image icon).
/// - The photo fades in once its first frame is ready.
/// - [scrim] darkens the bottom so overlaid text stays readable.
class AppImage extends StatelessWidget {
  const AppImage({
    super.key,
    required this.url,
    required this.color,
    this.seed = 0,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.scrim = true,
    this.cacheWidth = 900,
  });

  final String? url;
  final Color color;
  final int seed;
  final BoxFit fit;
  final Alignment alignment;
  final bool scrim;
  final int cacheWidth;

  @override
  Widget build(BuildContext context) {
    final fallback = VenueArt(color: color, seed: seed, fade: scrim);
    final src = url;
    if (src == null) return fallback;
    return Stack(
      fit: StackFit.expand,
      children: [
        fallback,
        Image.network(
          src,
          fit: fit,
          alignment: alignment,
          cacheWidth: cacheWidth,
          gaplessPlayback: true,
          frameBuilder: (context, child, frame, sync) => AnimatedOpacity(
            opacity: frame == null ? 0 : 1,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOut,
            child: child,
          ),
          errorBuilder: (_, _, _) =>
              const SizedBox.shrink(), // fallback art stays visible
        ),
        if (scrim)
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.bg.o(0.30),
                  AppColors.bg.o(0.10),
                  AppColors.bg.o(0.92),
                ],
                stops: const [0, 0.4, 1],
              ),
            ),
          ),
      ],
    );
  }
}
