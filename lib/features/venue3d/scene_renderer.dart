import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/theme/app_theme.dart';
import 'package:nocturne/data/models/venue_table.dart';
import 'package:nocturne/features/venue3d/camera.dart';
import 'package:nocturne/features/venue3d/geometry.dart';
import 'package:nocturne/features/venue3d/math3d.dart';
import 'package:nocturne/features/venue3d/table_visuals.dart';
import 'package:nocturne/features/venue3d/venue_scene.dart';

class _ShadowPath {
  _ShadowPath(this.inner, this.outer);
  final Path inner, outer;
}

/// Small software 3D renderer on top of Canvas.drawVertices.
///
/// Pipeline: cull back faces -> depth sort (painter's algorithm) -> project ->
/// one batched drawVertices call with per-vertex lighting. Projection and
/// sorting are cached and only redone when the camera moves; animated lights,
/// neon and table states only recompute vertex colours.
class SceneRenderer {
  SceneRenderer(this.scene);
  final VenueScene scene;
  CameraFrame? frame;
  final Map<String, Rect> labelRects = {};

  List<double>? _key;
  List<Face> _faces = const [];
  Float32List _fog = Float32List(0); // per-face haze amount, parallel to _faces
  Float32List _pos = Float32List(0);
  Uint16List _idx = Uint16List(0);
  int _vertCount = 0;
  Float32List _tilePos = Float32List(0);
  Uint16List _tileIdx = Uint16List(0);
  Path _floor = Path();
  Path _grid = Path();
  Path _outline = Path();
  final List<_ShadowPath> _shadows = [];
  final Map<String, Path> _rings = {};
  final Map<String, Offset> _labelPos = {};
  List<String> _labelOrder = const [];
  final List<(String, Offset)> _sceneLabels = [];
  Offset _ledScreen = Offset.zero;
  Offset _barScreen = Offset.zero;
  Offset _danceScreen = Offset.zero;

  final Paint _paint = Paint();
  final Map<String, TextPainter> _tpCache = {};

  static const _floorColor = Color(0xFF15131C);
  static const _tileA = Rgb(255, 60, 140);
  static const _tileB = Rgb(90, 90, 255);
  static final Vec3 _keyDir = const Vec3(0.35, 0.85, 0.4).normalized();
  static const Vec3 _stagePos = Vec3(0, 5, -12);
  static const Vec3 _barPos = Vec3(9.8, 2.5, 4);

  // ---- picking -----------------------------------------------------------

  String? pick(Offset p, Size size, OrbitCamera cam) {
    for (final e in labelRects.entries) {
      if (e.value.contains(p)) return e.key;
    }
    final hit = CameraFrame(cam, size).floorHit(p, 0.4);
    if (hit == null) return null;
    String? best;
    var bestD = double.infinity;
    for (final t in scene.tables) {
      final r = t.isBooth ? 2.3 : 1.5;
      final dx = hit.x - t.x, dz = hit.z - t.z;
      final d = math.sqrt(dx * dx + dz * dz);
      if (d < r && d < bestD) {
        best = t.id;
        bestD = d;
      }
    }
    return best;
  }

  // ---- cache -------------------------------------------------------------

  bool _sameKey(List<double> k) {
    final o = _key;
    if (o == null) return false;
    for (var i = 0; i < k.length; i++) {
      if ((k[i] - o[i]).abs() > 1e-4) return false;
    }
    return true;
  }

  static Path _poly(CameraFrame f, List<Vec3> pts) {
    final p = Path();
    for (var i = 0; i < pts.length; i++) {
      final o = f.project(pts[i]);
      if (i == 0) {
        p.moveTo(o.dx, o.dy);
      } else {
        p.lineTo(o.dx, o.dy);
      }
    }
    return p..close();
  }

  static Path _ring(CameraFrame f, double x, double z, double r, int n) {
    final p = Path();
    for (var i = 0; i < n; i++) {
      final a = 2 * math.pi * i / n;
      final o = f.project(Vec3(x + math.cos(a) * r, 0.03, z + math.sin(a) * r));
      if (i == 0) {
        p.moveTo(o.dx, o.dy);
      } else {
        p.lineTo(o.dx, o.dy);
      }
    }
    return p..close();
  }

