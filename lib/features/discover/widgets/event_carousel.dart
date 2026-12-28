import 'package:material_ui/material_ui.dart';
import 'package:noche/core/theme/app_theme.dart';
import 'package:noche/core/utils/format.dart';
import 'package:noche/core/utils/transitions.dart';
import 'package:noche/core/widgets/app_image.dart';
import 'package:noche/core/widgets/poster_card.dart';
import 'package:noche/core/widgets/snap_carousel.dart';
import 'package:noche/data/models/catalog.dart';
import 'package:noche/data/models/event.dart';
import 'package:noche/data/models/venue.dart';
import 'package:noche/features/events/event_detail_page.dart';

/// "This week" as large poster cards, in the same family as the venue carousel.
class EventCarousel extends StatelessWidget {
  const EventCarousel({super.key, required this.events, required this.catalog});
  final List<EventItem> events;
  final Catalog catalog;

  @override
  Widget build(BuildContext context) => SnapCarousel(
    height: 400,
    itemCount: events.length,
    itemBuilder: (context, i) {
      final event = events[i];
      final club = catalog.club(event.clubId);
      return PosterCard(
        onTap: () => Navigator.of(
          context,
        ).push(fadeSlideRoute(EventDetailPage(event: event, catalog: catalog))),
        poster: _Poster(event: event, club: club),
        footer: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(club.name, style: AppText.body(weight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(
                    catalog.djNames(event),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(size: 12.5, color: AppColors.textDim),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('DOORS', style: AppText.label()),
                Text(event.doors, style: AppText.body(weight: FontWeight.w700)),
              ],
            ),
          ],
        ),
      );
    },
  );
}

class _Poster extends StatelessWidget {
  const _Poster({required this.event, required this.club});
  final EventItem event;
  final Club club;

  /// TONIGHT / TOMORROW, otherwise the weekday.
  String get _when {
    final diff = dateOnly(event.date)
        .difference(dateOnly(DateTime.now()))
        .inDays;
    return switch (diff) {
      0 => 'TONIGHT',
      1 => 'TOMORROW',
      _ => dayName(event.date).toUpperCase(),
    };
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      AppImage(
        url: event.imageUrl ?? club.imageUrl,
        color: club.accent,
        seed: club.seed,
      ),
      Positioned(top: 14, left: 14, child: _DateBadge(date: event.date)),
      Positioned(
        top: 18,
        right: 16,
        child: Text(_when, style: AppText.label(color: AppColors.text)),
      ),
      Positioned(
        left: 18,
        right: 18,
        bottom: 14,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              event.genre.toUpperCase(),
              style: AppText.label(color: AppColors.text),
            ),
            const SizedBox(height: 6),
            Text(
              event.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppText.display(34),
            ),
          ],
        ),
      ),
    ],
  );
}

class _DateBadge extends StatelessWidget {
  const _DateBadge({required this.date});
  final DateTime date;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: AppColors.bg.o(0.7),
      borderRadius: BorderRadius.circular(AppRadius.sm),
      border: Border.all(color: AppColors.line),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('${date.day}', style: AppText.display(26)),
        Text(monthName(date).toUpperCase(), style: AppText.label()),
      ],
    ),
  );
}
