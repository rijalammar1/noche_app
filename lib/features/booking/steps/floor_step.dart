import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nocturne/data/availability_controller.dart';
import 'package:nocturne/data/models/venue_table.dart';
import 'package:nocturne/features/booking/booking_draft.dart';
import 'package:nocturne/features/booking/widgets/table_info_card.dart';
import 'package:nocturne/features/venue3d/venue_viewer.dart';

class FloorStep extends StatelessWidget {
  const FloorStep({super.key, required this.draft, required this.availability});
  final BookingDraft draft;
  final AvailabilityController availability;

  TableState _stateOf(VenueTable t) {
    if (draft.tableId == t.id) return TableState.selected;
    switch (availability.statusOf(t.id)) {
      case TableStatus.yours:
        return TableState.yours;
      case TableStatus.reserved:
        return TableState.reserved;
      case TableStatus.held:
        return TableState.held;
      case TableStatus.available:
        return t.capacity < draft.guests
            ? TableState.unfit
            : TableState.available;
    }
  }

  void _tap(BuildContext context, VenueTable t, TableState s) {
    final msg = switch (s) {
      TableState.reserved => '${t.id} is already reserved for this time.',
      TableState.held => 'Someone is reserving ${t.id} right now.',
      TableState.yours => 'You already hold ${t.id} for this time.',
      TableState.unfit =>
        '${t.id} seats up to ${t.capacity}. You have ${draft.guests} guests.',
      _ => null,
    };
    if (msg != null) {
      HapticFeedback.lightImpact();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(msg), duration: const Duration(seconds: 2)),
        );
      return;
    }
    HapticFeedback.mediumImpact();
    draft.selectTable(t.id);
    availability.lock(t.id);
  }

  void _clear() {
    draft.selectTable(null);
    availability.lock(null);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([draft, availability]),
    builder: (context, _) {
      final tables = draft.club.tables;
      final states = {for (final t in tables) t.id: _stateOf(t)};
      final selected = draft.table;
      return Stack(
        children: [
          Positioned.fill(
            child: VenueViewer(
              tables: tables,
              states: states,
              selectedId: draft.tableId,
              openCount: states.values
                  .where(
                    (s) =>
                        s == TableState.available || s == TableState.selected,
                  )
                  .length,
              onTableTap: (id) => _tap(
                context,
                tables.firstWhere((t) => t.id == id),
                states[id]!,
              ),
            ),
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: 34, // sits above the legend
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeIn,
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.25),
                    end: Offset.zero,
                  ).animate(anim),
                  child: child,
                ),
              ),
              child: selected == null
                  ? const SizedBox.shrink(key: ValueKey('none'))
                  : TableInfoCard(
                      key: ValueKey(selected.id),
                      table: selected,
                      guests: draft.guests,
                      onClear: _clear,
                    ),
            ),
          ),
        ],
      );
    },
  );
}
