import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:material_ui/material_ui.dart';

/// One place to choose every icon: thin Phosphor lines, filled when active.
abstract final class AppIcons {
  // Actions
  static const back = PhosphorIconsLight.caretLeft;
  static const chevronRight = PhosphorIconsLight.caretRight;
  static const close = PhosphorIconsLight.x;
  static const plus = PhosphorIconsLight.plus;
  static const minus = PhosphorIconsLight.minus;
  static const check = PhosphorIconsBold.check;
  static const checkCircle = PhosphorIconsFill.checkCircle;
  static const circle = PhosphorIconsLight.circle;
  static const star = PhosphorIconsFill.star;
  static const ticket = PhosphorIconsLight.ticket;
  static const person = PhosphorIconsLight.user;
  static const info = PhosphorIconsLight.info;
  static const warning = PhosphorIconsFill.warning;
  static const eye = PhosphorIconsLight.eye;
  static const pin = PhosphorIconsLight.mapPin;

  // Bottom navigation (outline, filled when selected)
  static const discover = PhosphorIconsLight.compass;
  static const discoverActive = PhosphorIconsFill.compass;
  static const events = PhosphorIconsLight.calendarBlank;
  static const eventsActive = PhosphorIconsFill.calendarBlank;
  static const reservations = PhosphorIconsLight.ticket;
  static const reservationsActive = PhosphorIconsFill.ticket;

  // Table zones
  static const vip = PhosphorIconsLight.crown;
  static const stage = PhosphorIconsLight.microphoneStage;
  static const floor = PhosphorIconsLight.usersThree;
  static const bar = PhosphorIconsLight.beerBottle;

  /// Pre-order categories (see Club.categories).
  static IconData category(String name) => switch (name) {
    'Packages' => PhosphorIconsLight.package,
    'Bottles' => PhosphorIconsLight.wine,
    'Cocktails' => PhosphorIconsLight.martini,
    _ => PhosphorIconsLight.forkKnife,
  };
}