  void _rebuild(OrbitCamera cam, Size size) {
    final f = CameraFrame(cam, size);
    frame = f;

    final vis = <Face>[];
    final depths = <double>[];
    for (final face in scene.solids) {
      if (face.normal.dot(f.position - face.center) <= 0) continue;
      final d = f.depth(face.center);
      if (d < 1.0) continue;
      vis.add(face);
      depths.add(d);
    }
    final order = List<int>.generate(vis.length, (i) => i)
      ..sort((a, b) => depths[b].compareTo(depths[a]));
    _faces = [for (final i in order) vis[i]];

    // Depth haze: faces farther than the focus distance fade toward the backdrop.
    final fogNear = cam.distance * 0.85, fogSpan = cam.distance * 1.1;
    _fog = Float32List(order.length);
    for (var k = 0; k < order.length; k++) {
      _fog[k] =
          ((depths[order[k]] - fogNear) / fogSpan).clamp(0.0, 1.0).toDouble() *
          0.6;
    }

    var verts = 0;
    for (final face in _faces) {
      verts += face.pts.length;
    }
    _vertCount = verts;
    final pos = Float32List(verts * 2);
    final idx = <int>[];
    var v = 0;
    for (final face in _faces) {
      final start = v;
      for (final p in face.pts) {
        final o = f.project(p);
        pos[v * 2] = o.dx;
        pos[v * 2 + 1] = o.dy;
        v++;
      }
      for (var k = 1; k < face.pts.length - 1; k++) {
        idx
          ..add(start)
          ..add(start + k)
          ..add(start + k + 1);
      }
    }
    _pos = pos;
    _idx = Uint16List.fromList(idx);

    final tiles = scene.danceTiles;
    final tp = Float32List(tiles.length * 8);
    final ti = Uint16List(tiles.length * 6);
    for (var i = 0; i < tiles.length; i++) {
      for (var k = 0; k < 4; k++) {
        final o = f.project(tiles[i].pts[k]);
        tp[i * 8 + k * 2] = o.dx;
        tp[i * 8 + k * 2 + 1] = o.dy;
      }
      final b = i * 4;
      ti.setAll(i * 6, [b, b + 1, b + 2, b, b + 2, b + 3]);
    }
    _tilePos = tp;
    _tileIdx = ti;

    _floor = _poly(f, const [
      Vec3(-12, 0, -15),
      Vec3(12, 0, -15),
      Vec3(12, 0, 15),
      Vec3(-12, 0, 15),
    ]);
    _outline = _poly(f, const [
      Vec3(-11.7, 0.02, -14.7),
      Vec3(11.7, 0.02, -14.7),
      Vec3(11.7, 0.02, 14.7),
      Vec3(-11.7, 0.02, 14.7),
    ]);
    final grid = Path();
    for (var x = -12.0; x <= 12.0; x += 3) {
      final a = f.project(Vec3(x, 0.01, -15)), b = f.project(Vec3(x, 0.01, 15));
      grid
        ..moveTo(a.dx, a.dy)
        ..lineTo(b.dx, b.dy);
    }
    for (var z = -15.0; z <= 15.0; z += 3) {
      final a = f.project(Vec3(-12, 0.01, z)), b = f.project(Vec3(12, 0.01, z));
      grid
        ..moveTo(a.dx, a.dy)
        ..lineTo(b.dx, b.dy);
    }
    _grid = grid;

    _shadows.clear();
    for (final blob in scene.shadows) {
      final inner = <Vec3>[], outer = <Vec3>[];
      for (final p in blob.points) {
        inner.add(Vec3(p.dx, 0.02, p.dy));
        outer.add(
          Vec3(
            blob.center.dx + (p.dx - blob.center.dx) * 1.35,
            0.02,
            blob.center.dy + (p.dy - blob.center.dy) * 1.35,
          ),
        );
      }
      _shadows.add(_ShadowPath(_poly(f, inner), _poly(f, outer)));
    }

    _rings.clear();
    _labelPos.clear();
    final depthById = <String, double>{};
    for (final t in scene.tables) {
      _rings[t.id] = _ring(f, t.x, t.z, t.isBooth ? 2.3 : 1.45, 28);
      final a = scene.labelAnchor[t.id]!;
      final d = f.depth(a);
      if (d > 1) {
        _labelPos[t.id] = f.project(a);
        depthById[t.id] = d;
      }
    }
    _labelOrder = depthById.keys.toList()
      ..sort((a, b) => depthById[b]!.compareTo(depthById[a]!));

    _sceneLabels.clear();
    for (final l in VenueScene.sceneLabels) {
      if (f.depth(l.at) > 1) _sceneLabels.add((l.text, f.project(l.at)));
    }
    _ledScreen = f.project(const Vec3(0, 2.6, -14.7));
    _barScreen = f.project(const Vec3(10.4, 1, 4));
    _danceScreen = f.project(const Vec3(0, 0, -7.5));
  }

