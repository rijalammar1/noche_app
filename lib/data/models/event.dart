import 'package:flutter/painting.dart' show Color;

class DjProfile {
  const DjProfile({required this.id, required this.name, required this.genre, required this.hometown, required this.bio, required this.color, this.imageUrl});
  final String? imageUrl;
  final String id, name, genre, hometown, bio;
  final Color color;
}

class EventItem {
  const EventItem({
    required this.id,
    required this.clubId,
    required this.title,
    required this.date,
    required this.doors,
    required this.type,
    required this.genre,
    required this.djIds,
    required this.description,
    this.imageUrl,
  });
  final String? imageUrl;
  final String id, clubId, title, doors, type, genre, description;
  final DateTime date;
  final List<String> djIds;
}
