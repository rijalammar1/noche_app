import 'package:material_ui/material_ui.dart';
import 'package:noche/core/theme/app_theme.dart';
import 'package:noche/core/widgets/buttons.dart';

/// Large tappable card: a [poster] filling the top and a [footer] row below.
/// Shared by the venue and event carousels so both read as one family.
class PosterCard extends StatelessWidget {
  const PosterCard({
    super.key,
    required this.poster,
    required this.footer,
    required this.onTap,
  });
  final Widget poster, footer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 6),
    child: PressScale(
      scale: 0.98,
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          color: AppColors.surface,
          child: Column(
            children: [
              Expanded(child: poster),
              Padding(padding: const EdgeInsets.all(18), child: footer),
            ],
          ),
        ),
      ),
    ),
  );
}
