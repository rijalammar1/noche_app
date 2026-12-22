import 'package:flutter/painting.dart' show Color;
import 'package:nocturne/core/media/unsplash.dart';
import 'package:nocturne/data/mock/floor_plan.dart';
import 'package:nocturne/data/mock/lineup_data.dart';
import 'package:nocturne/data/mock/menu_data.dart';
import 'package:nocturne/data/models/catalog.dart';
import 'package:nocturne/data/models/venue.dart';

Catalog buildCatalog() => Catalog(
  clubs: [
    Club(
      id: 'obsidian',
      name: 'Obsidian',
      tagline: 'Techno in a black-glass room.',
      area: 'SCBD',
      city: 'Jakarta',
      genre: 'Techno · House',
      about: 'A 600-capacity room built around a single sound system and a wall-sized LED canvas. Doors open late, the floor fills early, and the booths overlook everything.',
      hours: '21:00 – 04:00',
      dressCode: 'Smart black',
      rating: 4.8,
      accent: const Color(0xFF7C5CFF),
      seed: 11,
      tables: buildTables(1.0),
      menu: buildMenu('Obsidian Negroni', 1.0),
      packages: buildPackages(1.0),
      promotions: promotions,
      imageUrl: Unsplash.pick(0, width: 1000),
    ),
    Club(
      id: 'velvet',
      name: 'Velvet Hour',
      tagline: 'Deep house after sunset.',
      area: 'Seminyak',
      city: 'Bali',
      genre: 'Deep House · Afro',
      about: 'Warm light, low ceilings and long sets. Velvet Hour is built for people who stay until the last record.',
      hours: '20:00 – 03:00',
      dressCode: 'Resort chic',
      rating: 4.6,
      accent: const Color(0xFFFF6B4A),
      seed: 23,
      tables: buildTables(0.85),
      menu: buildMenu('Velvet Sour', 0.9),
      packages: buildPackages(0.9),
      promotions: promotions,
      imageUrl: Unsplash.pick(1, width: 1000),
    ),
    Club(
      id: 'aurum',
      name: 'Aurum',
      tagline: 'R&B, hip-hop, gold light.',
      area: 'Kemang',
      city: 'Jakarta',
      genre: 'R&B · Hip-Hop',
      about: 'A members-style lounge with a proper dance floor. Live vocalists on weekends, bottle service all week.',
      hours: '21:00 – 03:00',
      dressCode: 'Elegant',
      rating: 4.7,
      accent: const Color(0xFFD8B26E),
      seed: 37,
      tables: buildTables(1.1),
      menu: buildMenu('Aurum Old Fashioned', 1.1),
      packages: buildPackages(1.1),
      promotions: promotions,
      imageUrl: Unsplash.pick(2, width: 1000),
    ),
  ],
  djs: buildDjs(),
  events: buildEvents(),
);
