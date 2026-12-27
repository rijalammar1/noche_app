import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/theme/app_theme.dart';
import 'package:nocturne/data/availability_controller.dart';
import 'package:nocturne/data/models/venue_table.dart';
import 'package:nocturne/features/booking/booking_draft.dart';
import 'package:nocturne/features/booking/widgets/table_info_card.dart';
import 'package:nocturne/features/venue3d/venue_viewer.dart';
import 'package:nocturne/features/venue3d/viewer_controller.dart';

class FloorStep extends StatefulWidget {
  const FloorStep({super.key, required this.draft, required this.availability});
  final BookingDraft draft;
  final AvailabilityController availability;

  @override
  State<FloorStep> createState() => _FloorStepState();
}

class _FloorStepState extends State<FloorStep> {
  final VenueViewerController _viewer = VenueViewerController();
  String? _toast;
  Timer? _toastTimer;

  @override
  void dispose() {
    _toastTimer?.cancel();
    _viewer.dispose();
    super.dispose();
  }

  void _showToast(String message) {
    setState(() => _toast = message);
    _toastTimer?.cancel();
    _toastTimer = Timer(const Duration(milliseconds: 2200), () {
      if (mounted) setState(() => _toast = null);
    });
  }

  TableState _stateOf(VenueTable t) {
    if (widget.draft.tableId == t.id) return TableState.selected;
    switch (widget.availability.statusOf(t.id)) {
      case TableStatus.yours:
        return TableState.yours;
      case TableStatus.reserved:
        return TableState.reserved;
      case TableStatus.held:
        return TableState.held;
      case TableStatus.available:
        return t.capacity < widget.draft.guests
            ? TableState.unfit
            : TableState.available;
    }
  }

  void _tap(VenueTable t, TableState s) {
    final msg = switch (s) {
      TableState.reserved => '${t.id} is already reserved for this time.',
      TableState.held => 'Someone is reserving ${t.id} right now.',
      TableState.yours => 'You already hold ${t.id} for this time.',
      TableState.unfit =>
        '${t.id} seats up to ${t.capacity}. You have ${widget.draft.guests} guests.',
      _ => null,
    };
    if (msg != null) {
      HapticFeedback.lightImpact();
      _showToast(msg);
      return;
    }
    HapticFeedback.mediumImpact();
    widget.draft.selectTable(t.id);
    widget.availability.lock(t.id);
  }

  void _clear() {
    _viewer.exitPov();
    widget.draft.selectTable(null);
    widget.availability.lock(null);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([widget.draft, widget.availability, _viewer]),
    builder: (context, _) {
      final draft = widget.draft;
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
              controller: _viewer,
              partySize: draft.guests,
              openCount: states.values
                  .where(
                    (s) =>
                        s == TableState.available || s == TableState.selected,
                  )
                  .length,
              onTableTap: (id) =>
                  _tap(tables.firstWhere((t) => t.id == id), states[id]!),
            ),
          ),
          Positioned(
            top: 52,
            left: 16,
            right: 16,
            child: IgnorePointer(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, -0.3),
                      end: Offset.zero,
                    ).animate(anim),
                    child: child,
                  ),
                ),
                child: _toast == null
                    ? const SizedBox.shrink()
                    : _Toast(key: ValueKey(_toast), text: _toast!),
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
                  : _viewer.inPov
                  ? PovBar(
                      key: const ValueKey('pov'),
                      table: selected,
                      onExit: _viewer.exitPov,
                    )
                  : TableInfoCard(
                      key: ValueKey(selected.id),
                      table: selected,
                      guests: draft.guests,
                      onClear: _clear,
                      onPov: () => _viewer.enterPov(selected.id),
                    ),
            ),
          ),
        ],
      );
    },
  );
}

class _Toast extends StatelessWidget {
  const _Toast({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: BoxDecoration(
      color: AppColors.surfaceHigh,
      borderRadius: BorderRadius.circular(AppRadius.md),
      border: Border.all(color: AppColors.line),
    ),
    child: Text(text, style: AppText.body(size: 13.5)),
  );
}
