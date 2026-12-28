import 'package:material_ui/material_ui.dart';
import 'package:noche/core/theme/app_theme.dart';
import 'package:noche/core/utils/format.dart';
import 'package:noche/core/utils/transitions.dart';
import 'package:noche/core/widgets/app_image.dart';
import 'package:noche/core/widgets/buttons.dart';
import 'package:noche/core/widgets/layout.dart';
import 'package:noche/core/widgets/list_bits.dart';
import 'package:noche/core/widgets/motion.dart';
import 'package:noche/data/models/catalog.dart';
import 'package:noche/data/models/event.dart';
import 'package:noche/data/models/venue.dart';
import 'package:noche/features/booking/booking_flow_page.dart';

void openDj(BuildContext context, DjProfile dj, Catalog catalog) =>
    Navigator.of(context)
        .push(fadeSlideRoute(DjPage(dj: dj, catalog: catalog)));

class DjPage extends StatelessWidget {
  const DjPage({super.key, required this.dj, required this.catalog});
  final DjProfile dj;
  final Catalog catalog;

  @override
  Widget build(BuildContext context) {
    final sets = catalog.events.where((e) => e.djIds.contains(dj.id)).toList();
    final next = sets.isEmpty ? null : sets.first;
    final nextClub = next == null ? null : catalog.club(next.clubId);
    final venues = {for (final e in sets) e.clubId}.length;

    return Scaffold(
      bottomNavigationBar: next == null || nextClub == null
          ? null
          : BottomCta(
              title: next.title,
              subtitle: '${relativeDay(next.date)} · ${nextClub.name}',
              label: 'Reserve a table',
              onPressed: () =>
                  openBooking(context, nextClub, catalog, date: next.date),
            ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _Header(dj: dj),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Reveal(
                    child: Text(
                      dj.bio,
                      style: AppText.body(
                        size: 15,
                        color: AppColors.textDim,
                        height: 1.55,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Reveal(
                    index: 1,
                    child: Row(
                      children: [
                        _Stat('UPCOMING', '${sets.length}'),
                        _Stat(
                          'NEXT',
                          next == null ? '–' : relativeDay(next.date),
                        ),
                        _Stat('VENUES', '$venues'),
                      ],
                    ),
                  ),
                  if (sets.isNotEmpty) ...[
                    const SizedBox(height: 32),
                    Text('SCHEDULE', style: AppText.label()),
                    const SizedBox(height: 2),
                    for (var i = 0; i < sets.length; i++)
                      Reveal(
                        index: i + 2,
                        child: _SetRow(
                          event: sets[i],
                          club: catalog.club(sets[i].clubId),
                          isNext: i == 0,
                          onTap: () => openBooking(
                            context,
                            catalog.club(sets[i].clubId),
                            catalog,
                            date: sets[i].date,
                          ),
                        ),
                      ),
                    const SizedBox(height: 12),
                    Text(
                      'Tap a night to reserve a table.',
                      style: AppText.body(size: 12, color: AppColors.textDim),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Collapsing photo header with the DJ's name, genre and home town.
class _Header extends StatelessWidget {
  const _Header({required this.dj});
  final DjProfile dj;

  @override
  Widget build(BuildContext context) => SliverAppBar(
    pinned: true,
    expandedHeight: 380,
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
          AppImage(
            url: dj.imageUrl,
            color: AppColors.accent,
            seed: dj.name.length * 17,
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _Tag(dj.genre),
                    const SizedBox(width: 8),
                    _Tag(dj.hometown, icon: AppIcons.pin),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  dj.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.display(56),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _Tag extends StatelessWidget {
  const _Tag(this.text, {this.icon});
  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: AppColors.bg.o(0.6),
      borderRadius: BorderRadius.circular(AppRadius.sm),
      border: Border.all(color: AppColors.line),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 13, color: AppColors.accent),
          const SizedBox(width: 5),
        ],
        Text(text.toUpperCase(), style: AppText.label(color: AppColors.text)),
      ],
    ),
  );
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value);
  final String label, value;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.label()),
        const SizedBox(height: 4),
        Text(value, style: AppText.body(size: 17, weight: FontWeight.w700)),
      ],
    ),
  );
}

class _SetRow extends StatelessWidget {
  const _SetRow({
    required this.event,
    required this.club,
    required this.isNext,
    required this.onTap,
  });
  final EventItem event;
  final Club club;
  final bool isNext;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => PressScale(
    scale: 0.99,
    onTap: onTap,
    child: HairlineRow(
      vertical: 16,
      child: Row(
        children: [
          SizedBox(
            width: 56,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${event.date.day}',
                  style: AppText.display(
                    32,
                    color: isNext ? AppColors.accent : AppColors.text,
                  ),
                ),
                Text(
                  monthName(event.date).toUpperCase(),
                  style: AppText.label(),
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isNext)
                  Text(
                    'NEXT UP',
                    style: AppText.label(color: AppColors.accent),
                  ),
                Text(
                  event.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body(size: 17, weight: FontWeight.w600),
                ),
                Text(
                  '${club.name} · doors ${event.doors}',
                  style: AppText.body(color: AppColors.textDim),
                ),
              ],
            ),
          ),
          const Icon(AppIcons.chevronRight, size: 20, color: AppColors.textDim),
        ],
      ),
    ),
  );
}