  // ---- lighting ----------------------------------------------------------

  int _lit(Rgb c, Vec3 p, Vec3 n, double stageI, double barI, double fog) {
    final key = math.max(0.0, n.dot(_keyDir)) * 0.42;
    var lr = 0.4 + key, lg = 0.4 + key, lb = 0.46 + key;

    var dx = _stagePos.x - p.x, dy = _stagePos.y - p.y, dz = _stagePos.z - p.z;
    var d2 = dx * dx + dy * dy + dz * dz;
    var d = math.sqrt(d2);
    var ndl = math.max(0.0, (n.x * dx + n.y * dy + n.z * dz) / d);
    var att = ndl * stageI * 1.25 / (1 + d2 / 110);
    lr += att;
    lg += att * 0.25;
    lb += att * 0.65;

    dx = _barPos.x - p.x;
    dy = _barPos.y - p.y;
    dz = _barPos.z - p.z;
    d2 = dx * dx + dy * dy + dz * dz;
    d = math.sqrt(d2);
    ndl = math.max(0.0, (n.x * dx + n.y * dy + n.z * dz) / d);
    att = ndl * barI * 0.9 / (1 + d2 / 60);
    lr += att * 0.2;
    lg += att * 0.8;
    lb += att;

    final inv = 1 - fog; // haze toward the backdrop colour
    return packRgb(
      c.r * lr * inv + 16 * fog,
      c.g * lg * inv + 14 * fog,
      c.b * lb * inv + 24 * fog,
    );
  }

  TextPainter _tp(String key, String text, TextStyle style) =>
      _tpCache.putIfAbsent(
        key,
        () => TextPainter(
          text: TextSpan(text: text, style: style),
          textDirection: TextDirection.ltr,
        )..layout(),
      );

  // ---- paint -------------------------------------------------------------

