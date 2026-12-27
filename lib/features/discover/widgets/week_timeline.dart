import 'package:material_ui/material_ui.dart';
import 'package:noche/core/theme/app_theme.dart';
import 'package:noche/core/utils/format.dart';
import 'package:noche/core/utils/transitions.dart';
import 'package:noche/core/widgets/app_image.dart';
import 'package:noche/core/widgets/buttons.dart';
import 'package:noche/core/widgets/motion.dart';
import 'package:noche/data/models/catalog.dart';
import 'package:noche/data/models/event.dart';
import 'package:noche/features/events/event_detail_page.dart';

/// Events as a vertical timeline: date on the left, a rail with a node per
/// night, and a poster tile on the right. Tonight's node glows.
class WeekTimeline extends StatelessWidget {
  const WeekTimeline({super.key, required this.events, required this.catalog});
  final List<EventItem> events;
  final Catalog catalog;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < events.length; i++)
        Reveal(
          index: i,
          child: _Entry(
            event: events[i],
            catalog: catalog,
            last: i == events.length - 1,
          ),
        ),
    ],
  );
}

class _Entry extends StatelessWidget {
  const _Entry({
    required this.event,
    required this.catalog,
    required this.last,
  });
  final EventItem event;
  final Catalog catalog;
  final bool last;

  bool get _today => sameDay(event.date, DateTime.now());

  @override
  Widget build(BuildContext context) {
    final club = catalog.club(event.clubId);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 48,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _today ? 'TODAY' : dayName(event.date).toUpperCase(),
                  style: AppText.label(
                    color: _today ? AppColors.accent : AppColors.textDim,
                  ),
                ),
                Text('${event.date.day}', style: AppText.display(30)),
              ],
            ),
          ),
          SizedBox(
            width: 30,
            child: Column(
              children: [
                const SizedBox(height: 6),
                _Node(active: _today),
                if (!last)
                  Expanded(child: Container(width: 1, color: AppColors.line)),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : 26),
              child: PressScale(
                scale: 0.98,
                onTap: () => Navigator.of(context).push(
                  fadeSlideRoute(
                    EventDetailPage(event: event, catalog: catalog),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      child: SizedBox(
                        width: 72,
                        height: 72,
                        child: AppImage(
                          url: event.imageUrl ?? club.imageUrl,
                          color: AppColors.accent,
                          seed: event.id.length * 13,
                          scrim: false,
                          cacheWidth: 220,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            event.genre.toUpperCase(),
                            style: AppText.label(color: AppColors.accent),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            event.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.body(
                              size: 17,
                              weight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${club.name} · ${catalog.djNames(event)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.body(color: AppColors.textDim),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Node extends StatelessWidget {
  const _Node({required this.active});
  final bool active;

  @override
  Widget build(BuildContext context) => Container(
    width: 11,
    height: 11,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: active ? AppColors.accent : AppColors.bg,
      border: Border.all(
        color: active ? AppColors.accent : AppColors.textDim.o(0.6),
        width: 1.5,
      ),
      boxShadow: active
          ? [BoxShadow(color: AppColors.accent.o(0.6), blurRadius: 10)]
          : const [],
    ),
  );
}
