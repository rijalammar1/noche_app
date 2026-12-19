import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/theme/app_theme.dart';
import 'package:nocturne/core/utils/format.dart';
import 'package:nocturne/core/widgets/app_image.dart';
import 'package:nocturne/core/widgets/poster_hero.dart';
import 'package:nocturne/core/widgets/widgets.dart';
import 'package:nocturne/data/models/catalog.dart';
import 'package:nocturne/data/models/venue.dart';
import 'package:nocturne/data/models/venue_table.dart';
import 'package:nocturne/features/booking/booking_flow_page.dart';
import 'package:nocturne/features/events/event_row.dart';

class ClubDetailPage extends StatefulWidget {
  const ClubDetailPage({super.key, required this.club, required this.catalog});
  final Club club;
  final Catalog catalog;
  @override
  State<ClubDetailPage> createState() => _ClubDetailPageState();
}

class _ClubDetailPageState extends State<ClubDetailPage> {
  int _tab = 0;
  static const _tabs = ['About', 'Menu', 'Packages', 'Offers'];

  Club get club => widget.club;

  @override
  Widget build(BuildContext context) => Scaffold(
    bottomNavigationBar: BottomCta(
      title: 'Reserve a table',
      subtitle: 'From ${moneyCompact(club.fromSpend)} minimum spend',
      label: 'Book now',
      onPressed: () => openBooking(context, club, widget.catalog),
    ),
    body: CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: 360,
          backgroundColor: AppColors.bg,
          automaticallyImplyLeading: false,
          leading: Padding(
            padding: const EdgeInsets.all(8),
            child: RoundIconButton(
              icon: Icons.arrow_back_ios_new_rounded,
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
                      Text(club.name, style: AppText.display(56)),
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
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Row(
              children: [
                _Fact('OPEN', club.hours),
                _Fact('DRESS', club.dressCode),
                _Fact('RATING', club.rating.toStringAsFixed(1)),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
            child: Row(
              children: [
                for (var i = 0; i < _tabs.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 22),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() => _tab = i),
                      child: Column(
                        children: [
                          Text(
                            _tabs[i],
                            style: AppText.body(
                              size: 15,
                              weight: FontWeight.w600,
                              color: _tab == i
                                  ? AppColors.text
                                  : AppColors.textDim,
                            ),
                          ),
                          const SizedBox(height: 6),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            width: _tab == i ? 20 : 0,
                            height: 2,
                            decoration: BoxDecoration(
                              color: AppColors.accent,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: Padding(
              key: ValueKey(_tab),
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
              child: switch (_tab) {
                0 => _about(),
                1 => _menu(),
                2 => _packages(),
                _ => _offers(),
              },
            ),
          ),
        ),
      ],
    ),
  );

  Widget _about() {
    final events = widget.catalog.eventsAt(club.id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          club.about,
          style: AppText.body(size: 15, color: AppColors.textDim, height: 1.55),
        ),
        const SizedBox(height: 28),
        Text('TABLES', style: AppText.label()),
        const SizedBox(height: 6),
        for (final z in TableZone.values) _zoneRow(z),
        if (events.isNotEmpty) ...[
          const SizedBox(height: 28),
          Text('UPCOMING', style: AppText.label()),
          for (final e in events.take(3))
            EventRow(event: e, catalog: widget.catalog),
        ],
      ],
    );
  }

  Widget _zoneRow(TableZone z) {
    final ts = club.tables.where((t) => t.zone == z).toList();
    if (ts.isEmpty) return const SizedBox.shrink();
    final from = ts.map((t) => t.minSpend).reduce((a, b) => a < b ? a : b);
    final cap = ts.map((t) => t.capacity).reduce((a, b) => a > b ? a : b);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              z.label,
              style: AppText.body(size: 15, weight: FontWeight.w600),
            ),
          ),
          Text(
            '${ts.length} tables · up to $cap · ${moneyCompact(from)}',
            style: AppText.body(size: 12.5, color: AppColors.textDim),
          ),
        ],
      ),
    );
  }

  Widget _menu() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final cat in Club.categories.skip(1)) ...[
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 4),
          child: Text(
            cat.toUpperCase(),
            style: AppText.label(color: AppColors.gold),
          ),
        ),
        for (final m in club.menu.where((m) => m.category == cat))
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        m.name,
                        style: AppText.body(size: 15, weight: FontWeight.w600),
                      ),
                      Text(
                        m.description,
                        style: AppText.body(
                          size: 12.5,
                          color: AppColors.textDim,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  money(m.price),
                  style: AppText.body(
                    size: 13.5,
                    weight: FontWeight.w600,
                    color: AppColors.gold,
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 12),
      ],
    ],
  );

  Widget _packages() => Column(
    children: [
      for (final p in club.packages)
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.gold.o(0.35)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(p.name, style: AppText.display(30))),
                  Text(
                    money(p.price),
                    style: AppText.body(
                      weight: FontWeight.w700,
                      color: AppColors.gold,
                    ),
                  ),
                ],
              ),
              Text(
                p.description,
                style: AppText.body(size: 13, color: AppColors.textDim),
              ),
              const SizedBox(height: 12),
              for (final i in p.includes)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: AppColors.mint,
                      ),
                      const SizedBox(width: 8),
                      Text(i, style: AppText.body(size: 13.5)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      Text(
        'Add a package to your reservation in the pre-order step.',
        style: AppText.body(size: 12.5, color: AppColors.textDim),
      ),
    ],
  );

  Widget _offers() => Column(
    children: [
      for (final p in club.promotions)
        Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.line)),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 78,
                child: Text(
                  '${p.percentOff}%',
                  style: AppText.display(44, color: AppColors.accent),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.title,
                      style: AppText.body(size: 15.5, weight: FontWeight.w600),
                    ),
                    Text(
                      p.description,
                      style: AppText.body(size: 12.5, color: AppColors.textDim),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      p.ruleLabel.toUpperCase(),
                      style: AppText.label(size: 9.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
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
