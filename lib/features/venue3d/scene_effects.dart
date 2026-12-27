import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/theme/app_theme.dart';
import 'package:nocturne/features/venue3d/camera.dart';
import 'package:nocturne/features/venue3d/geometry.dart';
import 'package:nocturne/features/venue3d/math3d.dart';

const sceneCyan = Color(0xFF46D2FF);
const _tileA = Rgb(255, 60, 140);
const _tileB = Rgb(90, 90, 255);

/// Animated colours for the dance-floor tiles (4 vertices per tile).
Int32List danceFloorColors(List<FloorTile> tiles, double t) {
  final colors = Int32List(tiles.length * 4);
  for (var i = 0; i < tiles.length; i++) {
    final tile = tiles[i];
    final w = 0.5 + 0.5 * math.sin(t * 1.5 + tile.cx * 0.55 + tile.cz * 0.8);
    final k =
        0.08 +
        0.34 * (0.5 + 0.5 * math.sin(t * 2.1 + tile.cx * 0.9 - tile.cz * 0.6));
    final m = _tileA.mix(_tileB, w);
    final col = packRgb(21 + m.r * k, 19 + m.g * k, 28 + m.b * k);
    for (var v = 0; v < 4; v++) {
      colors[i * 4 + v] = col;
    }
  }
  return colors;
}

/// One batched draw of pre-lit triangles. `modulate` is symmetric in src/dst,
/// so a white paint leaves the vertex colours untouched.
void drawLitVertices(
  Canvas canvas,
  Float32List positions,
  Int32List colors,
  Uint16List indices,
) {
  final v = ui.Vertices.raw(
    ui.VertexMode.triangles,
    positions,
    colors: colors,
    indices: indices,
  );
  canvas.drawVertices(v, BlendMode.modulate, Paint()..color = Colors.white);
  v.dispose();
}

void drawBackdrop(Canvas canvas, Size size) => canvas.drawRect(
  Offset.zero & size,
  Paint()
    ..shader = ui.Gradient.radial(
      Offset(size.width / 2, size.height * 0.42),
      size.longestSide * 0.75,
      const [Color(0xFF17131F), AppColors.bg],
      const [0.0, 1.0],
    ),
);

/// Pulls focus to the floor; drawn before labels so chips stay sharp.
void drawVignette(Canvas canvas, Size size) => canvas.drawRect(
  Offset.zero & size,
  Paint()
    ..shader = ui.Gradient.radial(
      size.center(Offset.zero),
      size.longestSide * 0.62,
      [Colors.transparent, AppColors.bg.o(0.75)],
      const [0.55, 1.0],
    ),
);

/// Additive light cone from [origin] down to a spot on the floor at [target].
/// Additive light cone from [origin] down to a spot on the floor at [target].
/// Skipped when any end is behind the camera (first-person view).
void drawBeam(
  Canvas canvas,
  CameraFrame f,
  Vec3 origin,
  Vec3 target,
  Color color,
  double alpha,
) {
  final left = target + const Vec3(-1.1, 0, 0),
      right = target + const Vec3(1.1, 0, 0);
  if ([origin, left, right].any((p) => f.depth(p) < 0.5)) return;
  final o = f.project(origin), a = f.project(left), b = f.project(right);
  final path = Path()
    ..moveTo(o.dx, o.dy)
    ..lineTo(a.dx, a.dy)
    ..lineTo(b.dx, b.dy)
    ..close();
  canvas.drawPath(
    path,
    Paint()
      ..blendMode = BlendMode.plus
      ..shader = ui.Gradient.linear(o, Offset.lerp(a, b, 0.5)!, [
        color.o(alpha),
        color.o(0),
      ]),
  );
}

void drawGlow(Canvas canvas, Offset c, double r, Color color, double alpha) =>
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(c, r, [color.o(alpha), color.o(0)]),
    );
