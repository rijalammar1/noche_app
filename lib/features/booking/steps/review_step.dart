import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/theme/app_theme.dart';
import 'package:nocturne/core/utils/format.dart';
import 'package:nocturne/core/widgets/widgets.dart';
import 'package:nocturne/features/booking/booking_draft.dart';

class ReviewStep extends StatelessWidget {
  const ReviewStep({super.key, required this.draft});
  final BookingDraft draft;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: draft,
    builder: (context, _) {
      final d = draft;
      final t = d.table!;
      final promos = d.club.promotions
          .where((p) => p.isEligible(d.date, d.time))
          .toList();
      return ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text(d.club.name, style: AppText.display(40)),
          const SizedBox(height: 4),
          Text(
            '${d.club.area}, ${d.club.city}',
            style: AppText.body(color: AppColors.textDim),
          ),
          const SizedBox(height: 20),
          _Row('Date', dateLabel(d.date)),
          _Row('Arrival', d.time),
          _Row('Guests', '${d.guests}'),
          _Row('Table', t.title),
          _Row('Minimum spend', money(t.minSpend)),
          if (d.lines.isNotEmpty) ...[
            const SizedBox(height: 28),
            Text('PRE-ORDER', style: AppText.label()),
            const SizedBox(height: 8),
            for (final l in d.lines)
              _Row('${l.qty} × ${l.name}', money(l.total)),
            if (d.hasDrinks)
              _Row(
                'Drinks served',
                '${d.drinksServing.label} · ${d.drinksServing.clock(d.time)}',
              ),
            if (d.hasFood)
              _Row(
                'Food served',
                '${d.foodServing.label} · ${d.foodServing.clock(d.time)}',
              ),
          ],
          if (promos.isNotEmpty && d.subtotal > 0) ...[
            const SizedBox(height: 28),
            Text('OFFERS', style: AppText.label()),
            const SizedBox(height: 10),
            for (final p in promos)
              PressScale(
                onTap: () => d.setPromo(d.promo?.id == p.id ? null : p),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: d.promo?.id == p.id
                          ? AppColors.accent
                          : AppColors.line,
                    ),
                    color: d.promo?.id == p.id
                        ? AppColors.accent.o(0.10)
                        : Colors.transparent,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.title,
                              style: AppText.body(weight: FontWeight.w600),
                            ),
                            Text(
                              p.description,
                              style: AppText.body(
                                size: 12.5,
                                color: AppColors.textDim,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        d.promo?.id == p.id
                            ? Icons.check_circle_rounded
                            : Icons.circle_outlined,
                        color: d.promo?.id == p.id
                            ? AppColors.accent
                            : AppColors.textDim,
                      ),
                    ],
                  ),
                ),
              ),
          ],
          const SizedBox(height: 24),
          Container(height: 1, color: AppColors.line),
          const SizedBox(height: 16),
          if (d.discount > 0) ...[
            _Row('Subtotal', money(d.subtotal)),
            _Row(
              d.promo!.title,
              '− ${money(d.discount)}',
              color: AppColors.accent,
            ),
          ],
          Row(
            children: [
              Expanded(
                child: Text(
                  'Estimated total',
                  style: AppText.body(size: 15, weight: FontWeight.w600),
                ),
              ),
              Text(
                money(d.total),
                style: AppText.display(30, color: AppColors.gold),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Nothing is charged now. Your minimum spend and pre-order are settled at the venue. Dress code: ${d.club.dressCode}. Free cancellation up to 4 hours before arrival.',
            style: AppText.body(
              size: 12.5,
              color: AppColors.textDim,
              height: 1.5,
            ),
          ),
        ],
      );
    },
  );
}

class _Row extends StatelessWidget {
  const _Row(this.k, this.v, {this.color = AppColors.text});
  final String k, v;
  final Color color;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            k,
            style: AppText.body(size: 14, color: AppColors.textDim),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            v,
            textAlign: TextAlign.right,
            style: AppText.body(
              size: 14,
              weight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
      ],
    ),
  );
}
