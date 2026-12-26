import 'package:material_ui/material_ui.dart';

export 'package:nocturne/core/theme/app_icons.dart';

abstract final class AppColors {
  static const bg = Color(0xFF0A090E);
  static const surface = Color(0xFF131219);
  static const surfaceHigh = Color(0xFF1B1A23);
  static const line = Color(0x1FFFFFFF);
  static const text = Color(0xFFF2EFE9);
  static const textDim = Color(0xFF9A96A3);
  static const accent = Color(0xFFFF4D8D); // neon rose: interaction + selection
  static const gold = Color(0xFFD8B26E); // premium: prices, "yours"
  static const mint = Color(0xFF4DF0C0); // availability
  static const amber = Color(0xFFFFB347); // held
  static const danger = Color(0xFFE5484D); // reserved / destructive
}

/// Tight corners + hairlines read like a printed club flyer, not a template.
abstract final class AppRadius {
  static const sm = 6.0;
  static const md = 10.0;
}

/// Bottom padding so scroll content clears the floating nav bar.
const double kNavClearance = 96;

extension ColorOpacity on Color {
  Color o(double opacity) => withAlpha((opacity.clamp(0.0, 1.0) * 255).round());
}

/// Three bundled voices, one job each (all variable fonts, weight via `wght`):
/// - display: Big Shoulders Display, condensed poster headlines and numerals
/// - body:    Instrument Sans, readable UI copy
/// - label:   DM Mono, tracked uppercase metadata
///
/// `body` and `label` snap any requested size to a short scale, so the whole
/// app uses only a handful of text sizes (body 12 / 13.5 / 15 / 17, label 11 / 12).
abstract final class AppText {
  static const _displayFamily = 'BigShoulders';
  static const _bodyFamily = 'InstrumentSans';
  static const _monoFamily = 'DMMono';

  static const _bodySteps = [12.0, 13.5, 15.0, 17.0];
  static const _labelSteps = [11.0, 12.0];

  /// Digits keep equal width, so prices, times and counters line up.
  static const _figures = [FontFeature.tabularFigures()];

  static double _snap(double v, List<double> steps) =>
      steps.reduce((a, b) => (v - a).abs() <= (v - b).abs() ? a : b);

  static TextStyle display(double size, {Color color = AppColors.text}) =>
      TextStyle(
        fontFamily: _displayFamily,
        fontSize:
            size * 1.2, // condensed faces need more size for the same presence
        fontVariations: const [FontVariation('wght', 800)],
        height: 0.95,
        letterSpacing: -0.2,
        color: color,
        fontFeatures: _figures,
      );

  static TextStyle body({
    double size = 14,
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.text,
    double height = 1.4,
  }) => TextStyle(
    fontFamily: _bodyFamily,
    fontSize: _snap(size, _bodySteps),
    fontVariations: [FontVariation('wght', weight.value.toDouble())],
    color: color,
    height: height,
    fontFeatures: _figures,
  );

  static TextStyle label({Color color = AppColors.textDim, double size = 11}) =>
      TextStyle(
        fontFamily: _monoFamily,
        fontSize: _snap(size, _labelSteps),
        fontWeight: FontWeight.w500,
        letterSpacing: 1.4,
        color: color,
      );
}

ThemeData buildTheme() {
  final base = ThemeData(brightness: Brightness.dark, useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.accent,
      secondary: AppColors.gold,
      surface: AppColors.surface,
      error: AppColors.danger,
    ),
    textTheme: base.textTheme.apply(
      fontFamily: 'InstrumentSans',
      bodyColor: AppColors.text,
      displayColor: AppColors.text,
    ),
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    dividerColor: AppColors.line,
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.surfaceHigh,
      contentTextStyle: AppText.body(size: 13.5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: Color(0x33FFFFFF),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
    ),
  );
}
