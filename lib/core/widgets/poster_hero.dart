import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/theme/app_theme.dart';

/// Shared-element wrapper for posters and covers. During the flight the
/// corner radius morphs from the rounded card to the square full-bleed header.
class PosterHero extends StatelessWidget {
  const PosterHero({super.key, required this.tag, required this.child});
  final Object tag;
  final Widget child;

  @override
  Widget build(BuildContext context) => Hero(
    tag: tag,
    flightShuttleBuilder:
        (context, animation, direction, fromContext, toContext) {
          final hero =
              (direction == HeroFlightDirection.push ? toContext : fromContext)
                      .widget
                  as Hero;
          return AnimatedBuilder(
            animation: animation,
            builder: (_, _) => ClipRRect(
              borderRadius: BorderRadius.circular(
                AppRadius.md * (1 - animation.value),
              ),
              child: hero.child,
            ),
          );
        },
    child: child,
  );
}
