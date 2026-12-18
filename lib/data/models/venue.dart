import 'dart:math' as math;
import 'package:flutter/painting.dart' show Color;
import 'package:nocturne/data/models/venue_table.dart';

class MenuItem {
  const MenuItem(
      {required this.id, required this.name, required this.description, required this.category, required this.price, this.isFood = false});
  final String id, name, description, category;
  final int price;
  final bool isFood;
}

class Package {
  const Package({required this.id, required this.name, required this.description, required this.price, required this.includes});
  final String id, name, description;
  final int price;
  final List<String> includes;
}

enum PromoRule { any, earlySeating, weekdays }

class Promotion {
  const Promotion(
      {required this.id, required this.title, required this.description, required this.percentOff, this.rule = PromoRule.any});
  final String id, title, description;
  final int percentOff;
  final PromoRule rule;

  bool isEligible(DateTime date, String time) {
    switch (rule) {
      case PromoRule.any:
        return true;
      case PromoRule.earlySeating:
        return int.parse(time.split(':')[0]) <= 22 && int.parse(time.split(':')[0]) >= 18;
      case PromoRule.weekdays:
        return date.weekday <= 4;
    }
  }

  String get ruleLabel => switch (rule) {
        PromoRule.any => 'Any night',
        PromoRule.earlySeating => 'Seated by 22:00',
        PromoRule.weekdays => 'Mon – Thu',
      };
}

class Club {
  const Club({
    required this.id,
    required this.name,
    required this.tagline,
    required this.area,
    required this.city,
    required this.genre,
    required this.about,
    required this.hours,
    required this.dressCode,
    required this.rating,
    required this.accent,
    required this.seed,
    required this.tables,
    required this.menu,
    required this.packages,
    required this.promotions,
    this.imageUrl,
  });
  final String? imageUrl;
  final String id, name, tagline, area, city, genre, about, hours, dressCode;
  final double rating;
  final Color accent;
  final int seed;
  final List<VenueTable> tables;
  final List<MenuItem> menu;
  final List<Package> packages;
  final List<Promotion> promotions;

  static const categories = ['Packages', 'Bottles', 'Cocktails', 'Food'];

  /// Menu + packages as one orderable list.
  List<MenuItem> get orderables => [
        ...packages.map((p) => MenuItem(
            id: p.id, name: p.name, description: p.includes.join(' · '), category: 'Packages', price: p.price)),
        ...menu,
      ];

  int get fromSpend => tables.map((t) => t.minSpend).reduce(math.min);
}
