import 'package:material_ui/material_ui.dart';
import 'package:noche/core/theme/app_theme.dart';
import 'package:noche/core/widgets/venue_art.dart';

/// Reusable network image for posters and covers.
///
/// - [VenueArt] sits underneath: placeholder while loading, fallback on error.
/// - The photo fades in once its first frame is ready.
/// - [duotone] converts the photo to high-contrast monochrome tinted with
///   [color], so a small photo pool still looks like one campaign.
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
    this.duotone = true,
    this.cacheWidth = 900,
  });

  final String? url;
  final Color color;
  final int seed;
  final BoxFit fit;
  final Alignment alignment;
  final bool scrim;
  final bool duotone;
  final int cacheWidth;

  // Luminance grayscale with a contrast boost (x1.3, -25 offset).
  static const _contrastGrey = ColorFilter.matrix(<double>[
    0.43,
    0.77,
    0.14,
    0,
    -25,
    0.43,
    0.77,
    0.14,
    0,
    -25,
    0.43,
    0.77,
    0.14,
    0,
    -25,
    0,
    0,
    0,
    1,
    0,
  ]);

  @override
  Widget build(BuildContext context) {
    final fallback = VenueArt(color: color, seed: seed, fade: scrim);
    final src = url;
    if (src == null) return fallback;

    Widget photo = Image.network(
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
    );
    if (duotone) {
      photo = ColorFiltered(
        colorFilter: ColorFilter.mode(
          Color.lerp(color, Colors.white, 0.3)!,
          BlendMode.modulate,
        ),
        child: ColorFiltered(colorFilter: _contrastGrey, child: photo),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        fallback,
        photo,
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
