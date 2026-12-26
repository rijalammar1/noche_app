import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/theme/app_theme.dart';
import 'package:nocturne/core/utils/format.dart';
import 'package:nocturne/core/widgets/widgets.dart';
import 'package:nocturne/data/models/catalog.dart';
import 'package:nocturne/data/models/venue.dart';
import 'package:nocturne/data/models/venue_table.dart';
import 'package:nocturne/features/events/event_row.dart';

class ClubAbout extends StatelessWidget {
  const ClubAbout({super.key, required this.club, required this.catalog});
  final Club club;
  final Catalog catalog;

  @override
  Widget build(BuildContext context) {
    final events = catalog.eventsAt(club.id);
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
        for (final z in TableZone.values) _ZoneRow(club: club, zone: z),
        if (events.isNotEmpty) ...[
          const SizedBox(height: 28),
          Text('UPCOMING', style: AppText.label()),
          for (final e in events.take(3)) EventRow(event: e, catalog: catalog),
        ],
      ],
    );
  }
}

class _ZoneRow extends StatelessWidget {
  const _ZoneRow({required this.club, required this.zone});
  final Club club;
  final TableZone zone;

  IconData get _icon => switch (zone) {
    TableZone.vip => AppIcons.vip,
    TableZone.stage => AppIcons.stage,
    TableZone.floor => AppIcons.floor,
    TableZone.bar => AppIcons.bar,
  };

  @override
  Widget build(BuildContext context) {
    final tables = club.tables.where((t) => t.zone == zone).toList();
    if (tables.isEmpty) return const SizedBox.shrink();
    final from = tables.map((t) => t.minSpend).reduce((a, b) => a < b ? a : b);
    final cap = tables.map((t) => t.capacity).reduce((a, b) => a > b ? a : b);
    return HairlineRow(
      child: Row(
        children: [
          Icon(_icon, size: 20, color: AppColors.textDim),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              zone.label,
              style: AppText.body(size: 15, weight: FontWeight.w600),
            ),
          ),
          Text(
            '${tables.length} tables · up to $cap · ${moneyCompact(from)}',
            style: AppText.body(size: 12.5, color: AppColors.textDim),
          ),
        ],
      ),
    );
  }
}

class ClubMenu extends StatelessWidget {
  const ClubMenu({super.key, required this.club});
  final Club club;

  @override
  Widget build(BuildContext context) => Column(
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
          _MenuRow(item: m),
        const SizedBox(height: 12),
      ],
    ],
  );
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.item});
  final MenuItem item;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.name,
                style: AppText.body(size: 15, weight: FontWeight.w600),
              ),
              Text(
                item.description,
                style: AppText.body(size: 12.5, color: AppColors.textDim),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Text(
          money(item.price),
          style: AppText.body(
            size: 13.5,
            weight: FontWeight.w600,
            color: AppColors.gold,
          ),
        ),
      ],
    ),
  );
}

class ClubPackages extends StatelessWidget {
  const ClubPackages({super.key, required this.club});
  final Club club;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final p in club.packages) _PackageCard(package: p),
      Text(
        'Add a package to your reservation in the pre-order step.',
        style: AppText.body(size: 12.5, color: AppColors.textDim),
      ),
    ],
  );
}

class _PackageCard extends StatelessWidget {
  const _PackageCard({required this.package});
  final Package package;

  @override
  Widget build(BuildContext context) => Container(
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
            Expanded(child: Text(package.name, style: AppText.display(30))),
            Text(
              money(package.price),
              style: AppText.body(
                weight: FontWeight.w700,
                color: AppColors.gold,
              ),
            ),
          ],
        ),
        Text(
          package.description,
          style: AppText.body(size: 13, color: AppColors.textDim),
        ),
        const SizedBox(height: 12),
        for (final item in package.includes)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                const Icon(AppIcons.check, size: 16, color: AppColors.mint),
                const SizedBox(width: 8),
                Text(item, style: AppText.body(size: 13.5)),
              ],
            ),
          ),
      ],
    ),
  );
}

class ClubOffers extends StatelessWidget {
  const ClubOffers({super.key, required this.club});
  final Club club;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final p in club.promotions)
        HairlineRow(
          vertical: 16,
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
