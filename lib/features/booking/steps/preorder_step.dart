import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/theme/app_theme.dart';
import 'package:nocturne/core/utils/format.dart';
import 'package:nocturne/core/widgets/widgets.dart';
import 'package:nocturne/data/models/venue.dart';
import 'package:nocturne/features/booking/booking_draft.dart';

class PreorderStep extends StatefulWidget {
  const PreorderStep({super.key, required this.draft});
  final BookingDraft draft;
  @override
  State<PreorderStep> createState() => _PreorderStepState();
}

class _PreorderStepState extends State<PreorderStep> {
  int _cat = 0;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.draft,
    builder: (context, _) {
      final d = widget.draft;
      final items = d.club.orderables
          .where((m) => m.category == Club.categories[_cat])
          .toList();
      return Column(
        children: [
          _MinSpendMeter(draft: d),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: Club.categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) => Pill(
                label: Club.categories[i],
                selected: _cat == i,
                onTap: () => setState(() => _cat = i),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                for (final m in items)
                  _ItemRow(
                    item: m,
                    qty: d.qty(m.id),
                    onAdd: () => d.add(m.id),
                    onRemove: () => d.remove(m.id),
                  ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child: Column(
                    children: [
                      if (d.hasDrinks)
                        _ServingPicker(
                          title: 'Drinks served',
                          start: d.time,
                          value: d.drinksServing,
                          onChanged: d.setDrinksServing,
                        ),
                      if (d.hasFood)
                        _ServingPicker(
                          title: 'Food served',
                          start: d.time,
                          value: d.foodServing,
                          onChanged: d.setFoodServing,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    },
  );
}

class _MinSpendMeter extends StatelessWidget {
  const _MinSpendMeter({required this.draft});
  final BookingDraft draft;
  @override
  Widget build(BuildContext context) {
    final t = draft.table;
    if (t == null) return const SizedBox.shrink();
    final pct = (draft.subtotal / t.minSpend).clamp(0.0, 1.0).toDouble();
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
                  color: pct >= 1 ? AppColors.mint : AppColors.gold,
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
                valueColor: AlwaysStoppedAnimation(
                  pct >= 1 ? AppColors.mint : AppColors.gold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({
    required this.item,
    required this.qty,
    required this.onAdd,
    required this.onRemove,
  });
  final MenuItem item;
  final int qty;
  final VoidCallback onAdd, onRemove;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 14),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: AppColors.line)),
    ),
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

class _ServingPicker extends StatelessWidget {
  const _ServingPicker({
    required this.title,
    required this.start,
    required this.value,
    required this.onChanged,
  });
  final String title, start;
  final ServingTime value;
  final ValueChanged<ServingTime> onChanged;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title.toUpperCase(), style: AppText.label()),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final s in ServingTime.values)
              Pill(
                label: s.label,
                sub: s.clock(start),
                selected: value == s,
                onTap: () => onChanged(s),
              ),
          ],
        ),
      ],
    ),
  );
}
