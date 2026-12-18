import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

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

/// Three voices, one job each:
/// - display: Big Shoulders Display, condensed poster headlines and numerals
/// - body:    Instrument Sans, readable UI copy
/// - label:   DM Mono, tracked uppercase metadata (ticket / set-time feel)
abstract final class AppText {
  static TextStyle display(double size, {Color color = AppColors.text}) =>
      GoogleFonts.bigShouldersDisplay(
        fontSize:
            size * 1.2, // condensed faces need more size for the same presence
        fontWeight: FontWeight.w800,
        height: 0.95,
        letterSpacing: -0.2,
        color: color,
      );

  static TextStyle body({
    double size = 14,
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.text,
    double height = 1.4,
  }) => GoogleFonts.instrumentSans(
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
  );

  static TextStyle label({Color color = AppColors.textDim, double size = 11}) =>
      GoogleFonts.dmMono(
        fontSize: size,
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
      fontFamily: GoogleFonts.instrumentSans().fontFamily,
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
