enum TableZone { vip, stage, floor, bar }

extension TableZoneX on TableZone {
  String get label => switch (this) {
        TableZone.vip => 'VIP Booth',
        TableZone.stage => 'Front Row',
        TableZone.floor => 'Main Floor',
        TableZone.bar => 'Bar Side',
      };
}

class VenueTable {
  const VenueTable({
    required this.id,
    required this.zone,
    required this.x,
    required this.z,
    required this.capacity,
    required this.minSpend,
    this.rotation = 0,
  });
  final String id;
  final TableZone zone;
  final double x, z;
  final int capacity;
  final int minSpend;
  final double rotation;
  bool get isBooth => zone == TableZone.vip;
  String get title => '${zone.label} $id';
}

/// Backend-facing status of a table for a given night + time.
enum TableStatus { available, held, reserved, yours }

/// What the user sees (adds "unfit for party size" and "selected").
enum TableState { available, unfit, held, reserved, yours, selected }
