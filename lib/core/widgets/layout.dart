import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/theme/app_theme.dart';
import 'package:nocturne/core/widgets/buttons.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.action,
    this.onAction,
  });
  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      Expanded(child: Text(title, style: AppText.display(30))),
      if (action != null)
        GestureDetector(
          onTap: onAction,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              action!.toUpperCase(),
              style: AppText.label(color: AppColors.accent, size: 10.5),
            ),
          ),
        ),
    ],
  );
}

/// Sticky bottom bar: summary on the left, one clear action on the right.
class BottomCta extends StatelessWidget {
  const BottomCta({
    super.key,
    required this.title,
    required this.subtitle,
    required this.label,
    required this.onPressed,
    this.loading = false,
  });
  final String title;
  final String subtitle;
  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      color: AppColors.bg,
      border: Border(top: BorderSide(color: AppColors.line)),
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        child: Row(
          children: [
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Column(
                  key: ValueKey('$title|$subtitle'),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: AppText.body(size: 15, weight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppText.body(size: 12.5, color: AppColors.textDim),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            PrimaryButton(label: label, onPressed: onPressed, loading: loading),
          ],
        ),
      ),
    ),
  );
}
