import 'dart:math' as math;

class Vec3 {
  const Vec3(this.x, this.y, this.z);
  final double x, y, z;
  Vec3 operator +(Vec3 o) => Vec3(x + o.x, y + o.y, z + o.z);
  Vec3 operator -(Vec3 o) => Vec3(x - o.x, y - o.y, z - o.z);
  Vec3 operator *(double s) => Vec3(x * s, y * s, z * s);
  double dot(Vec3 o) => x * o.x + y * o.y + z * o.z;
  Vec3 cross(Vec3 o) =>
      Vec3(y * o.z - z * o.y, z * o.x - x * o.z, x * o.y - y * o.x);
  double get length => math.sqrt(x * x + y * y + z * z);
  Vec3 normalized() {
    final l = length;
    return l == 0 ? this : Vec3(x / l, y / l, z / l);
  }

  static Vec3 lerp(Vec3 a, Vec3 b, double t) =>
      Vec3(a.x + (b.x - a.x) * t, a.y + (b.y - a.y) * t, a.z + (b.z - a.z) * t);
}

/// Linear-ish RGB in 0..255 used for the software-lit 3D scene.
class Rgb {
  const Rgb(this.r, this.g, this.b);
  final double r, g, b;
  Rgb mix(Rgb o, double t) =>
      Rgb(r + (o.r - r) * t, g + (o.g - g) * t, b + (o.b - b) * t);
}

int packRgb(double r, double g, double b) {
  final ri = r < 0 ? 0 : (r > 255 ? 255 : r.round());
  final gi = g < 0 ? 0 : (g > 255 ? 255 : g.round());
  final bi = b < 0 ? 0 : (b > 255 ? 255 : b.round());
  return (255 << 24) | (ri << 16) | (gi << 8) | bi;
}
