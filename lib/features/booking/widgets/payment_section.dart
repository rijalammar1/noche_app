import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/theme/app_theme.dart';
import 'package:nocturne/core/utils/format.dart';
import 'package:nocturne/core/widgets/widgets.dart';
import 'package:nocturne/features/booking/booking_draft.dart';

/// Who settles the bill: one person, or an even split between several.
class PaymentSection extends StatelessWidget {
  const PaymentSection({super.key, required this.draft});
  final BookingDraft draft;

  @override
  Widget build(BuildContext context) {
    final split = draft.splitWays > 1;
    final canSplit = draft.guests >= 2;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('PAYMENT', style: AppText.label()),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: Pill(
                label: 'I pay for all',
                selected: !split,
                onTap: () => draft.setSplitWays(1),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Opacity(
                opacity: canSplit ? 1 : 0.4,
                child: Pill(
                  label: 'Split the bill',
                  selected: split,
                  onTap: canSplit ? () => draft.setSplitWays(2) : () {},
                ),
              ),
            ),
          ],
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: !split
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Split between',
                              style: AppText.body(color: AppColors.textDim),
                            ),
                          ),
                          _Count(
                            value: draft.splitWays,
                            onMinus: draft.splitWays > 2
                                ? () => draft.setSplitWays(draft.splitWays - 1)
                                : null,
                            onPlus: draft.splitWays < draft.guests
                                ? () => draft.setSplitWays(draft.splitWays + 1)
                                : null,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'people',
                            style: AppText.body(color: AppColors.textDim),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      AnimatedNumber(
                        value: draft.perPerson,
                        format: (v) => 'Each pays about ${money(v)}',
                        style: AppText.display(26, color: AppColors.gold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Based on the higher of your pre-order and the table minimum spend.',
                        style: AppText.body(size: 12, color: AppColors.textDim),
                      ),
                    ],
                  ),
                ),
        ),
        const SizedBox(height: 10),
        Text(
          'Everyone settles their share at the venue.',
          style: AppText.body(size: 12, color: AppColors.textDim),
        ),
      ],
    );
  }
}

class _Count extends StatelessWidget {
  const _Count({
    required this.value,
    required this.onMinus,
    required this.onPlus,
  });
  final int value;
  final VoidCallback? onMinus, onPlus;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      IconButton(
        visualDensity: VisualDensity.compact,
        onPressed: onMinus,
        icon: const Icon(AppIcons.minus, size: 18),
      ),
      SizedBox(
        width: 28,
        child: Text(
          '$value',
          textAlign: TextAlign.center,
          style: AppText.body(size: 16, weight: FontWeight.w700),
        ),
      ),
      IconButton(
        visualDensity: VisualDensity.compact,
        onPressed: onPlus,
        icon: const Icon(AppIcons.plus, size: 18),
      ),
    ],
  );
}
