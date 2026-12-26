import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/theme/app_theme.dart';
import 'package:nocturne/core/widgets/widgets.dart';
import 'package:nocturne/data/models/venue.dart';
import 'package:nocturne/features/booking/booking_draft.dart';
import 'package:nocturne/features/booking/widgets/order_widgets.dart';
import 'package:nocturne/features/booking/widgets/serving_picker.dart';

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
          MinSpendMeter(draft: d),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: Club.categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) => Pill(
                label: Club.categories[i],
                icon: AppIcons.category(Club.categories[i]),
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
                  OrderItemRow(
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
                        ServingPicker(
                          title: 'Serve drinks at',
                          arrival: d.time,
                          value: d.drinksAt,
                          onChanged: d.setDrinksAt,
                        ),
                      if (d.hasFood)
                        ServingPicker(
                          title: 'Serve food at',
                          arrival: d.time,
                          value: d.foodAt,
                          onChanged: d.setFoodAt,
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
