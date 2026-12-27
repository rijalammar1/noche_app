import 'dart:math' as math;
import 'dart:ui';

import 'package:nocturne/features/venue3d/math3d.dart';

class Face {
  Face(
    this.pts,
    this.normal,
    this.base, {
    this.neon = false,
    this.tableId,
    this.accent = false,
    this.phase = 0,
    this.seatTable,
    this.seatIndex,
  }) : center = _avg(pts);

  final List<Vec3> pts;
  final Vec3 normal;
  final Rgb base;
  final bool neon;
  final String? tableId;
  final bool accent; // colour comes from the table's live state
  final double phase;
  final Vec3 center;

  /// Set on guests sitting at a table: drawn only while that seat is occupied.
  final String? seatTable;
  final int? seatIndex;

  Face copyWithSeat(String table, int index) => Face(
    pts,
    normal,
    base,
    neon: neon,
    tableId: tableId,
    accent: accent,
    phase: phase,
    seatTable: table,
    seatIndex: index,
  );

  static Vec3 _avg(List<Vec3> p) {
    var x = 0.0, y = 0.0, z = 0.0;
    for (final v in p) {
      x += v.x;
      y += v.y;
      z += v.z;
    }
    return Vec3(x / p.length, y / p.length, z / p.length);
  }
}

class Blob {
  Blob(this.points, this.center);
  final List<Offset> points; // x/z on the floor
  final Offset center;

  factory Blob.circle(double x, double z, double r, [int n = 14]) => Blob([
    for (var i = 0; i < n; i++)
      Offset(
        x + math.cos(2 * math.pi * i / n) * r,
        z + math.sin(2 * math.pi * i / n) * r,
      ),
  ], Offset(x, z));

  factory Blob.rect(double x, double z, double w, double d, [double rot = 0]) {
    final c = math.cos(rot), s = math.sin(rot);
    Offset p(double lx, double lz) =>
        Offset(x + lx * c + lz * s, z - lx * s + lz * c);
    return Blob([
      p(-w / 2, -d / 2),
      p(w / 2, -d / 2),
      p(w / 2, d / 2),
      p(-w / 2, d / 2),
    ], Offset(x, z));
  }
}

class FloorTile {
  FloorTile(this.pts, this.cx, this.cz);
  final List<Vec3> pts;
  final double cx, cz;
}

abstract final class Geo {
  /// Axis box sitting at [at] (bottom centre). Big faces are subdivided so the
  /// painter's-algorithm depth sort stays local and the lighting stays smooth.
  static void box(
    List<Face> out, {
    required Vec3 at,
    required Vec3 size,
    double rotY = 0,
    required Rgb color,
    bool neon = false,
    bool accentTop = false,
    String? tableId,
    double maxTile = 2.5,
    double phase = 0,
  }) {
    final hx = size.x / 2, hz = size.z / 2, h = size.y;
    final c = math.cos(rotY), s = math.sin(rotY);
    Vec3 tf(Vec3 p) =>
        Vec3(at.x + p.x * c + p.z * s, at.y + p.y, at.z - p.x * s + p.z * c);
    Vec3 rn(Vec3 n) => Vec3(n.x * c + n.z * s, n.y, -n.x * s + n.z * c);

    void quad(Vec3 o, Vec3 u, Vec3 v, Vec3 n, {bool top = false}) {
      final nu = math.max(1, (u.length / maxTile).ceil());
      final nv = math.max(1, (v.length / maxTile).ceil());
      for (var i = 0; i < nu; i++) {
        for (var j = 0; j < nv; j++) {
          Vec3 p(int a, int b) => tf(o + u * (a / nu) + v * (b / nv));
          out.add(
            Face(
              [p(i, j), p(i + 1, j), p(i + 1, j + 1), p(i, j + 1)],
              rn(n),
              color,
              neon: neon,
              accent: top && accentTop,
              tableId: top && accentTop ? tableId : null,
              phase: neon ? phase + i * 1.7 + j * 2.3 + at.x * 0.9 : 0,
            ),
          );
        }
      }
    }

    quad(
      Vec3(-hx, h, -hz),
      Vec3(2 * hx, 0, 0),
      Vec3(0, 0, 2 * hz),
      const Vec3(0, 1, 0),
      top: true,
    );
    quad(
      Vec3(hx, 0, -hz),
      Vec3(0, 0, 2 * hz),
      Vec3(0, h, 0),
      const Vec3(1, 0, 0),
    );
    quad(
      Vec3(-hx, 0, -hz),
      Vec3(0, 0, 2 * hz),
      Vec3(0, h, 0),
      const Vec3(-1, 0, 0),
    );
    quad(
      Vec3(-hx, 0, hz),
      Vec3(2 * hx, 0, 0),
      Vec3(0, h, 0),
      const Vec3(0, 0, 1),
    );
    quad(
      Vec3(-hx, 0, -hz),
      Vec3(2 * hx, 0, 0),
      Vec3(0, h, 0),
      const Vec3(0, 0, -1),
    );
  }

  static void cylinder(
    List<Face> out, {
    required Vec3 at,
    required double radius,
    required double height,
    int sides = 10,
    required Rgb color,
    bool accentCap = false,
    String? tableId,
    Rgb? capColor,
  }) {
    for (var i = 0; i < sides; i++) {
      final a0 = 2 * math.pi * i / sides, a1 = 2 * math.pi * (i + 1) / sides;
      final am = (a0 + a1) / 2;
      Vec3 p(double a, double y) => Vec3(
        at.x + math.cos(a) * radius,
        at.y + y,
        at.z + math.sin(a) * radius,
      );
      out.add(
        Face(
          [p(a0, 0), p(a1, 0), p(a1, height), p(a0, height)],
          Vec3(math.cos(am), 0, math.sin(am)),
          color,
        ),
      );
    }
    out.add(
      Face(
        [
          for (var i = 0; i < sides; i++)
            Vec3(
              at.x + math.cos(2 * math.pi * i / sides) * radius,
              at.y + height,
              at.z + math.sin(2 * math.pi * i / sides) * radius,
            ),
        ],
        const Vec3(0, 1, 0),
        capColor ?? color,
        accent: accentCap,
        tableId: accentCap ? tableId : null,
      ),
    );
  }
}
