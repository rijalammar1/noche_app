import 'package:nocturne/data/models/venue_table.dart';

/// One floor plan shared by all venues; minimum spend scales per club.
List<VenueTable> buildTables(double factor) {
  int spend(int base) => (base * factor / 100000).round() * 100000;
  VenueTable table(
    String id,
    TableZone zone,
    double x,
    double z,
    int capacity,
    int minSpend,
  ) => VenueTable(
    id: id,
    zone: zone,
    x: x,
    z: z,
    capacity: capacity,
    minSpend: spend(minSpend),
  );

  const vipZ = [-6.0, -1.5, 3.0, 7.5];
  const stage = [(-7.2, -9.5), (-7.2, -5.5), (7.2, -9.5), (7.2, -5.5)];
  const rowA = [-5.4, -1.8, 1.8, 5.4];
  const rowB = [-3.6, 0.0, 3.6];

  return [
    for (var i = 0; i < 4; i++)
      table(
        'V${i + 1}',
        TableZone.vip,
        -9.6,
        vipZ[i],
        i < 2 ? 10 : 8,
        i < 2 ? 12000000 : 9000000,
      ),
    for (var i = 0; i < 4; i++)
      table('S${i + 1}', TableZone.stage, stage[i].$1, stage[i].$2, 6, 7000000),
    for (var i = 0; i < 4; i++)
      table('F${i + 1}', TableZone.floor, rowA[i], 1.5, 5, 4500000),
    for (var i = 0; i < 3; i++)
      table('F${i + 5}', TableZone.floor, rowB[i], 6.8, 6, 4000000),
    table('B1', TableZone.bar, 6.9, 5.5, 4, 2500000),
    table('B2', TableZone.bar, 6.9, 10.0, 4, 2500000),
  ];
}
