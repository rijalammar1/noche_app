import 'package:flutter/painting.dart' show Color;
import 'package:nocturne/core/media/unsplash.dart';
import 'package:nocturne/core/utils/format.dart';
import 'package:nocturne/data/models/event.dart';

// (id, name, genre, hometown, colour, bio)
const _djRows = [
  (
    'kaelo',
    'Kaelo',
    'Techno',
    'Berlin',
    0xFF7C5CFF,
    'Driving, hypnotic techno with a taste for long builds. Resident at Obsidian since opening.',
  ),
  (
    'mira',
    'Mira Voss',
    'Melodic House',
    'Amsterdam',
    0xFFFF4D8D,
    'Melodic house and live-looped vocals. Known for closing sets that run past sunrise.',
  ),
  (
    'sol',
    'Sol Marín',
    'Afro House',
    'Lisbon',
    0xFFFF6B4A,
    'Percussive, sun-soaked sets rooted in Afro and Latin rhythms.',
  ),
  (
    'nina',
    'Nina Arai',
    'Deep House',
    'Tokyo',
    0xFF4DF0C0,
    'Crate-digging deep house with an ear for the unexpected edit.',
  ),
  (
    'dusk',
    'Dusk Theory',
    'Electronica',
    'London',
    0xFF58A6FF,
    'Hybrid live act: modular synths, drum machines and a lot of low end.',
  ),
  (
    'arjuna',
    'Arjuna',
    'R&B · Hip-Hop',
    'Jakarta',
    0xFFD8B26E,
    'Open-format selector blending R&B, hip-hop and Indonesian classics.',
  ),
];

List<DjProfile> buildDjs() => [
  for (final (i, (id, name, genre, town, color, bio)) in _djRows.indexed)
    DjProfile(
      id: id,
      name: name,
      genre: genre,
      hometown: town,
      color: Color(color),
      bio: bio,
      imageUrl: Unsplash.dj(i),
    ),
];

// (id, club, title, days from today, doors, type, genre, DJ ids, description)
const _eventRows = [
  (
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
  (
    'e2',
    'velvet',
    'Afterglow',
    0,
    '21:00',
    'Residency',
    'Deep House',
    ['sol', 'nina'],
    'Sol Marín and Nina Arai trade records from golden hour to last call.',
  ),
  (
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
  (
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
  (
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
  (
    'e6',
    'aurum',
    'Midnight Motown',
    4,
    '22:00',
    'DJ Set',
    'R&B',
    ['arjuna', 'nina'],
    'Soul, R&B and hip-hop classics from midnight onward.',
  ),
  (
    'e7',
    'obsidian',
    'Warehouse 01',
    5,
    '22:00',
    'DJ Set',
    'Techno',
    ['kaelo', 'dusk'],
    'Raw, industrial and loud. Two rooms of sound, one floor.',
  ),
  (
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
  (
    'e9',
    'aurum',
    'Nina Arai Showcase',
    8,
    '22:00',
    'Showcase',
    'Deep House',
    ['nina'],
    "A rare extended set from Tokyo's Nina Arai.",
  ),
  (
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

List<EventItem> buildEvents() {
  final today = dateOnly(DateTime.now());
  return [
    for (final (i, (id, club, title, day, doors, type, genre, djs, desc))
        in _eventRows.indexed)
      EventItem(
        id: id,
        clubId: club,
        title: title,
        date: today.add(Duration(days: day)),
        doors: doors,
        type: type,
        genre: genre,
        djIds: djs,
        description: desc,
        imageUrl: Unsplash.pick(i, width: 1000), // cycles the photo pool
      ),
  ];
}
