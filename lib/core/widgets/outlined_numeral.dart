import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Oversized outlined numeral used as a poster-style backdrop element.
class OutlinedNumeral extends StatelessWidget {
  const OutlinedNumeral(
    this.text, {
    super.key,
    this.size = 200,
    this.color = Colors.white24,
  });
  final String text;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: GoogleFonts.bigShouldersDisplay(
      fontSize: size,
      fontWeight: FontWeight.w800,
      height: 0.9,
      foreground: Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = color,
    ),
  );
}
