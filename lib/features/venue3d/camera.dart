import 'dart:math' as math;
import 'dart:ui';

import 'package:nocturne/features/venue3d/math3d.dart';

class OrbitCamera {
  OrbitCamera({
    required this.yaw,
    required this.pitch,
    required this.distance,
    required this.target,
    this.fov = defaultFov,
  });
  double yaw, pitch, distance, fov;
  Vec3 target;

  static const double defaultFov = 0.9;
  static const double minDistance = 10,
      maxDistance = 46,
      minPitch = 0.38,
      maxPitch = 1.4;

  OrbitCamera clone() => OrbitCamera(
    yaw: yaw,
    pitch: pitch,
    distance: distance,
    target: target,
    fov: fov,
  );

  void setFrom(OrbitCamera o) {
    yaw = o.yaw;
    pitch = o.pitch;
    distance = o.distance;
    target = o.target;
    fov = o.fov;
  }
}

/// Camera matrices for one frame + projection / picking helpers.
class CameraFrame {
  CameraFrame._(
    this.position,
    this.forward,
    this.right,
    this.up,
    this.focal,
    this.cx,
    this.cy,
  );

  factory CameraFrame(OrbitCamera cam, Size size) {
    final dir = Vec3(
      math.cos(cam.pitch) * math.sin(cam.yaw),
      math.sin(cam.pitch),
      math.cos(cam.pitch) * math.cos(cam.yaw),
    );
    final pos = cam.target + dir * cam.distance;
    final fwd = dir * -1.0;
    final right = fwd.cross(const Vec3(0, 1, 0)).normalized();
    final up = right.cross(fwd);
    final focal = (size.height / 2) / math.tan(cam.fov / 2);
    return CameraFrame._(
      pos,
      fwd,
      right,
      up,
      focal,
      size.width / 2,
      size.height / 2,
    );
  }

  /// Nearest distance in front of the camera that is still drawn.
  static const double near = 0.3;

  final Vec3 position, forward, right, up;
  final double focal, cx, cy;

  double depth(Vec3 p) => (p - position).dot(forward);

  /// Position in camera space: x right, y up, z forward.
  Vec3 _toCamera(Vec3 p) {
    final v = p - position;
    return Vec3(v.dot(right), v.dot(up), v.dot(forward));
  }

  Offset _screen(Vec3 c) =>
      Offset(cx + c.x / c.z * focal, cy - c.y / c.z * focal);

  Offset project(Vec3 p) {
    final c = _toCamera(p);
    final s = focal / (c.z < 0.01 ? 0.01 : c.z);
    return Offset(cx + c.x * s, cy - c.y * s);
  }

  /// A polygon clipped to the near plane (Sutherland–Hodgman), so geometry
  /// behind the camera never smears across the screen. Matters in first-person view.
  List<Offset> projectClipped(List<Vec3> pts) {
    final cs = [for (final p in pts) _toCamera(p)];
    final out = <Vec3>[];
    for (var i = 0; i < cs.length; i++) {
      final a = cs[i], b = cs[(i + 1) % cs.length];
      final aIn = a.z >= near, bIn = b.z >= near;
      if (aIn) out.add(a);
      if (aIn != bIn) {
        final t = (near - a.z) / (b.z - a.z);
        out.add(Vec3(a.x + (b.x - a.x) * t, a.y + (b.y - a.y) * t, near));
      }
    }
    return [for (final c in out) _screen(c)];
  }

  /// A line segment clipped to the near plane, or null when entirely behind the camera.
  (Offset, Offset)? projectSegment(Vec3 a, Vec3 b) {
    var p = _toCamera(a), q = _toCamera(b);
    if (p.z < near && q.z < near) return null;
    Vec3 cut(Vec3 inside, Vec3 outside) {
      final t = (near - inside.z) / (outside.z - inside.z);
      return Vec3(
        inside.x + (outside.x - inside.x) * t,
        inside.y + (outside.y - inside.y) * t,
        near,
      );
    }

    if (p.z < near) {
      p = cut(q, p);
    } else if (q.z < near) {
      q = cut(p, q);
    }
    return (_screen(p), _screen(q));
  }

  /// Intersect the ray through screen point [px] with the plane y = [y].
  Vec3? floorHit(Offset px, double y) {
    final dir = forward * focal + right * (px.dx - cx) - up * (px.dy - cy);
    if (dir.y >= -1e-6) return null;
    final t = (y - position.y) / dir.y;
    return position + dir * t;
  }
}
