import 'package:flutter/painting.dart' show Color;
import 'package:nocturne/core/media/unsplash.dart';
import 'package:nocturne/data/models/catalog.dart';
import 'package:nocturne/data/models/event.dart';
import 'package:nocturne/data/models/venue.dart';
import 'package:nocturne/data/models/venue_table.dart';

/// One floor plan shared by all venues; minimum spend scales per club.
List<VenueTable> _tables(double f) {
  int s(int base) => (base * f / 100000).round() * 100000;
  const vipZ = [-6.0, -1.5, 3.0, 7.5];
  const floorA = [-5.4, -1.8, 1.8, 5.4];
  const floorB = [-3.6, 0.0, 3.6];
  return [
        for (var i = 0; i < 4; i++)
          VenueTable(
            id: 'V${i + 1}',
            zone: TableZone.vip,
            x: -9.6,
            z: vipZ[i],
            capacity: i < 2 ? 10 : 8,
            minSpend: s(i < 2 ? 12000000 : 9000000),
          ),
        const VenueTable(
          id: 'S1',
          zone: TableZone.stage,
          x: -7.2,
          z: -9.5,
          capacity: 6,
          minSpend: 7000000,
        ),
        const VenueTable(
          id: 'S2',
          zone: TableZone.stage,
          x: -7.2,
          z: -5.5,
          capacity: 6,
          minSpend: 7000000,
        ),
        const VenueTable(
          id: 'S3',
          zone: TableZone.stage,
          x: 7.2,
          z: -9.5,
          capacity: 6,
          minSpend: 7000000,
        ),
        const VenueTable(
          id: 'S4',
          zone: TableZone.stage,
          x: 7.2,
          z: -5.5,
          capacity: 6,
          minSpend: 7000000,
        ),
        for (var i = 0; i < 4; i++)
          VenueTable(
            id: 'F${i + 1}',
            zone: TableZone.floor,
            x: floorA[i],
            z: 1.5,
            capacity: 5,
            minSpend: s(4500000),
          ),
        for (var i = 0; i < 3; i++)
          VenueTable(
            id: 'F${i + 5}',
            zone: TableZone.floor,
            x: floorB[i],
            z: 6.8,
            capacity: 6,
            minSpend: s(4000000),
          ),
        VenueTable(
          id: 'B1',
          zone: TableZone.bar,
          x: 6.9,
          z: 5.5,
          capacity: 4,
          minSpend: s(2500000),
        ),
        VenueTable(
          id: 'B2',
          zone: TableZone.bar,
          x: 6.9,
          z: 10.0,
          capacity: 4,
          minSpend: s(2500000),
        ),
      ]
      .map(
        (t) => t.zone == TableZone.stage
            ? VenueTable(
                id: t.id,
                zone: t.zone,
                x: t.x,
                z: t.z,
                capacity: t.capacity,
                minSpend: s(t.minSpend),
                rotation: t.rotation,
              )
            : t,
      )
      .toList();
}

List<MenuItem> _menu(String signature, double f) {
  int p(int base) => (base * f / 5000).round() * 5000;
  return [
    MenuItem(
      id: 'b1',
      name: 'Grey Goose 1L',
      description: 'Vodka, served with four mixers',
      category: 'Bottles',
      price: p(3800000),
    ),
    MenuItem(
      id: 'b2',
      name: 'Hennessy VSOP',
      description: 'Cognac, 70cl',
      category: 'Bottles',
      price: p(4200000),
    ),
    MenuItem(
      id: 'b3',
      name: 'Moët & Chandon Brut',
      description: 'Champagne, with sparklers',
      category: 'Bottles',
      price: p(3600000),
    ),
    MenuItem(
      id: 'b4',
      name: 'Dom Pérignon',
      description: 'Vintage champagne, ceremonial service',
      category: 'Bottles',
      price: p(9800000),
    ),
    MenuItem(
      id: 'c1',
      name: signature,
      description: 'House signature, stirred over a single clear cube',
      category: 'Cocktails',
      price: p(185000),
    ),
    MenuItem(
      id: 'c2',
      name: 'Smoked Old Fashioned',
      description: 'Bourbon, cherrywood smoke, demerara',
      category: 'Cocktails',
      price: p(185000),
    ),
    MenuItem(
      id: 'c3',
      name: 'Yuzu Spritz',
      description: 'Yuzu, prosecco, bitter citrus',
      category: 'Cocktails',
      price: p(150000),
    ),
    MenuItem(
      id: 'c4',
      name: 'Espresso Martini',
      description: 'Single-origin espresso, vodka, vanilla',
      category: 'Cocktails',
      price: p(160000),
    ),
    MenuItem(
      id: 'f1',
      name: 'Wagyu Sliders (6)',
      description: 'Brioche, truffle aioli, pickled shallot',
      category: 'Food',
      price: p(320000),
      isFood: true,
    ),
    MenuItem(
      id: 'f2',
      name: 'Truffle Fries',
      description: 'Parmesan, chive, black truffle salt',
      category: 'Food',
      price: p(140000),
      isFood: true,
    ),
    MenuItem(
      id: 'f3',
      name: 'Tuna Tartare Cones',
      description: 'Sesame cone, ponzu, avocado',
      category: 'Food',
      price: p(210000),
      isFood: true,
    ),
    MenuItem(
      id: 'f4',
      name: 'Sharing Platter',
      description: 'Satay, spring rolls, sambal matah, crudités',
      category: 'Food',
      price: p(540000),
      isFood: true,
    ),
  ];
}

