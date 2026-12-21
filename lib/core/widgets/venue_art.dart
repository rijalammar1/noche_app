import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/theme/app_theme.dart';

/// Procedural artwork (no image assets): soft colored glows + laser lines.
/// [animated] drifts the glows slowly; used only on hero surfaces.
class VenueArt extends StatefulWidget {
  const VenueArt({
    super.key,
    required this.color,
    this.seed = 0,
    this.animated = false,
    this.fade = true,
  });
  final Color color;
  final int seed;
  final bool animated;
  final bool fade;
  @override
  State<VenueArt> createState() => _VenueArtState();
}

class _VenueArtState extends State<VenueArt>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  );
  @override
  void initState() {
    super.initState();
    if (widget.animated) _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      painter: _ArtPainter(widget.color, widget.seed, widget.fade, _c),
      size: Size.infinite,
    ),
  );
}

class _ArtPainter extends CustomPainter {
  _ArtPainter(this.color, this.seed, this.fade, this.t) : super(repaint: t);
  final Color color;
  final int seed;
  final bool fade;
  final Animation<double> t;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rnd = math.Random(seed);
    canvas.drawRect(rect, Paint()..color = AppColors.surface);
    final phase = t.value * 2 * math.pi;
    for (var i = 0; i < 3; i++) {
      final cx =
          size.width * (rnd.nextDouble() + 0.06 * math.sin(phase + i * 2));
      final cy =
          size.height * (rnd.nextDouble() * 0.7 + 0.05 * math.cos(phase + i));
      final r = size.shortestSide * (0.6 + rnd.nextDouble() * 0.5);
      final c = Color.lerp(color, AppColors.gold, i * 0.25)!;
      final center = Offset(cx, cy);
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..shader = RadialGradient(colors: [c.o(0.38 - i * 0.08), c.o(0)])
              .createShader(Rect.fromCircle(center: center, radius: r)),
      );
    }
    final line = Paint()
      ..strokeWidth = 0.8
      ..color = Colors.white.o(0.05);
    final origin = Offset(size.width * (0.2 + rnd.nextDouble() * 0.6), -10);
    for (var i = 0; i < 9; i++) {
      final a = math.pi / 2 + (i - 4) * 0.12 + 0.03 * math.sin(phase + i);
      canvas.drawLine(
        origin,
        origin + Offset(math.cos(a), math.sin(a)) * size.height * 1.6,
        line,
      );
    }
    if (fade) {
      canvas.drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.transparent, AppColors.bg.o(0.9)],
            stops: const [0.35, 1],
          ).createShader(rect),
      );
    }
  }

  @override
  bool shouldRepaint(_ArtPainter old) =>
      old.color != color || old.seed != seed || old.fade != fade;
}
