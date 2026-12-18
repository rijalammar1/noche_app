import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/theme/app_theme.dart';
import 'package:nocturne/core/utils/format.dart';
import 'package:nocturne/core/widgets/dj_avatar.dart';
import 'package:nocturne/data/models/catalog.dart';
import 'package:nocturne/data/models/event.dart';

void showDjSheet(BuildContext context, DjProfile dj, Catalog catalog) {
  final upcoming = catalog.events.where((e) => e.djIds.contains(dj.id)).toList();
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => Padding(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 32),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          DjAvatar(dj: dj, size: 72),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(dj.name, style: AppText.display(34)),
              Text('${dj.genre} · ${dj.hometown}'.toUpperCase(), style: AppText.label(size: 10)),
            ]),
          ),
        ]),
        const SizedBox(height: 18),
        Text(dj.bio, style: AppText.body(color: AppColors.textDim, height: 1.5)),
        if (upcoming.isNotEmpty) ...[
          const SizedBox(height: 22),
          Text('PLAYING', style: AppText.label()),
          const SizedBox(height: 8),
          for (final e in upcoming.take(4))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(children: [
                SizedBox(width: 86, child: Text(relativeDay(e.date), style: AppText.body(size: 13, color: AppColors.accent, weight: FontWeight.w600))),
                Expanded(child: Text('${e.title} · ${catalog.club(e.clubId).name}', style: AppText.body(size: 14))),
              ]),
            ),
        ],
      ]),
    ),
  );
}
