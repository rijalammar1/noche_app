import 'dart:math' as math;

import 'package:noche/features/venue3d/math3d.dart';

/// Per-vertex lighting: a soft key light plus two animated point lights
/// (stage = green, bar = cool white), then depth haze toward the backdrop.
class SceneLighting {
  static final Vec3 _keyDir = const Vec3(0.35, 0.85, 0.4).normalized();
  static const Vec3 _stagePos = Vec3(0, 5, -12);
  static const Vec3 _barPos = Vec3(9.8, 2.5, 4);

  double _stage = 1, _bar = 1;

  /// Advances the light pulses to time [t] (seconds).
  void update(double t) {
    _stage = 0.75 + 0.25 * math.sin(t * 1.7);
    _bar = 0.7 + 0.3 * math.sin(t * 1.1 + 1.0);
  }

  /// Lambert term of a point light with distance falloff.
  static double _point(Vec3 light, Vec3 p, Vec3 n, double falloff) {
    final dx = light.x - p.x, dy = light.y - p.y, dz = light.z - p.z;
    final d2 = dx * dx + dy * dy + dz * dz;
    final ndl = math.max(0.0, (n.x * dx + n.y * dy + n.z * dz) / math.sqrt(d2));
    return ndl / (1 + d2 / falloff);
  }

  int lit(Rgb c, Vec3 p, Vec3 n, double fog) {
    final key = math.max(0.0, n.dot(_keyDir)) * 0.42;
    final s = _point(_stagePos, p, n, 110) * _stage * 1.25;
    final b = _point(_barPos, p, n, 60) * _bar * 0.9;
    return _hazed(
      c.r * (0.38 + key + s * 0.15 + b * 0.7),
      c.g * (0.42 + key + s * 1.0 + b * 0.9),
      c.b * (0.42 + key + s * 0.45 + b * 0.8),
      fog,
    );
  }

  /// Self-lit (neon) colour: pulses instead of reacting to lights.
  int neon(Rgb c, double pulse, double fog) =>
      _hazed(c.r * pulse, c.g * pulse, c.b * pulse, fog);

  static int _hazed(double r, double g, double b, double fog) {
    final inv = 1 - fog;
    return packRgb(r * inv + 8 * fog, g * inv + 15 * fog, b * inv + 15 * fog);
  }
}