  void paint(
    Canvas canvas,
    Size size,
    OrbitCamera cam,
    double t,
    Map<String, TableState> states,
    String? selectedId,
  ) {
    if (size.isEmpty) return;
    final key = <double>[
      cam.yaw,
      cam.pitch,
      cam.distance,
      cam.target.x,
      cam.target.z,
      size.width,
      size.height,
    ];
    if (!_sameKey(key)) {
      _rebuild(cam, size);
      _key = key;
    }
    final f = frame!;
    final p = _paint;

    // Backdrop.
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(size.width / 2, size.height * 0.42),
          size.longestSide * 0.75,
          const [Color(0xFF17131F), AppColors.bg],
          const [0.0, 1.0],
        ),
    );

    // Floor, grid, outline.
    canvas.drawPath(
      _floor,
      p
        ..style = PaintingStyle.fill
        ..color = _floorColor,
    );
    canvas.drawPath(
      _grid,
      p
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Colors.white.o(0.045),
    );
    canvas.drawPath(
      _outline,
      p
        ..strokeWidth = 5
        ..color = AppColors.accent.o(0.10),
    );
    canvas.drawPath(
      _outline,
      p
        ..strokeWidth = 1.3
        ..color = AppColors.accent.o(0.45),
    );
    p.style = PaintingStyle.fill;

    // Dance floor: animated tiles, one draw call.
    final tiles = scene.danceTiles;
    final tc = Int32List(tiles.length * 4);
    for (var i = 0; i < tiles.length; i++) {
      final tile = tiles[i];
      final w = 0.5 + 0.5 * math.sin(t * 1.5 + tile.cx * 0.55 + tile.cz * 0.8);
      final k =
          0.08 +
          0.34 *
              (0.5 + 0.5 * math.sin(t * 2.1 + tile.cx * 0.9 - tile.cz * 0.6));
      final m = _tileA.mix(_tileB, w);
      final col = packRgb(21 + m.r * k, 19 + m.g * k, 28 + m.b * k);
      tc[i * 4] = col;
      tc[i * 4 + 1] = col;
      tc[i * 4 + 2] = col;
      tc[i * 4 + 3] = col;
    }
    _drawVerts(canvas, _tilePos, tc, _tileIdx);

    // Contact shadows.
    for (final s in _shadows) {
      canvas.drawPath(s.outer, p..color = const Color(0x1F000000));
      canvas.drawPath(s.inner, p..color = const Color(0x45000000));
    }

    // Table rings (state at a glance) + selection ripple.
    for (final tb in scene.tables) {
      final st = states[tb.id] ?? TableState.available;
      final c = stateColor(st);
      final pulse = math.sin(t * 6);
      var fillA = 0.10, strokeA = 0.6;
      switch (st) {
        case TableState.available:
          strokeA =
              0.55 + 0.15 * math.sin(t * 2 + tb.x + tb.z); // gentle "breathing"
        case TableState.unfit:
          fillA = 0.03;
          strokeA = 0.18;
        case TableState.held:
          fillA = 0.10 + 0.06 * pulse;
          strokeA = 0.5 + 0.3 * pulse;
        case TableState.reserved:
          fillA = 0.06;
          strokeA = 0.3;
        case TableState.yours:
          fillA = 0.16;
          strokeA = 0.9;
        case TableState.selected:
          fillA = 0.22 + 0.08 * math.sin(t * 4);
          strokeA = 1;
      }
      final path = _rings[tb.id]!;
      canvas.drawPath(
        path,
        p
          ..style = PaintingStyle.fill
          ..color = c.o(fillA),
      );
      canvas.drawPath(
        path,
        p
          ..style = PaintingStyle.stroke
          ..strokeWidth = st == TableState.selected ? 2.6 : 1.6
          ..color = c.o(strokeA),
      );
      if (st == TableState.selected) {
        final ph = (t * 0.8) % 1.0;
        final base = tb.isBooth ? 2.3 : 1.45;
        canvas.drawPath(
          _ring(f, tb.x, tb.z, base * (1 + 0.7 * ph), 28),
          p
            ..strokeWidth = 2
            ..color = c.o((1 - ph) * 0.55),
        );
      }
    }
    p.style = PaintingStyle.fill;

    // Solids: batched, per-vertex lit, with depth haze.
    final stageI = 0.75 + 0.25 * math.sin(t * 1.7);
    final barI = 0.7 + 0.3 * math.sin(t * 1.1 + 1.0);
    final colors = Int32List(_vertCount);
    var vi = 0;
    for (var fi = 0; fi < _faces.length; fi++) {
      final face = _faces[fi];
      final fog = _fog[fi];
      var base = face.base;
      var neon = face.neon;
      if (face.accent) {
        final st = states[face.tableId] ?? TableState.available;
        base = stateRgb(st);
        if (st == TableState.selected) neon = true;
      }
      if (neon) {
        final pulse =
            0.55 + 0.45 * (0.5 + 0.5 * math.sin(t * 2.4 + face.phase));
        final inv = 1 - fog;
        final col = packRgb(
          base.r * pulse * inv + 16 * fog,
          base.g * pulse * inv + 14 * fog,
          base.b * pulse * inv + 24 * fog,
        );
        for (var i = 0; i < face.pts.length; i++) {
          colors[vi++] = col;
        }
      } else {
        for (final pt in face.pts) {
          colors[vi++] = _lit(base, pt, face.normal, stageI, barI, fog);
        }
      }
    }
    _drawVerts(canvas, _pos, colors, _idx);

    // Light beams + ambient glow (additive).
    _beam(
      canvas,
      f,
      const Vec3(-3.5, 6, -13),
      Vec3(4 * math.sin(t * 0.7), 0, -7 + 2 * math.cos(t * 0.5)),
      AppColors.accent,
      0.20,
    );
    _beam(
      canvas,
      f,
      const Vec3(3.5, 6, -13),
      Vec3(4 * math.sin(t * 0.7 + 2), 0, -7 + 2 * math.cos(t * 0.5 + 1)),
      const Color(0xFF46D2FF),
      0.17,
    );
    _glow(
      canvas,
      _ledScreen,
      size.width * 0.7,
      AppColors.accent,
      0.16 + 0.05 * math.sin(t * 1.7),
    );
    _glow(
      canvas,
      _barScreen,
      size.width * 0.38,
      const Color(0xFF46D2FF),
      0.10 + 0.03 * math.sin(t * 1.1),
    );
    _glow(
      canvas,
      _danceScreen,
      size.width * 0.5,
      AppColors.accent,
      0.09 + 0.04 * math.sin(t * 1.7),
    );

    // Vignette: pulls focus to the floor. Drawn before labels so chips stay sharp.
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.radial(
          size.center(Offset.zero),
          size.longestSide * 0.62,
          [Colors.transparent, AppColors.bg.o(0.75)],
          const [0.55, 1.0],
        ),
    );

    // Zone labels.
    for (final l in _sceneLabels) {
      final tp = _tp(
        'scene|${l.$1}',
        l.$1,
        TextStyle(
          color: Colors.white.o(0.42),
          fontSize: 10,
          fontWeight: FontWeight.w600,
          letterSpacing: 2.4,
        ),
      );
      tp.paint(canvas, l.$2 - Offset(tp.width / 2, tp.height / 2));
    }

    // Table chips (also tap targets).
    labelRects.clear();
    final order = [..._labelOrder];
    if (selectedId != null && order.remove(selectedId)) order.add(selectedId);
    for (final id in order) {
      final st = states[id] ?? TableState.available;
      final selected = st == TableState.selected;
      final c = stateColor(st);
      final tb = scene.byId[id]!;
      final text = selected ? '$id · ${tb.capacity}' : id;
      final tp = _tp(
        '$id|${st.index}',
        text,
        TextStyle(
          color: selected
              ? Colors.white
              : c.o(st == TableState.reserved ? 0.8 : 1),
          fontSize: selected ? 11.5 : 10.5,
          fontWeight: FontWeight.w700,
        ),
      );
      final center = _labelPos[id]!;
      final rect = Rect.fromCenter(
        center: center,
        width: tp.width + 16,
        height: 21,
      );
      final rr = RRect.fromRectAndRadius(rect, const Radius.circular(10.5));
      canvas.drawRRect(
        rr,
        p
          ..style = PaintingStyle.fill
          ..color = selected ? AppColors.accent : AppColors.bg.o(0.82),
      );
      canvas.drawRRect(
        rr,
        p
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = c.o(0.75),
      );
      p.style = PaintingStyle.fill;
      tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
      labelRects[id] = rect.inflate(10);
    }
  }

  void _drawVerts(
    Canvas canvas,
    Float32List pos,
    Int32List colors,
    Uint16List idx,
  ) {
    final v = ui.Vertices.raw(
      ui.VertexMode.triangles,
      pos,
      colors: colors,
      indices: idx,
    );
    // modulate is symmetric in src/dst, so white paint leaves vertex colours as-is.
    canvas.drawVertices(v, BlendMode.modulate, Paint()..color = Colors.white);
    v.dispose();
  }

  void _beam(
    Canvas canvas,
    CameraFrame f,
    Vec3 origin,
    Vec3 target,
    Color color,
    double alpha,
  ) {
    final o = f.project(origin);
    final a = f.project(target + const Vec3(-1.1, 0, 0));
    final b = f.project(target + const Vec3(1.1, 0, 0));
    final path = Path()
      ..moveTo(o.dx, o.dy)
      ..lineTo(a.dx, a.dy)
      ..lineTo(b.dx, b.dy)
      ..close();
    final mid = Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2);
    canvas.drawPath(
      path,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.linear(o, mid, [color.o(alpha), color.o(0)]),
    );
  }

  void _glow(Canvas canvas, Offset c, double r, Color color, double alpha) {
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(c, r, [color.o(alpha), color.o(0)]),
    );
  }
}
