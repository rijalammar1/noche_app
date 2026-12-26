import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/theme/app_theme.dart';
import 'package:nocturne/core/widgets/widgets.dart';

/// A labelled block of a form with an optional note on the right.
/// Blocks fade in one after another, ordered by [index].
class FormSection extends StatelessWidget {
  const FormSection({
    super.key,
    required this.label,
    required this.child,
    this.trailing,
    this.index = 0,
  });
  final String label;
  final Widget child;
  final String? trailing;
  final int index;

  @override
  Widget build(BuildContext context) => Reveal(
    index: index,
    child: Padding(
      padding: const EdgeInsets.only(bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(label, style: AppText.label())),
              if (trailing != null)
                Text(trailing!, style: AppText.label(color: AppColors.accent)),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    ),
  );
}
