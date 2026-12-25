import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/app_scope.dart';
import 'package:nocturne/core/utils/format.dart';
import 'package:nocturne/core/utils/transitions.dart';
import 'package:nocturne/core/widgets/widgets.dart';
import 'package:nocturne/data/availability_controller.dart';
import 'package:nocturne/data/models/booking.dart';
import 'package:nocturne/data/models/catalog.dart';
import 'package:nocturne/data/models/venue.dart';
import 'package:nocturne/features/booking/booking_draft.dart';
import 'package:nocturne/features/booking/confirmation_page.dart';
import 'package:nocturne/features/booking/steps/details_step.dart';
import 'package:nocturne/features/booking/steps/floor_step.dart';
import 'package:nocturne/features/booking/steps/preorder_step.dart';
import 'package:nocturne/features/booking/steps/review_step.dart';
import 'package:nocturne/features/booking/widgets/step_header.dart';

void openBooking(
  BuildContext context,
  Club club,
  Catalog catalog, {
  DateTime? date,
}) {
  Navigator.of(context).push(
    fadeSlideRoute(
      BookingFlowPage(club: club, catalog: catalog, initialDate: date),
    ),
  );
}

class BookingFlowPage extends StatefulWidget {
  const BookingFlowPage({
    super.key,
    required this.club,
    required this.catalog,
    this.initialDate,
  });
  final Club club;
  final Catalog catalog;
  final DateTime? initialDate;

  @override
  State<BookingFlowPage> createState() => _BookingFlowPageState();
}

class _BookingFlowPageState extends State<BookingFlowPage> {
  static const _titles = [
    'Details',
    'Choose your table',
    'Pre-order',
    'Review',
  ];

  late final BookingDraft _draft = BookingDraft(
    club: widget.club,
    date: widget.initialDate,
  );
  AvailabilityController? _availability;
  String _availabilityKey = '';
  int _step = 0;
  bool _forward = true;
  bool _submitting = false;

  @override
  void dispose() {
    _availability?.dispose();
    _draft.dispose();
    super.dispose();
  }

  /// Availability is per (night, time): rebuild only when those change.
  void _ensureAvailability() {
    final key = '${_draft.date}|${_draft.time}';
    if (_availability != null && key == _availabilityKey) return;
    _availability?.dispose();
    _availabilityKey = key;
    _availability = AvailabilityController(
      club: widget.club,
      date: _draft.date,
      time: _draft.time,
      yours: AppScope.of(context).bookings.bookedTables(
        clubId: widget.club.id,
        date: _draft.date,
        time: _draft.time,
      ),
    )..lock(_draft.tableId);
  }

  void _go(int s) {
    if (s == 1) _ensureAvailability();
    setState(() {
      _forward = s > _step;
      _step = s;
    });
  }

  void _back() => _step == 0 ? Navigator.of(context).pop() : _go(_step - 1);

  Widget _stepBody() => switch (_step) {
    0 => DetailsStep(draft: _draft, catalog: widget.catalog),
    1 => FloorStep(draft: _draft, availability: _availability!),
    2 => PreorderStep(draft: _draft),
    _ => ReviewStep(draft: _draft),
  };

  String _code() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final r = math.Random();
    return '${widget.club.name.substring(0, 3).toUpperCase()}-${List.generate(5, (_) => chars[r.nextInt(chars.length)]).join()}';
  }

  Booking _buildBooking() {
    final d = _draft, t = d.table!;
    return Booking(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      code: _code(),
      clubId: widget.club.id,
      clubName: widget.club.name,
      tableId: t.id,
      tableTitle: t.title,
      name: d.name.trim(),
      date: d.date,
      time: d.time,
      guests: d.guests,
      splitWays: d.splitWays,
      order: d.lines,
      minSpend: t.minSpend,
      subtotal: d.subtotal,
      discount: d.discount,
      createdAt: DateTime.now(),
      drinksServing: d.hasDrinks ? d.drinksAt : null,
      foodServing: d.hasFood ? d.foodAt : null,
      promoTitle: d.discount > 0 ? d.promo?.title : null,
    );
  }

  Future<void> _confirm() async {
    if (_draft.table == null) return;
    final deps = AppScope.of(context);
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _submitting = true);
    try {
      await Future<void>.delayed(
        const Duration(milliseconds: 900),
      ); // stands in for the API call
      final booking = _buildBooking();
      await deps.bookings.add(booking);
      if (!mounted) return;
      nav.pushReplacement(fadeSlideRoute(ConfirmationPage(booking: booking)));
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Could not save the reservation. Please try again.'),
        ),
      );
    }
  }

  Widget _bar() {
    final d = _draft;
    switch (_step) {
      case 0:
        return BottomCta(
          title: d.hasName ? dateLabel(d.date) : 'Add the reservation name',
          subtitle: '${d.time} · ${d.guests} guests',
          label: 'Choose a table',
          onPressed: d.hasName ? () => _go(1) : null,
        );
      case 1:
        final t = d.table;
        return BottomCta(
          title: t == null ? 'No table selected' : t.title,
          subtitle: t == null
              ? 'Tap a glowing table'
              : 'Up to ${t.capacity} guests · min. ${moneyCompact(t.minSpend)}',
          label: 'Continue',
          onPressed: t == null ? null : () => _go(2),
        );
      case 2:
        final empty = d.lines.isEmpty;
        return BottomCta(
          title: empty ? 'Pre-order is optional' : '${d.itemCount} items',
          subtitle: empty ? 'Skip to review' : money(d.subtotal),
          label: empty ? 'Skip' : 'Review',
          onPressed: () => _go(3),
        );
      default:
        return BottomCta(
          title: d.splitWays > 1 ? 'Each pays about' : 'Estimated total',
          subtitle: money(d.splitWays > 1 ? d.perPerson : d.total),
          label: 'Confirm',
          loading: _submitting,
          onPressed: _confirm,
        );
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _step == 0,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _go(_step - 1);
    },
    child: Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            StepHeader(step: _step, title: _titles[_step], onBack: _back),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 320),
                switchInCurve: Curves.easeOutCubic,
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: Offset(_forward ? 0.04 : -0.04, 0),
                      end: Offset.zero,
                    ).animate(anim),
                    child: child,
                  ),
                ),
                child: KeyedSubtree(key: ValueKey(_step), child: _stepBody()),
              ),
            ),
            ListenableBuilder(listenable: _draft, builder: (_, _) => _bar()),
          ],
        ),
      ),
    ),
  );
}
