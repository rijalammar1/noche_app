import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:noche/data/models/venue_table.dart';
import 'package:noche/features/venue3d/camera.dart';
import 'package:noche/features/venue3d/geometry.dart';
import 'package:noche/features/venue3d/math3d.dart';
import 'package:noche/features/venue3d/venue_scene.dart';

/// Contact shadow on the floor: a dark core plus a wider soft edge.
class ShadowPaths {
  const ShadowPaths(this.inner, this.outer);
  final Path inner, outer;
}

double ringRadius(VenueTable t) => t.isBooth ? 2.3 : 1.45;

/// A floor polygon as a screen path, clipped at the near plane so geometry
/// behind the camera cannot smear across the view.
Path projectPolygon(CameraFrame f, List<Vec3> pts) {
  final screen = f.projectClipped(pts);
  final path = Path();
  if (screen.length < 3) return path;
  path.moveTo(screen.first.dx, screen.first.dy);
  for (var i = 1; i < screen.length; i++) {
    path.lineTo(screen[i].dx, screen[i].dy);
  }
  return path..close();
}

/// A circle on the floor, projected to screen space.
Path projectRing(CameraFrame f, double x, double z, double r, [int n = 28]) =>
    projectPolygon(f, [
      for (var i = 0; i < n; i++)
        Vec3(
          x + math.cos(2 * math.pi * i / n) * r,
          0.03,
          z + math.sin(2 * math.pi * i / n) * r,
        ),
    ]);

/// Everything that depends only on the camera and on who is seated where:
/// culled and depth-sorted faces, projected vertices, floor paths, rings and
/// label anchors. Built once and reused while only the animation time changes.
class SceneProjection {
  SceneProjection(this.scene, OrbitCamera cam, Size size, {required this.seats})
    : frame = CameraFrame(cam, size) {
    _projectSolids(cam.distance);
    _projectDanceTiles();
    _projectGround();
    _projectShadows();
    _projectTables();
    ledScreen = _anchor(const Vec3(0, 2.6, -14.7));
    barScreen = _anchor(const Vec3(10.4, 1, 4));
    danceScreen = _anchor(const Vec3(0, 0, -7.5));
  }

  final VenueScene scene;
  final CameraFrame frame;

  /// Guests shown per table id; seats beyond this count stay empty.
  final Map<String, int> seats;

  // Solids, back to front.
  late final List<Face> faces;
  late final Float32List fog; // haze per face, parallel to [faces]
  late final Float32List positions;
  late final Uint16List indices;
  late final int vertexCount;

  // Dance floor tiles.
  late final Float32List tilePositions;
  late final Uint16List tileIndices;

  // Ground plane.
  late final Path floor, grid, outline;
  final List<ShadowPaths> shadows = [];

  // Tables.
  final Map<String, Path> rings = {};
  final Map<String, Offset> labelPos = {};
  late final List<String> labelOrder; // far to near
  final List<(String, Offset)> sceneLabels = [];

  /// Screen anchors for the ambient glows; null when behind the camera.
  late final Offset? ledScreen, barScreen, danceScreen;

  Offset? _anchor(Vec3 p) => frame.depth(p) < 0.5 ? null : frame.project(p);

  bool _inFront(Face face) =>
      face.pts.every((p) => frame.depth(p) >= CameraFrame.near);

