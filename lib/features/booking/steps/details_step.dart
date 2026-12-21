import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:nocturne/core/theme/app_theme.dart';
import 'package:nocturne/core/utils/format.dart';
import 'package:nocturne/core/widgets/widgets.dart';
import 'package:nocturne/data/models/catalog.dart';
import 'package:nocturne/features/booking/booking_draft.dart';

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
            Text('DATE', style: AppText.label()),
            const SizedBox(height: 12),
            SizedBox(
              height: 92,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: days.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (_, i) => _DateChip(
                  date: days[i],
                  selected: sameDay(days[i], draft.date),
                  hasEvent: catalog.eventOn(draft.club.id, days[i]) != null,
                  onTap: () => draft.setDate(days[i]),
                ),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: event == null
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            margin: const EdgeInsets.only(top: 6),
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: AppColors.accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: '${event.title}  ',
                                    style: AppText.body(
                                      size: 14,
                                      weight: FontWeight.w600,
                                    ),
                                  ),
                                  TextSpan(
                                    text: catalog.djNames(event),
                                    style: AppText.body(
                                      size: 14,
                                      color: AppColors.textDim,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
            const SizedBox(height: 28),
            Text('ARRIVAL', style: AppText.label()),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final t in kTimeSlots)
                  Pill(
                    label: t,
                    selected: draft.time == t,
                    onTap: () => draft.setTime(t),
                  ),
              ],
            ),
            const SizedBox(height: 28),
            Text('GUESTS', style: AppText.label()),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _StepBtn(
                  icon: Icons.remove_rounded,
                  onTap: draft.guests > 1
                      ? () => draft.setGuests(draft.guests - 1)
                      : null,
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  transitionBuilder: (c, a) => ScaleTransition(
                    scale: a,
                    child: FadeTransition(opacity: a, child: c),
                  ),
                  child: Text(
                    '${draft.guests}',
                    key: ValueKey(draft.guests),
                    style: AppText.display(72),
                  ),
                ),
                _StepBtn(
                  icon: Icons.add_rounded,
                  onTap: draft.guests < 12
                      ? () => draft.setGuests(draft.guests + 1)
                      : null,
                ),
              ],
            ),
            Center(
              child: Text(
                'Tables here seat $minCap–$maxCap guests.',
                style: AppText.body(size: 12.5, color: AppColors.textDim),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _DateChip extends StatelessWidget {
  const _DateChip({
    required this.date,
    required this.selected,
    required this.hasEvent,
    required this.onTap,
  });
  final DateTime date;
  final bool selected, hasEvent;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => PressScale(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 64,
      decoration: BoxDecoration(
        color: selected ? AppColors.accent.o(0.14) : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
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
            dayName(date).toUpperCase(),
            style: AppText.label(
              size: 10,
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

class _StepBtn extends StatelessWidget {
  const _StepBtn({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => PressScale(
    onTap: onTap == null
        ? null
        : () {
            HapticFeedback.lightImpact();
            onTap!();
          },
    child: AnimatedOpacity(
      opacity: onTap == null ? 0.35 : 1,
      duration: const Duration(milliseconds: 150),
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.line),
        ),
        child: Icon(icon),
      ),
    ),
  );
}
