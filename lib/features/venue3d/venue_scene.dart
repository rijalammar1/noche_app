import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'package:nocturne/data/models/venue_table.dart';
import 'package:nocturne/features/venue3d/geometry.dart';
import 'package:nocturne/features/venue3d/math3d.dart';
import 'package:nocturne/features/venue3d/people.dart';

class SceneLabel {
  const SceneLabel(this.text, this.at);
  final String text;
  final Vec3 at;
}

const _stage = Rgb(66, 62, 82);
const _dark = Rgb(58, 55, 74);
const _metal = Rgb(96, 94, 112);
const _leather = Rgb(104, 70, 100);
const _leatherLight = Rgb(128, 90, 120);
const _barBody = Rgb(62, 58, 78);
const _barTop = Rgb(140, 112, 86);
const _rose = Rgb(255, 70, 150);
const _cyan = Rgb(70, 210, 255);
const _gold = Rgb(200, 160, 90);

/// Static venue geometry. Built once per venue; the renderer only re-projects.
class VenueScene {
  VenueScene(this.tables) {
    _build();
  }
  final List<VenueTable> tables;
  final Map<String, VenueTable> byId = {};
  final List<Face> solids = [];
  final List<Blob> shadows = [];
  final List<FloorTile> danceTiles = [];
  final Map<String, Vec3> labelAnchor = {};

  /// Seats with a guest model per table; guests show only for occupied tables.
  final Map<String, int> seatCount = {};

  final math.Random _rnd = math.Random(42);

  static const sceneLabels = [
    SceneLabel('STAGE', Vec3(0, 0.1, -10.6)),
    SceneLabel('BAR', Vec3(10.9, 1.6, 4)),
    SceneLabel('ENTRANCE', Vec3(0, 3.8, 14.6)),
  ];

  void _build() {
    _buildStage();
    _buildBar();
    _buildEntrance();
    _buildDanceFloor();
    for (final t in tables) {
      byId[t.id] = t;
      t.isBooth ? _booth(t) : _round(t);
    }
    _buildCrowd();
  }

  void _buildStage() {
    Geo.box(
      solids,
      at: const Vec3(0, 0, -13.1),
      size: const Vec3(11, 0.7, 3.6),
      color: _stage,
    );
    Geo.box(
      solids,
      at: const Vec3(0, 0.7, -13.4),
      size: const Vec3(3.8, 1.0, 1.2),
      color: _dark,
    );
    Geo.box(
      solids,
      at: const Vec3(0, 1.7, -13.4),
      size: const Vec3(3.4, 0.08, 0.8),
      color: _metal,
    );
    Geo.box(
      solids,
      at: const Vec3(0, 0.82, -12.78),
      size: const Vec3(3.6, 0.3, 0.04),
      color: _cyan,
      neon: true,
    );
    Geo.box(
      solids,
      at: const Vec3(0, 0, -14.85),
      size: const Vec3(11, 5.2, 0.2),
      color: _dark,
    );
    Geo.box(
      solids,
      at: const Vec3(0, 0.9, -14.72),
      size: const Vec3(10, 3.4, 0.05),
      color: _rose,
      neon: true,
      maxTile: 1.0,
    );
    for (final sx in [-6.4, 6.4]) {
      Geo.box(
        solids,
        at: Vec3(sx, 0, -12.8),
        size: const Vec3(1.3, 2.6, 1.3),
        color: _dark,
      );
      shadows.add(Blob.rect(sx, -12.8, 1.8, 1.8));
    }
    shadows.add(Blob.rect(0, -13.1, 11.8, 4.2));
  }

