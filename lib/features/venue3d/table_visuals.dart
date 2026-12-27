import 'package:flutter/painting.dart';
import 'package:noche/core/theme/app_theme.dart';
import 'package:noche/data/models/venue_table.dart';
import 'package:noche/features/venue3d/math3d.dart';

Color stateColor(TableState s) => switch (s) {
  TableState.available => AppColors.text,
  TableState.unfit => const Color(0xFF5E6B67),
  TableState.held => AppColors.amber,
  TableState.reserved => AppColors.danger,
  TableState.yours => AppColors.accent,
  TableState.selected => AppColors.accent,
};

/// Table-top colour in the 3D scene.
Rgb stateRgb(TableState s) => switch (s) {
  TableState.available => const Rgb(205, 222, 214),
  TableState.unfit => const Rgb(70, 82, 78),
  TableState.held => const Rgb(210, 146, 54),
  TableState.reserved => const Rgb(128, 52, 60),
  TableState.yours => const Rgb(22, 150, 80),
  TableState.selected => const Rgb(22, 227, 101),
};
