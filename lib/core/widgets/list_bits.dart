import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/theme/app_theme.dart';

/// A row separated from the next one by a hairline.
class HairlineRow extends StatelessWidget {
  const HairlineRow({super.key, required this.child, this.vertical = 14});
  final Widget child;
  final double vertical;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(vertical: vertical),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: AppColors.line)),
    ),
    child: child,
  );
}

/// Text tabs with an animated accent underline.
class UnderlineTabs extends StatelessWidget {
  const UnderlineTabs({
    super.key,
    required this.labels,
    required this.index,
    required this.onChanged,
  });
  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (var i = 0; i < labels.length; i++)
        Padding(
          padding: const EdgeInsets.only(right: 22),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onChanged(i),
            child: Column(
              children: [
                Text(
                  labels[i],
                  style: AppText.body(
                    size: 15,
                    weight: FontWeight.w600,
                    color: index == i ? AppColors.text : AppColors.textDim,
                  ),
                ),
                const SizedBox(height: 6),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: index == i ? 20 : 0,
                  height: 2,
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ),
          ),
        ),
    ],
  );
}