  void _buildBar() {
    Geo.box(
      solids,
      at: const Vec3(10.9, 0, 4),
      size: const Vec3(1.6, 1.15, 14),
      color: _barBody,
    );
    Geo.box(
      solids,
      at: const Vec3(10.9, 1.15, 4),
      size: const Vec3(1.9, 0.08, 14.2),
      color: _barTop,
    );
    Geo.box(
      solids,
      at: const Vec3(10.05, 0.2, 4),
      size: const Vec3(0.05, 0.1, 13.6),
      color: _cyan,
      neon: true,
    );
    Geo.box(
      solids,
      at: const Vec3(11.75, 0, 4),
      size: const Vec3(0.5, 2.4, 14),
      color: _dark,
    );
    Geo.box(
      solids,
      at: const Vec3(11.46, 1.5, 4),
      size: const Vec3(0.04, 0.06, 13),
      color: _cyan,
      neon: true,
    );
    shadows.add(Blob.rect(10.9, 4, 2.6, 14.8));
    for (var k = 0; k < 9; k++) {
      Geo.cylinder(
        solids,
        at: Vec3(9.2, 0, -1.5 + k * 1.5),
        radius: 0.26,
        height: 0.7,
        sides: 8,
        color: _leather,
        capColor: _leatherLight,
      );
    }
  }

  void _buildEntrance() {
    for (final px in [-1.8, 1.8]) {
      Geo.box(
        solids,
        at: Vec3(px, 0, 14.6),
        size: const Vec3(0.4, 3.2, 0.4),
        color: _dark,
      );
    }
    Geo.box(
      solids,
      at: const Vec3(0, 3.2, 14.6),
      size: const Vec3(4, 0.18, 0.4),
      color: _rose,
      neon: true,
    );
  }

  void _buildDanceFloor() {
    for (var ix = -5; ix < 5; ix++) {
      for (var iz = -11; iz < -4; iz++) {
        final x0 = ix + 0.04, x1 = ix + 0.96, z0 = iz + 0.04, z1 = iz + 0.96;
        danceTiles.add(
          FloorTile(
            [
              Vec3(x0, 0.01, z0),
              Vec3(x1, 0.01, z0),
              Vec3(x1, 0.01, z1),
              Vec3(x0, 0.01, z1),
            ],
            ix + 0.5,
            iz + 0.5,
          ),
        );
      }
    }
  }

  // ---- tables ------------------------------------------------------------

  void _seat(VenueTable t, int index, List<Face> person) =>
      solids.addAll(person.map((f) => f.copyWithSeat(t.id, index)));

  void _booth(VenueTable t) {
    final r = t.rotation;
    final c = math.cos(r), s = math.sin(r);
    Vec3 w(double lx, double lz) =>
        Vec3(t.x + lx * c + lz * s, 0, t.z - lx * s + lz * c);
    Geo.box(
      solids,
      at: w(-1.15, 0),
      size: const Vec3(0.5, 1.15, 3.6),
      rotY: r,
      color: _leather,
    );
    Geo.box(
      solids,
      at: w(-0.55, 0),
      size: const Vec3(0.8, 0.5, 3.6),
      rotY: r,
      color: _leatherLight,
    );
    for (final sz in [-1.6, 1.6]) {
      Geo.box(
        solids,
        at: w(0.6, sz),
        size: const Vec3(1.6, 0.5, 0.45),
        rotY: r,
        color: _leatherLight,
      );
    }
    Geo.box(
      solids,
      at: w(0.55, 0),
      size: const Vec3(1.0, 0.55, 1.7),
      rotY: r,
      color: _dark,
      accentTop: true,
      tableId: t.id,
    );
    for (final bz in [-0.4, 0.4]) {
      final p = w(0.55, bz);
      Geo.cylinder(
        solids,
        at: Vec3(p.x, 0.55, p.z),
        radius: 0.07,
        height: 0.32,
        sides: 6,
        color: _gold,
      );
    }
    shadows.add(Blob.rect(t.x, t.z, 3.0, 3.9, r));
    labelAnchor[t.id] = Vec3(t.x, 2.3, t.z);

    // Three guests on the sofa, one on each armrest. (lx, lz, seat height, facing)
    final seats = [
      (-0.55, -1.1, 0.5, math.pi / 2 + r),
      (-0.55, 0.0, 0.5, math.pi / 2 + r),
      (-0.55, 1.1, 0.5, math.pi / 2 + r),
      (0.6, -1.6, 0.5, r),
      (0.6, 1.6, 0.5, math.pi + r),
    ];
    for (var k = 0; k < seats.length; k++) {
      final (lx, lz, y, facing) = seats[k];
      final p = w(lx, lz);
      _seat(
        t,
        k,
        buildPerson(
          x: p.x,
          z: p.z,
          y: y,
          facing: facing,
          seated: true,
          rnd: _rnd,
        ),
      );
    }
    seatCount[t.id] = seats.length;
  }