List<Package> _packages(double f) {
  int p(int base) => (base * f / 50000).round() * 50000;
  return [
    Package(
      id: 'p1',
      name: 'Bottle Duo',
      description: 'Two bottles, one night.',
      price: p(7200000),
      includes: ['2 premium bottles', '8 mixers', 'Sparkler service'],
    ),
    Package(
      id: 'p2',
      name: 'Host Package',
      description: 'For the person organising the night.',
      price: p(5400000),
      includes: ['1 bottle', 'Sharing platter', 'Priority entry for 6'],
    ),
  ];
}

const _promos = [
  Promotion(
    id: 'early',
    title: 'Early Seating',
    description: '15% off your pre-order when seated by 22:00.',
    percentOff: 15,
    rule: PromoRule.earlySeating,
  ),
  Promotion(
    id: 'week',
    title: 'Weeknight Sessions',
    description: '10% off pre-orders Monday to Thursday.',
    percentOff: 10,
    rule: PromoRule.weekdays,
  ),
];

Catalog buildCatalog() {
  final clubs = [
    Club(
      id: 'obsidian',
      name: 'Obsidian',
      tagline: 'Techno in a black-glass room.',
      area: 'SCBD',
      city: 'Jakarta',
      genre: 'Techno · House',
      rating: 4.8,
      accent: const Color(0xFF7C5CFF),
      seed: 11,
      about: 'A 600-capacity room built around a single sound system and a wall-sized LED canvas. Doors open late, the floor fills early, and the booths overlook everything.',
      hours: '21:00 – 04:00',
      dressCode: 'Smart black',
      tables: _tables(1.0),
      menu: _menu('Obsidian Negroni', 1.0),
      packages: _packages(1.0),
      promotions: _promos,
      imageUrl: Unsplash.pick(0, width: 1000),
    ),
    Club(
      id: 'velvet',
      name: 'Velvet Hour',
      tagline: 'Deep house after sunset.',
      area: 'Seminyak',
      city: 'Bali',
      genre: 'Deep House · Afro',
      rating: 4.6,
      accent: const Color(0xFFFF6B4A),
      seed: 23,
      about: 'Warm light, low ceilings and long sets. Velvet Hour is built for people who stay until the last record.',
      hours: '20:00 – 03:00',
      dressCode: 'Resort chic',
      tables: _tables(0.85),
      menu: _menu('Velvet Sour', 0.9),
      packages: _packages(0.9),
      promotions: _promos,
      imageUrl: Unsplash.pick(1, width: 1000),
    ),
    Club(
      id: 'aurum',
      name: 'Aurum',
      tagline: 'R&B, hip-hop, gold light.',
      area: 'Kemang',
      city: 'Jakarta',
      genre: 'R&B · Hip-Hop',
      rating: 4.7,
      accent: const Color(0xFFD8B26E),
      seed: 37,
      about: 'A members-style lounge with a proper dance floor. Live vocalists on weekends, bottle service all week.',
      hours: '21:00 – 03:00',
      dressCode: 'Elegant',
      tables: _tables(1.1),
      menu: _menu('Aurum Old Fashioned', 1.1),
      packages: _packages(1.1),
      promotions: _promos,
      imageUrl: Unsplash.pick(2, width: 1000),
    ),
  ];

  final djs = [
    DjProfile(
      id: 'kaelo',
      imageUrl: Unsplash.dj(0),
      name: 'Kaelo',
      genre: 'Techno',
      hometown: 'Berlin',
      color: Color(0xFF7C5CFF),
      bio: 'Driving, hypnotic techno with a taste for long builds. Resident at Obsidian since opening.',
    ),
    DjProfile(
      id: 'mira',
      imageUrl: Unsplash.dj(1),
      name: 'Mira Voss',
      genre: 'Melodic House',
      hometown: 'Amsterdam',
      color: Color(0xFFFF4D8D),
      bio: 'Melodic house and live-looped vocals. Known for closing sets that run past sunrise.',
    ),
    DjProfile(
      id: 'sol',
      imageUrl: Unsplash.dj(2),
      name: 'Sol Marín',
      genre: 'Afro House',
      hometown: 'Lisbon',
      color: Color(0xFFFF6B4A),
      bio: 'Percussive, sun-soaked sets rooted in Afro and Latin rhythms.',
    ),
    DjProfile(
      id: 'nina',
      imageUrl: Unsplash.dj(3),
      name: 'Nina Arai',
      genre: 'Deep House',
      hometown: 'Tokyo',
      color: Color(0xFF4DF0C0),
      bio: 'Crate-digging deep house with an ear for the unexpected edit.',
    ),
    DjProfile(
      id: 'dusk',
      imageUrl: Unsplash.dj(4),
      name: 'Dusk Theory',
      genre: 'Electronica',
      hometown: 'London',
      color: Color(0xFF58A6FF),
      bio: 'Hybrid live act: modular synths, drum machines and a lot of low end.',
    ),
    DjProfile(
      id: 'arjuna',
      imageUrl: Unsplash.dj(5),
      name: 'Arjuna',
      genre: 'R&B · Hip-Hop',
      hometown: 'Jakarta',
      color: Color(0xFFD8B26E),
      bio:
          'Open-format selector blending R&B, hip-hop and Indonesian classics.',
    ),
  ];

  final t = DateTime.now();
  DateTime d(int n) => DateTime(t.year, t.month, t.day).add(Duration(days: n));
  var posterIndex = 0; // cycles the photo pool so posters vary
  EventItem e(
    String id,
    String club,
    String title,
    int day,
    String doors,
    String type,
    String genre,
    List<String> dj,
    String desc,
  ) => EventItem(
    id: id,
    clubId: club,
    title: title,
    date: d(day),
    doors: doors,
    type: type,
    genre: genre,
    djIds: dj,
    description: desc,
    imageUrl: Unsplash.pick(posterIndex++, width: 1000),
  );

  final events = [
    e(
      'e1',
      'obsidian',
      'Subterranean',
      0,
      '22:00',
      'DJ Set',
      'Techno',
      ['kaelo', 'mira'],
      'Four hours of peak-time techno under the full LED wall. Kaelo opens, Mira Voss takes it to close.',
    ),
    e('e2', 'velvet', 'Afterglow', 0, '21:00', 'Residency', 'Deep House', [
      'sol',
      'nina',
    ], 'Sol Marín and Nina Arai trade records from golden hour to last call.'),
    e(
      'e3',
      'aurum',
      'Gold Room Live',
      1,
      '22:00',
      'Live Performance',
      'R&B',
      ['arjuna'],
      'A live vocal set backed by Arjuna, then an open-format dance floor until late.',
    ),
    e(
      'e4',
      'obsidian',
      'Dusk Theory: Hybrid Live',
      2,
      '22:00',
      'Live Performance',
      'Electronica',
      ['dusk'],
      'A full modular-synth live performance, built for the big system.',
    ),
    e(
      'e5',
      'velvet',
      'Sunset Rituals',
      3,
      '20:00',
      'DJ Set',
      'Afro House',
      ['sol'],
      'Percussion-led house as the sun drops. Come early for the best tables.',
    ),
    e('e6', 'aurum', 'Midnight Motown', 4, '22:00', 'DJ Set', 'R&B', [
      'arjuna',
      'nina',
    ], 'Soul, R&B and hip-hop classics from midnight onward.'),
    e('e7', 'obsidian', 'Warehouse 01', 5, '22:00', 'DJ Set', 'Techno', [
      'kaelo',
      'dusk',
    ], 'Raw, industrial and loud. Two rooms of sound, one floor.'),
    e(
      'e8',
      'velvet',
      'Closing Party',
      6,
      '21:00',
      'Showcase',
      'Melodic House',
      ['mira', 'sol'],
      'Season closer with back-to-back sets and a surprise guest.',
    ),
    e(
      'e9',
      'aurum',
      'Nina Arai Showcase',
      8,
      '22:00',
      'Showcase',
      'Deep House',
      ['nina'],
      'A rare extended set from Tokyo\'s Nina Arai.',
    ),
    e(
      'e10',
      'obsidian',
      'Year-End Transmission',
      11,
      '21:00',
      'DJ Set',
      'Techno',
      ['kaelo', 'mira', 'dusk'],
      'The big one. Three artists, one continuous night.',
    ),
  ];

  return Catalog(clubs: clubs, djs: djs, events: events);
}
