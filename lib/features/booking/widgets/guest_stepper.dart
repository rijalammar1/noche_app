import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/theme/app_theme.dart';
import 'package:nocturne/core/widgets/widgets.dart';
import 'package:nocturne/features/booking/booking_draft.dart';

/// Party size stepper, with a warning when no table can seat the group.
class GuestStepper extends StatelessWidget {
  const GuestStepper({
    super.key,
    required this.draft,
    required this.minCap,
    required this.maxCap,
  });
  final BookingDraft draft;
  final int minCap, maxCap;

  @override
  Widget build(BuildContext context) {
    final g = draft.guests;
    final tooBig = g > maxCap;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.line),
          ),
          child: Row(
            children: [
              _RoundButton(
                icon: AppIcons.minus,
                onTap: g > 1 ? () => draft.setGuests(g - 1) : null,
              ),
              Expanded(
                child: Center(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    transitionBuilder: (c, a) => ScaleTransition(
                      scale: a,
                      child: FadeTransition(opacity: a, child: c),
                    ),
                    child: Text(
                      '$g',
                      key: ValueKey(g),
                      style: AppText.display(48),
                    ),
                  ),
                ),
              ),
              _RoundButton(
                icon: AppIcons.plus,
                onTap: g < 12 ? () => draft.setGuests(g + 1) : null,
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Row(
            key: ValueKey(tooBig),
            children: [
              Icon(
                tooBig ? AppIcons.warning : AppIcons.info,
                size: 16,
                color: tooBig ? AppColors.amber : AppColors.textDim,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  tooBig
                      ? 'No table here seats $g. Reduce the group or make more than one reservation.'
                      : 'Tables here seat $minCap–$maxCap guests.',
                  style: AppText.body(
                    size: 12.5,
                    color: tooBig ? AppColors.amber : AppColors.textDim,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => PressScale(
    onTap: onTap == null
        ? null
        : () {
            HapticFeedback.lightImpact();
            onTap!();
          },
    child: AnimatedOpacity(
      opacity: onTap == null ? 0.35 : 1,
      duration: const Duration(milliseconds: 150),
      child: Container(
        width: 52,
        height: 52,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.surfaceHigh,
        ),
        child: Icon(icon, size: 22),
      ),
    ),
  );
}
