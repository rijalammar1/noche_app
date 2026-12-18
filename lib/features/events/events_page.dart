import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/app_scope.dart';
import 'package:nocturne/core/theme/app_theme.dart';
import 'package:nocturne/core/utils/format.dart';
import 'package:nocturne/core/widgets/widgets.dart';
import 'package:nocturne/data/models/catalog.dart';
import 'package:nocturne/features/events/event_row.dart';

class EventsPage extends StatefulWidget {
  const EventsPage({super.key});
  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  String _genre = 'All';

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    return FutureBuilder<Catalog>(
      future: deps.catalog.load,
      builder: (context, snap) {
        if (!snap.hasData) return const _Skeleton();
        final catalog = snap.data!;
        final genres = ['All', ...{for (final e in catalog.events) e.genre}];
        final events = catalog.events.where((e) => _genre == 'All' || e.genre == _genre).toList();
        return SafeArea(
          bottom: false,
          child: CustomScrollView(physics: const BouncingScrollPhysics(), slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('WHAT\'S ON', style: AppText.label()),
                  const SizedBox(height: 4),
                  Text('Nights & performances', style: AppText.display(38)),
                ]),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: genres.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, i) => Pill(label: genres[i], selected: _genre == genres[i], onTap: () => setState(() => _genre = genres[i])),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, kNavClearance),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, i) {
                    final e = events[i];
                    final newDay = i == 0 || !sameDay(events[i - 1].date, e.date);
                    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      if (newDay)
                        Padding(
                          padding: const EdgeInsets.only(top: 18),
                          child: Text(relativeDay(e.date).toUpperCase(), style: AppText.label(color: AppColors.gold, size: 10.5)),
                        ),
                      Reveal(index: i, child: EventRow(event: e, catalog: catalog)),
                    ]);
                  },
                  childCount: events.length,
                ),
              ),
            ),
          ]),
        );
      },
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();
  @override
  Widget build(BuildContext context) => SafeArea(
        child: Shimmer(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SizedBox(height: 20),
              const Bone(width: 220, height: 34),
              const SizedBox(height: 24),
              Row(children: const [Bone(width: 60, height: 36, radius: 12), SizedBox(width: 8), Bone(width: 90, height: 36, radius: 12), SizedBox(width: 8), Bone(width: 80, height: 36, radius: 12)]),
              const SizedBox(height: 28),
              for (var i = 0; i < 5; i++)
                const Padding(
                  padding: EdgeInsets.only(bottom: 26),
                  child: Row(children: [
                    Bone(width: 44, height: 44),
                    SizedBox(width: 14),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Bone(width: 160, height: 16), SizedBox(height: 8), Bone(height: 12)])),
                  ]),
                ),
            ]),
          ),
        ),
      );
}
