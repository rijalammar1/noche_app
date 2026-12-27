import 'package:material_ui/material_ui.dart';
import 'package:noche/core/theme/app_theme.dart';
import 'package:noche/core/utils/format.dart';
import 'package:noche/core/widgets/app_image.dart';
import 'package:noche/core/widgets/buttons.dart';
import 'package:noche/core/widgets/list_bits.dart';
import 'package:noche/data/models/catalog.dart';
import 'package:noche/data/models/event.dart';
import 'package:noche/data/models/venue.dart';
import 'package:noche/features/booking/booking_flow_page.dart';

void showDjSheet(BuildContext context, DjProfile dj, Catalog catalog) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: false,
    backgroundColor: AppColors.bg,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheet) => _DjSheet(
      dj: dj,
      catalog: catalog,
      onClose: () => Navigator.of(sheet).pop(),
      onReserve: (club, date) {
        Navigator.of(sheet).pop();
        openBooking(context, club, catalog, date: date);
      },
    ),
  );
}

class _DjSheet extends StatelessWidget {
  const _DjSheet({
    required this.dj,
    required this.catalog,
    required this.onClose,
    required this.onReserve,
  });
  final DjProfile dj;
  final Catalog catalog;
  final VoidCallback onClose;
  final void Function(Club club, DateTime date) onReserve;

  @override
  Widget build(BuildContext context) {
    final sets = catalog.events.where((e) => e.djIds.contains(dj.id)).toList();
    final venues = {for (final e in sets) e.clubId}.length;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Header(dj: dj, onClose: onClose),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dj.bio,
                  style: AppText.body(
                    size: 15,
                    color: AppColors.textDim,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    _Stat('UPCOMING', '${sets.length}'),
                    _Stat(
                      'NEXT',
                      sets.isEmpty ? '–' : relativeDay(sets.first.date),
                    ),
                    _Stat('VENUES', '$venues'),
                  ],
                ),
                if (sets.isNotEmpty) ...[
                  const SizedBox(height: 28),
                  Text(
                    'NEXT UP',
                    style: AppText.label(color: AppColors.accent),
                  ),
                  const SizedBox(height: 12),
                  _NextUp(
                    event: sets.first,
                    club: catalog.club(sets.first.clubId),
                    onReserve: onReserve,
                  ),
                  if (sets.length > 1) ...[
                    const SizedBox(height: 28),
                    Text('ALSO PLAYING', style: AppText.label()),
                    const SizedBox(height: 4),
                    for (final e in sets.skip(1))
                      _SetRow(event: e, clubName: catalog.club(e.clubId).name),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.dj, required this.onClose});
  final DjProfile dj;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 280,
    child: Stack(
      fit: StackFit.expand,
      children: [
        AppImage(
          url: dj.imageUrl,
          color: AppColors.accent,
          seed: dj.name.length * 17,
        ),
        Positioned(
          top: 10,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.o(0.35),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
        Positioned(
          top: 18,
          right: 14,
          child: RoundIconButton(icon: AppIcons.close, onTap: onClose),
        ),
        Positioned(
          left: 20,
          right: 20,
          bottom: 18,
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
                style: AppText.display(46),
              ),
            ],
          ),
        ),
      ],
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

class _NextUp extends StatelessWidget {
  const _NextUp({
    required this.event,
    required this.club,
    required this.onReserve,
  });
  final EventItem event;
  final Club club;
  final void Function(Club club, DateTime date) onReserve;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      border: Border.all(color: AppColors.accent.o(0.5)),
    ),
    child: Column(
      children: [
        Row(
          children: [
            Column(
              children: [
                Text(
                  '${event.date.day}',
                  style: AppText.display(40, color: AppColors.accent),
                ),
                Text(
                  monthName(event.date).toUpperCase(),
                  style: AppText.label(),
                ),
              ],
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(size: 17, weight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${club.name} · doors ${event.doors}',
                    style: AppText.body(color: AppColors.textDim),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        PrimaryButton(
          label: 'Reserve a table',
          expand: true,
          onPressed: () => onReserve(club, event.date),
        ),
      ],
    ),
  );
}

class _SetRow extends StatelessWidget {
  const _SetRow({required this.event, required this.clubName});
  final EventItem event;
  final String clubName;

  @override
  Widget build(BuildContext context) => HairlineRow(
    child: Row(
      children: [
        SizedBox(
          width: 96,
          child: Text(
            relativeDay(event.date).toUpperCase(),
            style: AppText.label(color: AppColors.accent),
          ),
        ),
        Expanded(
          child: Text(
            '${event.title} · $clubName',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.body(),
          ),
        ),
      ],
    ),
  );
}
