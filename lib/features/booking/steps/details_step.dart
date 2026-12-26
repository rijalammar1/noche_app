import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/theme/app_theme.dart';
import 'package:nocturne/core/utils/format.dart';
import 'package:nocturne/core/widgets/widgets.dart';
import 'package:nocturne/data/models/catalog.dart';
import 'package:nocturne/features/booking/booking_draft.dart';
import 'package:nocturne/features/booking/widgets/event_note.dart';
import 'package:nocturne/features/booking/widgets/form_section.dart';
import 'package:nocturne/features/booking/widgets/guest_stepper.dart';
import 'package:nocturne/features/booking/widgets/name_field.dart';

class DetailsStep extends StatelessWidget {
  const DetailsStep({super.key, required this.draft, required this.catalog});
  final BookingDraft draft;
  final Catalog catalog;

  @override
  Widget build(BuildContext context) {
    final today = dateOnly(DateTime.now());
    final days = [for (var i = 0; i < 14; i++) today.add(Duration(days: i))];
    final caps = draft.club.tables.map((t) => t.capacity);
    final minCap = caps.reduce((a, b) => a < b ? a : b),
        maxCap = caps.reduce((a, b) => a > b ? a : b);

    return ListenableBuilder(
      listenable: draft,
      builder: (context, _) {
        final event = catalog.eventOn(draft.club.id, draft.date);
        return ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            FormSection(
              index: 0,
              label: 'RESERVATION NAME',
              child: NameField(draft: draft),
            ),
            FormSection(
              index: 1,
              label: 'DATE',
              trailing: '${monthName(draft.date)} ${draft.date.year}'
                  .toUpperCase(),
              child: Column(
                children: [
                  SizedBox(
                    height: 96,
                    // Fade the right edge to hint that the row scrolls.
                    child: ShaderMask(
                      blendMode: BlendMode.dstIn,
                      shaderCallback: (r) => const LinearGradient(
                        colors: [
                          Colors.white,
                          Colors.white,
                          Colors.transparent,
                        ],
                        stops: [0, 0.9, 1],
                      ).createShader(r),
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        itemCount: days.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 10),
                        itemBuilder: (_, i) => _DateChip(
                          date: days[i],
                          isToday: i == 0,
                          selected: sameDay(days[i], draft.date),
                          hasEvent:
                              catalog.eventOn(draft.club.id, days[i]) != null,
                          onTap: () => draft.setDate(days[i]),
                        ),
                      ),
                    ),
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topCenter,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: event == null
                          ? const SizedBox(
                              key: ValueKey('none'),
                              width: double.infinity,
                            )
                          : Padding(
                              key: ValueKey(event.id),
                              padding: const EdgeInsets.only(top: 14),
                              child: EventNote(
                                event: event,
                                club: draft.club,
                                djNames: catalog.djNames(event),
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
            FormSection(
              index: 2,
              label: 'ARRIVAL',
              child: _TimeGrid(draft: draft),
            ),
            FormSection(
              index: 3,
              label: 'GUESTS (INCLUDING YOU)',
              child: GuestStepper(draft: draft, minCap: minCap, maxCap: maxCap),
            ),
          ],
        );
      },
    );
  }
}

/// Arrival slots in three equal columns, each tagged Early / Peak / Late.
class _TimeGrid extends StatelessWidget {
  const _TimeGrid({required this.draft});
  final BookingDraft draft;

  static String _phase(String slot) {
    final h = int.parse(slot.split(':')[0]);
    if (h < 6) return 'Late';
    return h < 22 ? 'Early' : 'Peak';
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final width = (c.maxWidth - 20) / 3;
      return Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final t in kTimeSlots)
            SizedBox(
              width: width,
              child: Pill(
                label: t,
                sub: _phase(t),
                selected: draft.time == t,
                onTap: () => draft.setTime(t),
              ),
            ),
        ],
      );
    },
  );
}

class _DateChip extends StatelessWidget {
  const _DateChip({
    required this.date,
    required this.isToday,
    required this.selected,
    required this.hasEvent,
    required this.onTap,
  });
  final DateTime date;
  final bool isToday, selected, hasEvent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => PressScale(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 66,
      decoration: BoxDecoration(
        color: selected ? AppColors.accent.o(0.14) : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: selected ? AppColors.accent : AppColors.line),
        boxShadow: selected
            ? [
                BoxShadow(
                  color: AppColors.accent.o(0.22),
                  blurRadius: 16,
                  spreadRadius: -4,
                ),
              ]
            : const [],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            isToday ? 'TODAY' : dayName(date).toUpperCase(),
            style: AppText.label(
              color: selected ? AppColors.text : AppColors.textDim,
            ),
          ),
          Text('${date.day}', style: AppText.display(30)),
          const SizedBox(height: 2),
          Container(
            width: 4,
            height: 4,
            decoration: BoxDecoration(
              color: hasEvent ? AppColors.accent : Colors.transparent,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    ),
  );
}
