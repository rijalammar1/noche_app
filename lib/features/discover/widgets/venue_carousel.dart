import 'package:material_ui/material_ui.dart';
import 'package:noche/core/theme/app_theme.dart';
import 'package:noche/core/utils/format.dart';
import 'package:noche/core/utils/transitions.dart';
import 'package:noche/core/widgets/app_image.dart';
import 'package:noche/core/widgets/poster_card.dart';
import 'package:noche/core/widgets/poster_hero.dart';
import 'package:noche/core/widgets/snap_carousel.dart';
import 'package:noche/data/models/catalog.dart';
import 'package:noche/features/club/club_detail_page.dart';

class VenueCarousel extends StatelessWidget {
  const VenueCarousel({super.key, required this.catalog});
  final Catalog catalog;

  @override
  Widget build(BuildContext context) => SnapCarousel(
    height: 430,
    itemCount: catalog.clubs.length,
    itemBuilder: (context, i) {
      final club = catalog.clubs[i];
      return PosterCard(
        onTap: () =>
            Navigator.of(context)
                .push(fadeRoute(ClubDetailPage(club: club, catalog: catalog))),
        poster: Stack(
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
                    style: AppText.label(color: AppColors.text),
                  ),
                  const SizedBox(height: 6),
                  Text(club.name, style: AppText.display(44)),
                ],
              ),
            ),
          ],
        ),
        footer: Row(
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
                    style: AppText.body(size: 12.5, color: AppColors.textDim),
                  ),
                ],
              ),
            ),
            const Icon(AppIcons.star, size: 16, color: AppColors.accent),
            const SizedBox(width: 4),
            Text(
              club.rating.toStringAsFixed(1),
              style: AppText.body(weight: FontWeight.w600),
            ),
          ],
        ),
      );
    },
  );
}
