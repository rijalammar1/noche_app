import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/theme/app_theme.dart';
import 'package:nocturne/core/widgets/app_image.dart';
import 'package:nocturne/core/widgets/poster_hero.dart';
import 'package:nocturne/core/widgets/widgets.dart';
import 'package:nocturne/data/models/venue.dart';

/// Collapsing poster header with the club name.
class ClubSliverHeader extends StatelessWidget {
  const ClubSliverHeader({super.key, required this.club});
  final Club club;

  @override
  Widget build(BuildContext context) => SliverAppBar(
    pinned: true,
    expandedHeight: 360,
    backgroundColor: AppColors.bg,
    automaticallyImplyLeading: false,
    leading: Padding(
      padding: const EdgeInsets.all(8),
      child: RoundIconButton(
        icon: AppIcons.back,
        onTap: () => Navigator.of(context).pop(),
      ),
    ),
    flexibleSpace: FlexibleSpaceBar(
      collapseMode: CollapseMode.parallax,
      background: Stack(
        fit: StackFit.expand,
        children: [
          // Same tag + same AppImage settings as the venue card, so the
          // shared-element flight reuses the cached image.
          PosterHero(
            tag: 'club-${club.id}',
            child: AppImage(
              url: club.imageUrl,
              color: club.accent,
              seed: club.seed,
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  club.genre.toUpperCase(),
                  style: AppText.label(color: AppColors.text),
                ),
                const SizedBox(height: 6),
                Text(
                  club.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.display(56),
                ),
                Text(
                  club.tagline,
                  style: AppText.body(color: AppColors.textDim),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// Opening hours, dress code and rating on one line.
class ClubFacts extends StatelessWidget {
  const ClubFacts({super.key, required this.club});
  final Club club;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      _Fact('OPEN', club.hours),
      _Fact('DRESS', club.dressCode),
      _Fact('RATING', club.rating.toStringAsFixed(1)),
    ],
  );
}

class _Fact extends StatelessWidget {
  const _Fact(this.k, this.v);
  final String k, v;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(k, style: AppText.label(size: 9.5)),
        const SizedBox(height: 4),
        Text(v, style: AppText.body(size: 13.5, weight: FontWeight.w600)),
      ],
    ),
  );
}
