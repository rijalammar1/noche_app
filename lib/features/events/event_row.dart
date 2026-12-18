import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/theme/app_theme.dart';
import 'package:nocturne/core/utils/format.dart';
import 'package:nocturne/core/utils/transitions.dart';
import 'package:nocturne/core/widgets/widgets.dart';
import 'package:nocturne/data/models/catalog.dart';
import 'package:nocturne/data/models/event.dart';
import 'package:nocturne/features/events/event_detail_page.dart';

class EventRow extends StatelessWidget {
  const EventRow({super.key, required this.event, required this.catalog});
  final EventItem event;
  final Catalog catalog;

  @override
  Widget build(BuildContext context) => PressScale(
        scale: 0.99,
        onTap: () => Navigator.of(context).push(fadeSlideRoute(EventDetailPage(event: event, catalog: catalog))),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.line))),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(
              width: 58,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${event.date.day}', style: AppText.display(38)),
                Text(monthName(event.date).toUpperCase(), style: AppText.label(size: 10)),
              ]),
            ),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(event.type.toUpperCase(), style: AppText.label(color: AppColors.accent, size: 10)),
                const SizedBox(height: 4),
                Text(event.title, style: AppText.body(size: 17, weight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text('${catalog.club(event.clubId).name} · ${catalog.djNames(event)}', style: AppText.body(size: 13, color: AppColors.textDim)),
              ]),
            ),
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Icon(Icons.chevron_right_rounded, color: AppColors.textDim),
            ),
          ]),
        ),
      );
}
