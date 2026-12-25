import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/app_scope.dart';
import 'package:nocturne/core/theme/app_theme.dart';
import 'package:nocturne/core/utils/format.dart';
import 'package:nocturne/core/widgets/widgets.dart';
import 'package:nocturne/data/models/booking.dart';

class ConfirmationPage extends StatefulWidget {
  const ConfirmationPage({super.key, required this.booking});
  final Booking booking;
  @override
  State<ConfirmationPage> createState() => _ConfirmationPageState();
}

class _ConfirmationPageState extends State<ConfirmationPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  )..forward();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _done(BuildContext context, {int tab = 0}) {
    AppScope.of(context).tab.value = tab;
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.booking;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _done(context);
      },
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const Spacer(),
                AnimatedBuilder(
                  animation: _c,
                  builder: (_, _) => SizedBox(
                    width: 96,
                    height: 96,
                    child: CustomPaint(painter: _CheckPainter(_c.value)),
                  ),
                ),
                const SizedBox(height: 28),
                Reveal(
                  index: 3,
                  child: Text(
                    'You\'re on the list.',
                    style: AppText.display(38),
                  ),
                ),
                const SizedBox(height: 8),
                Reveal(
                  index: 4,
                  child: Text(
                    '${b.clubName} · ${dateLabel(b.date)} · ${b.time}',
                    style: AppText.body(color: AppColors.textDim),
                  ),
                ),
                const SizedBox(height: 32),
                Reveal(
                  index: 5,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 22),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.gold.o(0.45)),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'RESERVATION CODE',
                          style: AppText.label(size: 10),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          b.code,
                          style: AppText.display(
                            40,
                            color: AppColors.gold,
                          ).copyWith(letterSpacing: 4),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '${b.name} · ${b.tableTitle} · ${b.guests} guests',
                          style: AppText.body(size: 14),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                Reveal(
                  index: 6,
                  child: PrimaryButton(
                    label: 'View my reservations',
                    expand: true,
                    onPressed: () => _done(context, tab: 2),
                  ),
                ),
                const SizedBox(height: 10),
                Reveal(
                  index: 7,
                  child: SecondaryButton(
                    label: 'Back to discover',
                    expand: true,
                    onPressed: () => _done(context),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  _CheckPainter(this.t);
  final double t;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final glow = Paint()
      ..shader = RadialGradient(
        colors: [AppColors.mint.o(0.18 * t), AppColors.mint.o(0)],
      ).createShader(rect.inflate(30));
    canvas.drawCircle(rect.center, size.width * 0.8, glow);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = AppColors.mint;
    final ring = (t / 0.6).clamp(0.0, 1.0).toDouble();
    canvas.drawArc(
      rect.deflate(3),
      -math.pi / 2,
      2 * math.pi * Curves.easeOutCubic.transform(ring),
      false,
      stroke,
    );
    if (t > 0.5) {
      final p = Curves.easeOut.transform(
        ((t - 0.5) / 0.5).clamp(0.0, 1.0).toDouble(),
      );
      final path = Path()
        ..moveTo(size.width * 0.3, size.height * 0.52)
        ..lineTo(size.width * 0.45, size.height * 0.66)
        ..lineTo(size.width * 0.72, size.height * 0.36);
      for (final m in path.computeMetrics()) {
        canvas.drawPath(m.extractPath(0, m.length * p), stroke);
      }
    }
  }

  @override
  bool shouldRepaint(_CheckPainter old) => old.t != t;
}
