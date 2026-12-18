import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/app_scope.dart';
import 'package:nocturne/core/theme/app_theme.dart';
import 'package:nocturne/core/utils/format.dart';
import 'package:nocturne/core/utils/transitions.dart';
import 'package:nocturne/core/widgets/dj_avatar.dart';
import 'package:nocturne/core/widgets/app_image.dart';
import 'package:nocturne/core/widgets/widgets.dart';
import 'package:nocturne/data/models/catalog.dart';
import 'package:nocturne/data/models/event.dart';
import 'package:nocturne/data/models/venue.dart';
import 'package:nocturne/features/booking/booking_flow_page.dart';
import 'package:nocturne/features/club/club_detail_page.dart';
import 'package:nocturne/features/discover/dj_sheet.dart';
import 'package:nocturne/features/events/event_detail_page.dart';
import 'package:nocturne/features/events/event_row.dart';
import 'package:nocturne/core/widgets/outlined_numeral.dart';

class DiscoverPage extends StatefulWidget {
  const DiscoverPage({super.key});
  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  final _scroll = ScrollController();
  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Catalog>(
    future: AppScope.of(context).catalog.load,
    builder: (context, snap) => AnimatedSwitcher(
      duration: const Duration(milliseconds: 450),
      child: snap.hasData
          ? _Content(
              key: const ValueKey('content'),
              catalog: snap.data!,
              scroll: _scroll,
            )
          : const _DiscoverSkeleton(key: ValueKey('skeleton')),
    ),
  );
}

class _Content extends StatelessWidget {
  const _Content({super.key, required this.catalog, required this.scroll});
  final Catalog catalog;
  final ScrollController scroll;

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    final week = catalog.events.take(5).toList();
    return CustomScrollView(
      controller: scroll,
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: _Hero(
            event: catalog.heroEvent,
            catalog: catalog,
            scroll: scroll,
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 36, 20, 4),
            child: SectionHeader(
              title: 'This week',
              action: 'All events',
              onAction: () => deps.tab.value = 1,
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                for (var i = 0; i < week.length; i++)
                  Reveal(
                    index: i,
                    child: EventRow(event: week[i], catalog: catalog),
                  ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 40, 20, 16),
            child: SectionHeader(title: 'Behind the decks'),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 118,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: catalog.djs.length,
              separatorBuilder: (_, _) => const SizedBox(width: 18),
              itemBuilder: (context, i) {
                final dj = catalog.djs[i];
                return PressScale(
                  onTap: () => showDjSheet(context, dj, catalog),
                  child: SizedBox(
                    width: 80,
                    child: Column(
                      children: [
                        DjAvatar(dj: dj),
                        const SizedBox(height: 8),
                        Text(
                          dj.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.body(
                            size: 12.5,
                            weight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          dj.genre,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.body(
                            size: 10.5,
                            color: AppColors.textDim,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 40, 20, 16),
            child: SectionHeader(title: 'The rooms'),
          ),
        ),
        SliverToBoxAdapter(child: _VenueCarousel(catalog: catalog)),
        const SliverToBoxAdapter(child: SizedBox(height: kNavClearance)),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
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
                Text(event.title, style: AppText.display(58)),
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

class _VenueCarousel extends StatefulWidget {
  const _VenueCarousel({required this.catalog});
  final Catalog catalog;
  @override
  State<_VenueCarousel> createState() => _VenueCarouselState();
}

class _VenueCarouselState extends State<_VenueCarousel> {
  final _pc = PageController(viewportFraction: 0.84);
  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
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
          var page = i.toDouble();
          if (_pc.hasClients && _pc.position.haveDimensions)
            page = _pc.page ?? page;
          final d = (page - i).abs().clamp(0.0, 1.0).toDouble();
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
      onTap: () => Navigator.of(context)
          .push(fadeSlideRoute(ClubDetailPage(club: club, catalog: catalog))),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Container(
          color: AppColors.surface,
          child: Column(
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AppImage(
                      url: club.imageUrl,
                      color: club.accent,
                      seed: club.seed,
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

class _DiscoverSkeleton extends StatelessWidget {
  const _DiscoverSkeleton({super.key});
  @override
  Widget build(BuildContext context) => Shimmer(
    child: SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Bone(height: 540, radius: 0),
          const SizedBox(height: 32),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Bone(width: 160, height: 30),
                const SizedBox(height: 24),
                for (var i = 0; i < 2; i++)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 22),
                    child: Row(
                      children: [
                        Bone(width: 44, height: 44),
                        SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Bone(width: 150, height: 16),
                              SizedBox(height: 8),
                              Bone(height: 12),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                Row(
                  children: const [
                    Bone(width: 72, height: 72, radius: 36),
                    SizedBox(width: 18),
                    Bone(width: 72, height: 72, radius: 36),
                    SizedBox(width: 18),
                    Bone(width: 72, height: 72, radius: 36),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
