import 'dart:math' as math;

import 'package:nocturne/features/venue3d/geometry.dart';
import 'package:nocturne/features/venue3d/math3d.dart';

const _skins = [
  Rgb(236, 196, 164),
  Rgb(214, 160, 120),
  Rgb(176, 120, 84),
  Rgb(128, 84, 58),
  Rgb(92, 60, 42),
];
const _hairs = [
  Rgb(24, 20, 24),
  Rgb(60, 40, 28),
  Rgb(120, 86, 50),
  Rgb(30, 24, 40),
];
const _shirts = [
  Rgb(52, 48, 70),
  Rgb(110, 60, 130),
  Rgb(200, 70, 130),
  Rgb(50, 130, 140),
  Rgb(190, 150, 80),
  Rgb(40, 40, 48),
  Rgb(110, 110, 140),
];
const _pants = [Rgb(34, 32, 44), Rgb(44, 42, 58), Rgb(58, 48, 48)];

const djOutfit = Rgb(230, 80, 140);

/// A low-poly guest made of the same boxes and cylinders as the venue.
///
/// [y] is the ground height for a standing person, or the seat height when
/// [seated]. [facing] is the direction the person looks (0 = toward +z,
/// pi = toward -z, pi/2 = toward +x).
List<Face> buildPerson({
  required double x,
  required double z,
  required math.Random rnd,
  double y = 0,
  double facing = 0,
  bool seated = false,
  Rgb? shirt,
}) {
  final faces = <Face>[];
  final top = shirt ?? _shirts[rnd.nextInt(_shirts.length)];
  final skin = _skins[rnd.nextInt(_skins.length)];
  final hair = _hairs[rnd.nextInt(_hairs.length)];

  final double headY;
  if (seated) {
    Geo.box(
      faces,
      at: Vec3(x, y, z),
      size: const Vec3(0.46, 0.5, 0.26),
      rotY: facing,
      color: top,
    );
    headY = y + 0.5;
  } else {
    Geo.box(
      faces,
      at: Vec3(x, y, z),
      size: const Vec3(0.34, 0.78, 0.2),
      rotY: facing,
      color: _pants[rnd.nextInt(_pants.length)],
    );
    Geo.box(
      faces,
      at: Vec3(x, y + 0.78, z),
      size: const Vec3(0.46, 0.56, 0.26),
      rotY: facing,
      color: top,
    );
    headY = y + 1.34;
  }
  Geo.cylinder(
    faces,
    at: Vec3(x, headY, z),
    radius: 0.1,
    height: 0.17,
    sides: 6,
    color: skin,
  );
  Geo.box(
    faces,
    at: Vec3(x, headY + 0.15, z),
    size: const Vec3(0.2, 0.07, 0.2),
    rotY: facing,
    color: hair,
  );
  return faces;
}
