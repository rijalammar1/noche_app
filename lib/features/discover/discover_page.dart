import 'package:material_ui/material_ui.dart';
import 'package:noche/core/app_scope.dart';
import 'package:noche/core/theme/app_theme.dart';
import 'package:noche/core/widgets/layout.dart';
import 'package:noche/data/models/catalog.dart';
import 'package:noche/features/discover/widgets/discover_hero.dart';
import 'package:noche/features/discover/widgets/discover_skeleton.dart';
import 'package:noche/features/discover/widgets/dj_row.dart';
import 'package:noche/features/discover/widgets/venue_carousel.dart';
import 'package:noche/features/discover/widgets/week_timeline.dart';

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
          : const DiscoverSkeleton(key: ValueKey('skeleton')),
    ),
  );
}

class _Content extends StatelessWidget {
  const _Content({super.key, required this.catalog, required this.scroll});
  final Catalog catalog;
  final ScrollController scroll;

  SliverToBoxAdapter _header(
    String title, {
    double top = 40,
    String? action,
    VoidCallback? onAction,
  }) => SliverToBoxAdapter(
    child: Padding(
      padding: EdgeInsets.fromLTRB(20, top, 20, 16),
      child: SectionHeader(title: title, action: action, onAction: onAction),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    final hero = catalog.heroEvent;
    // The hero already features one night, so it is not repeated in the list.
    final week = catalog.events.where((e) => e.id != hero.id).take(5).toList();
    return CustomScrollView(
      controller: scroll,
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: DiscoverHero(event: hero, catalog: catalog, scroll: scroll),
        ),
        _header(
          'This week',
          top: 36,
          action: 'All events',
          onAction: () => deps.tab.value = 1,
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: WeekTimeline(events: week, catalog: catalog),
          ),
        ),
        _header('Behind the decks'),
        SliverToBoxAdapter(child: DjRow(catalog: catalog)),
        _header('The rooms'),
        SliverToBoxAdapter(child: VenueCarousel(catalog: catalog)),
        const SliverToBoxAdapter(child: SizedBox(height: kNavClearance)),
      ],
    );
  }
}
