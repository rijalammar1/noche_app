import 'dart:math' as math;
import 'dart:ui';

import 'package:nocturne/features/venue3d/math3d.dart';

class OrbitCamera {
  OrbitCamera({
    required this.yaw,
    required this.pitch,
    required this.distance,
    required this.target,
  });
  double yaw, pitch, distance;
  Vec3 target;

  static const double fov = 0.9;
  static const double minDistance = 10,
      maxDistance = 46,
      minPitch = 0.38,
      maxPitch = 1.4;

  OrbitCamera clone() =>
      OrbitCamera(yaw: yaw, pitch: pitch, distance: distance, target: target);
  void setFrom(OrbitCamera o) {
    yaw = o.yaw;
    pitch = o.pitch;
    distance = o.distance;
    target = o.target;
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
    final focal = (size.height / 2) / math.tan(OrbitCamera.fov / 2);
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

  final Vec3 position, forward, right, up;
  final double focal, cx, cy;

  double depth(Vec3 p) => (p - position).dot(forward);

  Offset project(Vec3 p) {
    final v = p - position;
    final z = v.dot(forward);
    final s = focal / (z < 0.01 ? 0.01 : z);
    return Offset(cx + v.dot(right) * s, cy - v.dot(up) * s);
  }

  /// Intersect the ray through screen point [px] with the plane y = [y].
  Vec3? floorHit(Offset px, double y) {
    final dir = forward * focal + right * (px.dx - cx) - up * (px.dy - cy);
    if (dir.y >= -1e-6) return null;
    final t = (y - position.y) / dir.y;
    return position + dir * t;
  }
}
