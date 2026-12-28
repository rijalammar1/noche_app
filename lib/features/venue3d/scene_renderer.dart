import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:noche/core/theme/app_theme.dart';
import 'package:noche/data/models/venue_table.dart';
import 'package:noche/features/venue3d/camera.dart';
import 'package:noche/features/venue3d/math3d.dart';
import 'package:noche/features/venue3d/scene_effects.dart';
import 'package:noche/features/venue3d/scene_lighting.dart';
import 'package:noche/features/venue3d/scene_projection.dart';
import 'package:noche/features/venue3d/table_overlay.dart';
import 'package:noche/features/venue3d/table_visuals.dart';
import 'package:noche/features/venue3d/venue_scene.dart';

/// Small software 3D renderer on top of Canvas.drawVertices.
///
/// Per frame: reuse the cached [SceneProjection] (cull, depth sort, project),
/// recompute vertex colours (lights, neon, table states) and draw layer by
/// layer: ground, table rings, solids, ambience, labels.
class SceneRenderer {
  SceneRenderer(this.scene) : _overlay = TableOverlay(scene);
  final VenueScene scene;
  final TableOverlay _overlay;
  final SceneLighting _light = SceneLighting();
  final Paint _paint = Paint();

  SceneProjection? _proj;
  List<double> _key = const [];
  List<int> _seatKey = const [];

  static const _floorColor = Color(0xFF15131C);

  /// The table under screen point [p]: chips first, then the floor hit-test.
  String? pick(Offset p, Size size, OrbitCamera cam) {
    for (final e in _overlay.labelRects.entries) {
      if (e.value.contains(p)) return e.key;
    }
    final hit = CameraFrame(cam, size).floorHit(p, 0.4);
    if (hit == null) return null;
    String? best;
    var bestD = double.infinity;
    for (final t in scene.tables) {
      final d = math.sqrt(math.pow(hit.x - t.x, 2) + math.pow(hit.z - t.z, 2));
      if (d < (t.isBooth ? 2.3 : 1.5) && d < bestD) {
        best = t.id;
        bestD = d;
      }
    }
    return best;
  }

  /// Guests to show per table: three at reserved/yours, your party at the selected table.
  Map<String, int> _seatCounts(
    Map<String, TableState> states,
    int partySize,
  ) => {
    for (final t in scene.tables)
      t.id: switch (states[t.id]) {
        TableState.reserved || TableState.yours => 3,
        TableState.selected => math.min(partySize, scene.seatCount[t.id] ?? 0),
        _ => 0,
      },
  };

  bool _same(List<num> a, List<num> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if ((a[i] - b[i]).abs() > 1e-4) return false;
    }
    return true;
  }

  SceneProjection _projectionFor(
    OrbitCamera cam,
    Size size,
    Map<String, int> seats,
  ) {
    final key = [
      cam.yaw,
      cam.pitch,
      cam.distance,
      cam.fov,
      cam.target.x,
      cam.target.y,
      cam.target.z,
      size.width,
      size.height,
    ];
    final seatKey = seats.values.toList();
    final cached = _proj;
    if (cached != null && _same(key, _key) && _same(seatKey, _seatKey)) {
      return cached;
    }
    _key = key;
    _seatKey = seatKey;
    return _proj = SceneProjection(scene, cam, size, seats: seats);
  }

  void paint(
    Canvas canvas,
    Size size,
    OrbitCamera cam,
    double t,
    Map<String, TableState> states,
    String? selectedId, {
    int partySize = 4,
  }) {
    if (size.isEmpty) return;
    final proj = _projectionFor(cam, size, _seatCounts(states, partySize));
    _light.update(t);

    drawBackdrop(canvas, size);
    _drawGround(canvas, proj, t);
    _overlay.drawRings(canvas, proj, states, t);
    _drawSolids(canvas, proj, states, t);
    _drawAmbience(canvas, proj, size, t);
    drawVignette(canvas, size);
    _overlay.drawZoneLabels(canvas, proj);
    _overlay.drawChips(canvas, proj, states, selectedId);
  }

  void _drawGround(Canvas canvas, SceneProjection proj, double t) {
    final p = _paint;
    canvas.drawPath(
      proj.floor,
      p
        ..style = PaintingStyle.fill
        ..color = _floorColor,
    );
    canvas.drawPath(
      proj.grid,
      p
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Colors.white.o(0.045),
    );
    canvas.drawPath(
      proj.outline,
      p
        ..strokeWidth = 5
        ..color = AppColors.accent.o(0.10),
    );
    canvas.drawPath(
      proj.outline,
      p
        ..strokeWidth = 1.3
        ..color = AppColors.accent.o(0.45),
    );
    p.style = PaintingStyle.fill;

    drawLitVertices(
      canvas,
      proj.tilePositions,
      danceFloorColors(scene.danceTiles, t),
      proj.tileIndices,
    );

    for (final s in proj.shadows) {
      canvas.drawPath(s.outer, p..color = const Color(0x1F000000));
      canvas.drawPath(s.inner, p..color = const Color(0x45000000));
    }
  }

  void _drawSolids(
    Canvas canvas,
    SceneProjection proj,
    Map<String, TableState> states,
    double t,
  ) {
    final colors = Int32List(proj.vertexCount);
    var vi = 0;
    for (var fi = 0; fi < proj.faces.length; fi++) {
      final face = proj.faces[fi];
      final fog = proj.fog[fi];
      var base = face.base;
      var neon = face.neon;
      if (face.accent) {
        final st = states[face.tableId] ?? TableState.available;
        base = stateRgb(st);
        neon = neon || st == TableState.selected;
      }
      if (neon) {
        final pulse =
            0.55 + 0.45 * (0.5 + 0.5 * math.sin(t * 2.4 + face.phase));
        final col = _light.neon(base, pulse, fog);
        for (var i = 0; i < face.pts.length; i++) {
          colors[vi++] = col;
        }
      } else {
        for (final pt in face.pts) {
          colors[vi++] = _light.lit(base, pt, face.normal, fog);
        }
      }
    }
    drawLitVertices(canvas, proj.positions, colors, proj.indices);
  }

  /// Sweeping stage beams and soft glows around the LED wall, bar and dance floor.
  void _drawAmbience(Canvas canvas, SceneProjection proj, Size size, double t) {
    final f = proj.frame;
    drawBeam(
      canvas,
      f,
      const Vec3(-3.5, 6, -13),
      Vec3(4 * math.sin(t * 0.7), 0, -7 + 2 * math.cos(t * 0.5)),
      AppColors.accent,
      0.20,
    );
    drawBeam(
      canvas,
      f,
      const Vec3(3.5, 6, -13),
      Vec3(4 * math.sin(t * 0.7 + 2), 0, -7 + 2 * math.cos(t * 0.5 + 1)),
      sceneCyan,
      0.17,
    );
    final led = proj.ledScreen, bar = proj.barScreen, dance = proj.danceScreen;
    if (led != null) {
      drawGlow(
        canvas,
        led,
        size.width * 0.7,
        AppColors.accent,
        0.16 + 0.05 * math.sin(t * 1.7),
      );
    }
    if (bar != null) {
      drawGlow(
        canvas,
        bar,
        size.width * 0.38,
        sceneCyan,
        0.10 + 0.03 * math.sin(t * 1.1),
      );
    }
    if (dance != null) {
      drawGlow(
        canvas,
        dance,
        size.width * 0.5,
        AppColors.accent,
        0.09 + 0.04 * math.sin(t * 1.7),
      );
    }
  }
}