  void _projectSolids(double distance) {
    final visible = <Face>[], depths = <double>[];
    for (final face in scene.solids) {
      final seat = face.seatTable;
      if (seat != null && (seats[seat] ?? 0) <= face.seatIndex!) {
        continue; // empty seat
      }
      if (face.normal.dot(frame.position - face.center) <= 0) {
        continue; // back-facing
      }
      if (!_inFront(face)) continue;
      visible.add(face);
      depths.add(frame.depth(face.center));
    }
    final order = List<int>.generate(visible.length, (i) => i)
      ..sort((a, b) => depths[b].compareTo(depths[a]));
    faces = [for (final i in order) visible[i]];

    // Faces beyond the focus distance fade toward the backdrop. In first person
    // the camera distance is tiny, so use a fixed reference instead.
    final ref = distance < 5 ? 30.0 : distance;
    final near = ref * 0.85, span = ref * 1.1;
    fog = Float32List.fromList([
      for (final i in order)
        ((depths[i] - near) / span).clamp(0.0, 1.0).toDouble() * 0.6,
    ]);

    vertexCount = faces.fold(0, (n, f) => n + f.pts.length);
    final pos = Float32List(vertexCount * 2);
    final idx = <int>[];
    var v = 0;
    for (final face in faces) {
      final start = v;
      for (final p in face.pts) {
        final o = frame.project(p);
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
    positions = pos;
    indices = Uint16List.fromList(idx);
  }

  void _projectDanceTiles() {
    final tiles = scene.danceTiles;
    final pos = Float32List(tiles.length * 8);
    final idx = Uint16List(tiles.length * 6);
    for (var i = 0; i < tiles.length; i++) {
      final pts = tiles[i].pts;
      // A tile partly behind the camera collapses to a point (zero-area triangles).
      final ok = pts.every((p) => frame.depth(p) >= CameraFrame.near);
      for (var k = 0; k < 4; k++) {
        final o = ok ? frame.project(pts[k]) : Offset.zero;
        pos[i * 8 + k * 2] = o.dx;
        pos[i * 8 + k * 2 + 1] = o.dy;
      }
      final b = i * 4;
      idx.setAll(i * 6, [b, b + 1, b + 2, b, b + 2, b + 3]);
    }
    tilePositions = pos;
    tileIndices = idx;
  }

  void _projectGround() {
    floor = projectPolygon(frame, const [
      Vec3(-12, 0, -15),
      Vec3(12, 0, -15),
      Vec3(12, 0, 15),
      Vec3(-12, 0, 15),
    ]);
    outline = projectPolygon(frame, const [
      Vec3(-11.7, 0.02, -14.7),
      Vec3(11.7, 0.02, -14.7),
      Vec3(11.7, 0.02, 14.7),
      Vec3(-11.7, 0.02, 14.7),
    ]);
    final path = Path();
    void line(Vec3 a, Vec3 b) {
      final seg = frame.projectSegment(a, b);
      if (seg == null) return;
      path
        ..moveTo(seg.$1.dx, seg.$1.dy)
        ..lineTo(seg.$2.dx, seg.$2.dy);
    }

    for (var x = -12.0; x <= 12.0; x += 3) {
      line(Vec3(x, 0.01, -15), Vec3(x, 0.01, 15));
    }
    for (var z = -15.0; z <= 15.0; z += 3) {
      line(Vec3(-12, 0.01, z), Vec3(12, 0.01, z));
    }
    grid = path;
  }

  void _projectShadows() {
    for (final blob in scene.shadows) {
      Vec3 at(Offset p, double scale) => Vec3(
        blob.center.dx + (p.dx - blob.center.dx) * scale,
        0.02,
        blob.center.dy + (p.dy - blob.center.dy) * scale,
      );
      shadows.add(
        ShadowPaths(
          projectPolygon(frame, [for (final p in blob.points) at(p, 1)]),
          projectPolygon(frame, [for (final p in blob.points) at(p, 1.35)]),
        ),
      );
    }
  }

  void _projectTables() {
    final depth = <String, double>{};
    for (final t in scene.tables) {
      rings[t.id] = projectRing(frame, t.x, t.z, ringRadius(t));
      final anchor = scene.labelAnchor[t.id]!;
      final d = frame.depth(anchor);
      if (d > 1) {
        labelPos[t.id] = frame.project(anchor);
        depth[t.id] = d;
      }
    }
    labelOrder = depth.keys.toList()
      ..sort((a, b) => depth[b]!.compareTo(depth[a]!));
    for (final l in VenueScene.sceneLabels) {
      if (frame.depth(l.at) > 1) sceneLabels.add((l.text, frame.project(l.at)));
    }
  }
}
