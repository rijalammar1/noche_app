import 'package:flutter/painting.dart';
import 'package:nocturne/core/theme/app_theme.dart';
import 'package:nocturne/data/models/venue_table.dart';
import 'package:nocturne/features/venue3d/math3d.dart';

Color stateColor(TableState s) => switch (s) {
      TableState.available => AppColors.mint,
      TableState.unfit => const Color(0xFF6E6B78),
      TableState.held => AppColors.amber,
      TableState.reserved => AppColors.danger,
      TableState.yours => AppColors.gold,
      TableState.selected => AppColors.accent,
    };

/// Table-top colour in the 3D scene.
Rgb stateRgb(TableState s) => switch (s) {
      TableState.available => const Rgb(52, 160, 134),
      TableState.unfit => const Rgb(76, 74, 88),
      TableState.held => const Rgb(210, 146, 54),
      TableState.reserved => const Rgb(128, 52, 60),
      TableState.yours => const Rgb(210, 170, 98),
      TableState.selected => const Rgb(255, 77, 141),
    };
