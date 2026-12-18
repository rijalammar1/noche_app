import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/theme/app_theme.dart';
import 'package:nocturne/core/utils/format.dart';
import 'package:nocturne/core/widgets/dj_avatar.dart';
import 'package:nocturne/core/widgets/app_image.dart';
import 'package:nocturne/core/widgets/widgets.dart';
import 'package:nocturne/data/models/catalog.dart';
import 'package:nocturne/data/models/event.dart';
import 'package:nocturne/features/booking/booking_flow_page.dart';
import 'package:nocturne/features/discover/dj_sheet.dart';

class EventDetailPage extends StatelessWidget {
  const EventDetailPage({super.key, required this.event, required this.catalog});
  final EventItem event;
  final Catalog catalog;

  @override
  Widget build(BuildContext context) {
    final club = catalog.club(event.clubId);
    return Scaffold(
      bottomNavigationBar: BottomCta(
        title: '${relativeDay(event.date)} · doors ${event.doors}',
        subtitle: 'Tables from ${moneyCompact(club.fromSpend)}',
        label: 'Reserve a table',
        onPressed: () => openBooking(context, club, catalog, date: event.date),
      ),
      body: CustomScrollView(physics: const BouncingScrollPhysics(), slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: 320,
          backgroundColor: AppColors.bg,
          automaticallyImplyLeading: false,
          leading: Padding(padding: const EdgeInsets.all(8), child: RoundIconButton(icon: Icons.arrow_back_ios_new_rounded, onTap: () => Navigator.of(context).pop())),
          flexibleSpace: FlexibleSpaceBar(
            collapseMode: CollapseMode.parallax,
            background: Stack(fit: StackFit.expand, children: [
              AppImage(url: event.imageUrl ?? club.imageUrl, color: club.accent, seed: event.id.length * 13, cacheWidth: 1100),
              Positioned(
                left: 20,
                right: 20,
                bottom: 20,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${event.type} · ${event.genre}'.toUpperCase(), style: AppText.label(color: AppColors.accent)),
                  const SizedBox(height: 8),
                  Text(event.title, style: AppText.display(44)),
                  const SizedBox(height: 6),
                  Text('${club.name} · ${dateLabel(event.date)}', style: AppText.body(color: AppColors.textDim)),
                ]),
              ),
            ]),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(event.description, style: AppText.body(size: 15, color: AppColors.textDim, height: 1.55)),
              const SizedBox(height: 28),
              Text('LINEUP', style: AppText.label()),
              const SizedBox(height: 14),
              Wrap(spacing: 18, runSpacing: 16, children: [
                for (final id in event.djIds)
                  GestureDetector(
                    onTap: () => showDjSheet(context, catalog.dj(id), catalog),
                    child: Column(children: [
                      DjAvatar(dj: catalog.dj(id), size: 72),
                      const SizedBox(height: 8),
                      Text(catalog.dj(id).name, style: AppText.body(size: 12.5, weight: FontWeight.w600)),
                    ]),
                  ),
              ]),
              const SizedBox(height: 28),
              Text('VENUE', style: AppText.label()),
              const SizedBox(height: 8),
              Text('${club.name}, ${club.area}, ${club.city}', style: AppText.body(size: 15)),
              Text('Dress code: ${club.dressCode}', style: AppText.body(size: 13, color: AppColors.textDim)),
            ]),
          ),
        ),
      ]),
    );
  }
}
