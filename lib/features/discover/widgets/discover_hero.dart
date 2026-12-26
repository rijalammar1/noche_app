import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/theme/app_theme.dart';
import 'package:nocturne/core/utils/format.dart';
import 'package:nocturne/core/utils/transitions.dart';
import 'package:nocturne/core/widgets/app_image.dart';
import 'package:nocturne/core/widgets/outlined_numeral.dart';
import 'package:nocturne/core/widgets/widgets.dart';
import 'package:nocturne/data/models/catalog.dart';
import 'package:nocturne/data/models/event.dart';
import 'package:nocturne/features/booking/booking_flow_page.dart';
import 'package:nocturne/features/events/event_detail_page.dart';

class DiscoverHero extends StatelessWidget {
  const DiscoverHero({
    super.key,
    required this.event,
    required this.catalog,
    required this.scroll,
  });
  final EventItem event;
  final Catalog catalog;
  final ScrollController scroll;

  @override
  Widget build(BuildContext context) {
    final club = catalog.club(event.clubId);
    final names = event.djIds
        .map((id) => catalog.dj(id).name.toUpperCase())
        .toList();
    return SizedBox(
      height: 560,
      child: Stack(
        children: [
          Positioned(
            top: -240,
            left: 0,
            right: 0,
            bottom: 0,
            child: AnimatedBuilder(
              animation: scroll,
              builder: (_, child) {
                final off = scroll.hasClients
                    ? scroll.offset.clamp(0.0, 600.0).toDouble()
                    : 0.0;
                return Transform.translate(
                  offset: Offset(0, off * 0.4),
                  child: child,
                );
              },
              child: AppImage(
                url: event.imageUrl ?? club.imageUrl,
                color: club.accent,
                seed: club.seed,
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Row(
                children: [
                  Text(
                    'NOCTURNE',
                    style: AppText.label(
                      color: AppColors.text,
                      size: 12,
                    ).copyWith(letterSpacing: 5),
                  ),
                  const Spacer(),
                  Text(
                    dateLabel(event.date).toUpperCase(),
                    style: AppText.label(size: 10.5),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: -4,
            top: 64,
            child: IgnorePointer(
              child: OutlinedNumeral(
                '${event.date.day}',
                size: 200,
                color: Colors.white.o(0.28),
              ),
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 28,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.accent.o(0.8),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${relativeDay(event.date)} · DOORS ${event.doors} · ${event.genre}'
                          .toUpperCase(),
                      style: AppText.label(color: AppColors.text, size: 10.5),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  event.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.display(58),
                ),
                const SizedBox(height: 12),
                Text.rich(
                  TextSpan(
                    children: [
                      for (var i = 0; i < names.length; i++) ...[
                        if (i > 0)
                          TextSpan(
                            text: '  ×  ',
                            style: AppText.label(
                              color: AppColors.accent,
                              size: 12,
                            ),
                          ),
                        TextSpan(
                          text: names[i],
                          style: AppText.label(color: AppColors.text, size: 12),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Container(height: 1, color: AppColors.line),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            club.name,
                            style: AppText.body(
                              size: 15,
                              weight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${club.area}, ${club.city}'.toUpperCase(),
                            style: AppText.label(size: 10),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'FROM ${moneyCompact(club.fromSpend)}',
                      style: AppText.label(color: AppColors.gold, size: 11),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: PrimaryButton(
                        label: 'Reserve a table',
                        onPressed: () => openBooking(
                          context,
                          club,
                          catalog,
                          date: event.date,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SecondaryButton(
                      label: 'Details',
                      onPressed: () => Navigator.of(context).push(
                        fadeSlideRoute(
                          EventDetailPage(event: event, catalog: catalog),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
