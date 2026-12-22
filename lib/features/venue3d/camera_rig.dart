import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:nocturne/data/models/venue_table.dart';
import 'package:nocturne/features/venue3d/camera.dart';
import 'package:nocturne/features/venue3d/math3d.dart';

final Map<String, OrbitCamera> cameraPresets = {
  'Overview': OrbitCamera(
    yaw: 0.22,
    pitch: 1.0,
    distance: 40,
    target: const Vec3(0, 0, 1),
  ),
  'Stage': OrbitCamera(
    yaw: 0,
    pitch: 0.5,
    distance: 17,
    target: const Vec3(0, 0.8, -9),
  ),
  'VIP': OrbitCamera(
    yaw: 1.05,
    pitch: 0.62,
    distance: 20,
    target: const Vec3(-8.5, 0, 1.5),
  ),
  'Bar': OrbitCamera(
    yaw: -1.05,
    pitch: 0.62,
    distance: 20,
    target: const Vec3(9.5, 0, 4),
  ),
};

/// Camera motion: the visible camera [cam] is critically damped toward [goal].
/// Gestures, presets and table focus only move the goal, so they all share one
/// easing path.
class CameraRig {
  /// Seconds of slow easing at the start, so the camera visibly flies in.
  static const flyInSeconds = 1.6;

  // Starts high and far, then eases down to the Overview preset (the goal).
  final OrbitCamera cam = OrbitCamera(
    yaw: -0.7,
    pitch: 1.35,
    distance: 62,
    target: const Vec3(0, 0, 4),
  );
  final OrbitCamera goal = cameraPresets['Overview']!.clone();

  double _lastScale = 1, _lastRotation = 0;

  /// Advances the camera by [dt] seconds; [time] is seconds since the viewer started.
  void tick(double dt, double time) {
    final k =
        1 -
        math.exp(
          -dt * (time < flyInSeconds ? 2.6 : 8),
        ); // slow arrival, then snappy
    cam.yaw += (goal.yaw - cam.yaw) * k;
    cam.pitch += (goal.pitch - cam.pitch) * k;
    cam.distance += (goal.distance - cam.distance) * k;
    cam.target = Vec3.lerp(cam.target, goal.target, k);
  }

  void applyPreset(String name) => goal.setFrom(cameraPresets[name]!);

  void focusTable(VenueTable t) {
    goal.target = Vec3(t.x * 0.85, 0, t.z * 0.85);
    goal.distance = math.min(goal.distance, 24);
  }

  void beginGesture() {
    _lastScale = 1;
    _lastRotation = 0;
  }

  /// One finger orbits; two fingers zoom, twist and pan.
  void updateGesture(ScaleUpdateDetails d) {
    if (d.pointerCount >= 2) {
      final ds = d.scale / _lastScale;
      _lastScale = d.scale;
      goal.distance = (goal.distance / ds)
          .clamp(OrbitCamera.minDistance, OrbitCamera.maxDistance)
          .toDouble();
      goal.yaw -= (d.rotation - _lastRotation) * 0.8;
      _lastRotation = d.rotation;
      _pan(d.focalPointDelta);
    } else {
      goal.yaw -= d.focalPointDelta.dx * 0.008;
      goal.pitch = (goal.pitch + d.focalPointDelta.dy * 0.006)
          .clamp(OrbitCamera.minPitch, OrbitCamera.maxPitch)
          .toDouble();
    }
  }

  void _pan(Offset delta) {
    final yaw = goal.yaw;
    final right = Vec3(math.cos(yaw), 0, -math.sin(yaw));
    final fwd = Vec3(-math.sin(yaw), 0, -math.cos(yaw));
    final k = goal.distance * 0.0016;
    final tx = goal.target.x - right.x * delta.dx * k + fwd.x * delta.dy * k;
    final tz = goal.target.z - right.z * delta.dx * k + fwd.z * delta.dy * k;
    goal.target = Vec3(
      tx.clamp(-11.0, 11.0).toDouble(),
      0,
      tz.clamp(-13.0, 13.0).toDouble(),
    );
  }
}
