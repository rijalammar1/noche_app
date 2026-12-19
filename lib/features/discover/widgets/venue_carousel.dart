import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/theme/app_theme.dart';
import 'package:nocturne/core/utils/format.dart';
import 'package:nocturne/core/utils/transitions.dart';
import 'package:nocturne/core/widgets/app_image.dart';
import 'package:nocturne/core/widgets/poster_hero.dart';
import 'package:nocturne/core/widgets/widgets.dart';
import 'package:nocturne/data/models/catalog.dart';
import 'package:nocturne/data/models/venue.dart';
import 'package:nocturne/features/club/club_detail_page.dart';

class VenueCarousel extends StatefulWidget {
  const VenueCarousel({super.key, required this.catalog});
  final Catalog catalog;

  @override
  State<VenueCarousel> createState() => _VenueCarouselState();
}

class _VenueCarouselState extends State<VenueCarousel> {
  final _pc = PageController(viewportFraction: 0.84);

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  /// Distance (0..1) of page [i] from the page currently centred.
  double _distance(int i) {
    var page = i.toDouble();
    if (_pc.hasClients && _pc.position.haveDimensions) {
      page = _pc.page ?? page;
    }
    return (page - i).abs().clamp(0.0, 1.0).toDouble();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 430,
    child: PageView.builder(
      controller: _pc,
      physics: const BouncingScrollPhysics(),
      itemCount: widget.catalog.clubs.length,
      itemBuilder: (context, i) => AnimatedBuilder(
        animation: _pc,
        builder: (_, child) {
          final d = _distance(i);
          return Transform.scale(
            scale: 1 - d * 0.07,
            child: Opacity(opacity: 1 - d * 0.35, child: child),
          );
        },
        child: _VenueCard(
          club: widget.catalog.clubs[i],
          catalog: widget.catalog,
        ),
      ),
    ),
  );
}

class _VenueCard extends StatelessWidget {
  const _VenueCard({required this.club, required this.catalog});
  final Club club;
  final Catalog catalog;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 6),
    child: PressScale(
      scale: 0.98,
      onTap: () =>
          Navigator.of(context)
              .push(fadeRoute(ClubDetailPage(club: club, catalog: catalog))),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          color: AppColors.surface,
          child: Column(
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    PosterHero(
                      tag: 'club-${club.id}',
                      child: AppImage(
                        url: club.imageUrl,
                        color: club.accent,
                        seed: club.seed,
                      ),
                    ),
                    Positioned(
                      left: 18,
                      right: 18,
                      bottom: 14,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            club.genre.toUpperCase(),
                            style: AppText.label(
                              size: 10,
                              color: AppColors.text,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(club.name, style: AppText.display(44)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${club.area}, ${club.city}',
                            style: AppText.body(weight: FontWeight.w600),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Tables from ${moneyCompact(club.fromSpend)}',
                            style: AppText.body(
                              size: 12.5,
                              color: AppColors.textDim,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.star_rounded,
                      size: 16,
                      color: AppColors.gold,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      club.rating.toStringAsFixed(1),
                      style: AppText.body(weight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
