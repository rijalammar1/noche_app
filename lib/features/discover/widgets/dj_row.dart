import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/theme/app_theme.dart';
import 'package:nocturne/core/widgets/dj_avatar.dart';
import 'package:nocturne/core/widgets/widgets.dart';
import 'package:nocturne/data/models/catalog.dart';
import 'package:nocturne/features/discover/dj_sheet.dart';

class DjRow extends StatelessWidget {
  const DjRow({super.key, required this.catalog});
  final Catalog catalog;

  @override
  Widget build(BuildContext context) => SizedBox(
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
                  style: AppText.body(size: 12.5, weight: FontWeight.w600),
                ),
                Text(
                  dj.genre,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body(size: 10.5, color: AppColors.textDim),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