  void _round(VenueTable t) {
    final big = t.zone == TableZone.stage;
    final rad = big ? 0.75 : 0.65;
    Geo.cylinder(
      solids,
      at: Vec3(t.x, 0, t.z),
      radius: 0.12,
      height: 0.82,
      sides: 6,
      color: _metal,
    );
    Geo.cylinder(
      solids,
      at: Vec3(t.x, 0.82, t.z),
      radius: rad,
      height: 0.09,
      sides: 12,
      color: _dark,
      accentCap: true,
      tableId: t.id,
    );
    final n = t.capacity >= 6 ? 5 : 4;
    for (var k = 0; k < n; k++) {
      final a = 2 * math.pi * k / n + 0.4;
      final sx = t.x + math.cos(a) * 1.15, sz = t.z + math.sin(a) * 1.15;
      Geo.cylinder(
        solids,
        at: Vec3(sx, 0, sz),
        radius: 0.24,
        height: 0.62,
        sides: 6,
        color: _leather,
        capColor: _leatherLight,
      );
      // Guest on this stool, facing the table.
      final facing = math.atan2(-math.cos(a), -math.sin(a));
      _seat(
        t,
        k,
        buildPerson(
          x: sx,
          z: sz,
          y: 0.62,
          facing: facing,
          seated: true,
          rnd: _rnd,
        ),
      );
    }
    seatCount[t.id] = n;
    shadows.add(Blob.circle(t.x + 0.15, t.z + 0.15, 1.5));
    labelAnchor[t.id] = Vec3(t.x, 1.8, t.z);
  }

  // ---- people ------------------------------------------------------------

  void _buildCrowd() {
    // DJ behind the decks.
    solids.addAll(
      buildPerson(
        x: 0,
        z: -14.35,
        y: 0.7,
        facing: 0,
        rnd: _rnd,
        shirt: djOutfit,
      ),
    );

    // Dancers, spread out so nobody overlaps.
    final spots = <Offset>[];
    for (var tries = 0; spots.length < 14 && tries < 200; tries++) {
      final p = Offset(
        -4.4 + _rnd.nextDouble() * 8.8,
        -10.4 + _rnd.nextDouble() * 5.4,
      );
      if (spots.every((q) => (q - p).distance > 1.0)) spots.add(p);
    }
    for (final p in spots) {
      final facing =
          math.pi + (_rnd.nextDouble() - 0.5) * 0.8; // toward the stage
      solids.addAll(buildPerson(x: p.dx, z: p.dy, facing: facing, rnd: _rnd));
    }

    // Guests on the bar stools (x = 9.2, z = -1.5 + 1.5 * k), facing the bar.
    for (final k in [1, 2, 4, 5, 7]) {
      solids.addAll(
        buildPerson(
          x: 9.2,
          z: -1.5 + k * 1.5,
          y: 0.62,
          facing: math.pi / 2,
          seated: true,
          rnd: _rnd,
        ),
      );
    }

    // Standing near the bar, and a doorman at the entrance.
    for (final (x, z) in const [(8.3, 0.8), (8.3, 3.4), (8.4, 8.0)]) {
      solids.addAll(
        buildPerson(
          x: x,
          z: z,
          facing: math.pi / 2 + (_rnd.nextDouble() - 0.5) * 0.6,
          rnd: _rnd,
        ),
      );
    }
    solids.addAll(buildPerson(x: 0.9, z: 13.9, facing: math.pi, rnd: _rnd));
  }
}
