import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/theme/app_theme.dart';
import 'package:nocturne/core/utils/format.dart';
import 'package:nocturne/core/widgets/widgets.dart';
import 'package:nocturne/data/models/venue.dart';
import 'package:nocturne/features/booking/booking_draft.dart';

/// How much of the table's minimum spend the pre-order already covers.
class MinSpendMeter extends StatelessWidget {
  const MinSpendMeter({super.key, required this.draft});
  final BookingDraft draft;

  @override
  Widget build(BuildContext context) {
    final t = draft.table;
    if (t == null) return const SizedBox.shrink();
    final pct = (draft.subtotal / t.minSpend).clamp(0.0, 1.0).toDouble();
    final color = pct >= 1 ? AppColors.mint : AppColors.gold;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Minimum spend ${money(t.minSpend)}',
                  style: AppText.body(size: 13, color: AppColors.textDim),
                ),
              ),
              Text(
                '${(pct * 100).round()}% covered',
                style: AppText.body(
                  size: 13,
                  weight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: pct),
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
              builder: (_, v, _) => LinearProgressIndicator(
                value: v,
                minHeight: 4,
                backgroundColor: AppColors.line,
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One menu line with an add button that turns into a quantity stepper.
class OrderItemRow extends StatelessWidget {
  const OrderItemRow({
    super.key,
    required this.item,
    required this.qty,
    required this.onAdd,
    required this.onRemove,
  });
  final MenuItem item;
  final int qty;
  final VoidCallback onAdd, onRemove;

  @override
  Widget build(BuildContext context) => HairlineRow(
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.name,
                style: AppText.body(size: 15.5, weight: FontWeight.w600),
              ),
              const SizedBox(height: 3),
              Text(
                item.description,
                style: AppText.body(size: 12.5, color: AppColors.textDim),
              ),
              const SizedBox(height: 6),
              Text(
                money(item.price),
                style: AppText.body(
                  size: 13,
                  weight: FontWeight.w600,
                  color: AppColors.gold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: qty == 0
              ? PressScale(
                  key: const ValueKey('add'),
                  onTap: onAdd,
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.o(0.25)),
                    ),
                    child: const Icon(Icons.add_rounded, size: 20),
                  ),
                )
              : Container(
                  key: const ValueKey('qty'),
                  decoration: BoxDecoration(
                    color: AppColors.accent.o(0.14),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.accent),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: onRemove,
                        icon: const Icon(Icons.remove_rounded, size: 18),
                      ),
                      SizedBox(
                        width: 18,
                        child: Text(
                          '$qty',
                          textAlign: TextAlign.center,
                          style: AppText.body(
                            size: 15,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: onAdd,
                        icon: const Icon(Icons.add_rounded, size: 18),
                      ),
                    ],
                  ),
                ),
        ),
      ],
    ),
  );
}
