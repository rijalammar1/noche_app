import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/theme/app_theme.dart';
import 'package:nocturne/core/widgets/app_image.dart';
import 'package:nocturne/data/models/event.dart';
import 'package:nocturne/data/models/venue.dart';

/// "What's on that night" card shown under the date picker.
class EventNote extends StatelessWidget {
  const EventNote({
    super.key,
    required this.event,
    required this.club,
    required this.djNames,
  });
  final EventItem event;
  final Club club;
  final String djNames;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      border: Border.all(color: AppColors.line),
    ),
    child: Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: SizedBox(
            width: 56,
            height: 56,
            child: AppImage(
              url: event.imageUrl ?? club.imageUrl,
              color: club.accent,
              seed: club.seed,
              scrim: false,
              cacheWidth: 200,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ON THAT NIGHT',
                style: AppText.label(color: AppColors.accent),
              ),
              const SizedBox(height: 3),
              Text(
                event.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.body(size: 17, weight: FontWeight.w600),
              ),
              Text(
                djNames,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.body(color: AppColors.textDim),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
