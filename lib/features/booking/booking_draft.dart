import 'package:flutter/foundation.dart';
import 'package:nocturne/core/utils/format.dart';
import 'package:nocturne/data/models/booking.dart';
import 'package:nocturne/data/models/venue.dart';
import 'package:nocturne/data/models/venue_table.dart';

const kTimeSlots = ['20:00', '21:00', '22:00', '23:00', '00:00', '01:00'];

enum ServingTime { onArrival, plus30, plus60, plus120 }

extension ServingTimeX on ServingTime {
  int get minutes => switch (this) {
    ServingTime.onArrival => 0,
    ServingTime.plus30 => 30,
    ServingTime.plus60 => 60,
    ServingTime.plus120 => 120,
  };
  String get label => switch (this) {
    ServingTime.onArrival => 'On arrival',
    ServingTime.plus30 => '+30 min',
    ServingTime.plus60 => '+1 hr',
    ServingTime.plus120 => '+2 hr',
  };
  String clock(String start) => addMinutes(start, minutes);
}

/// All state for one in-progress reservation.
class BookingDraft extends ChangeNotifier {
  BookingDraft({required this.club, DateTime? date})
    : _date = dateOnly(date ?? DateTime.now());
  final Club club;
  DateTime _date;
  String _time = '22:00';
  int _guests = 4;
  String? _tableId;
  final Map<String, int> _qty = {};
  ServingTime _drinks = ServingTime.plus30;
  ServingTime _food = ServingTime.plus60;
  Promotion? _promo;

  DateTime get date => _date;
  String get time => _time;
  int get guests => _guests;
  String? get tableId => _tableId;
  ServingTime get drinksServing => _drinks;
  ServingTime get foodServing => _food;
  Promotion? get promo => _promo;
  VenueTable? get table =>
      _tableId == null ? null : club.tables.firstWhere((t) => t.id == _tableId);

  void setDate(DateTime d) {
    _date = dateOnly(d);
    _tableId = null;
    notifyListeners();
  }

  void setTime(String t) {
    _time = t;
    _tableId = null;
    notifyListeners();
  }

  void setGuests(int g) {
    _guests = g.clamp(1, 12).toInt();
    final t = table;
    if (t != null && t.capacity < _guests) _tableId = null;
    notifyListeners();
  }

  void selectTable(String? id) {
    _tableId = id;
    notifyListeners();
  }

  int qty(String id) => _qty[id] ?? 0;
  void add(String id) {
    _qty[id] = qty(id) + 1;
    notifyListeners();
  }

  void remove(String id) {
    final q = qty(id) - 1;
    if (q <= 0) {
      _qty.remove(id);
    } else {
      _qty[id] = q;
    }
    notifyListeners();
  }

  void setDrinksServing(ServingTime s) {
    _drinks = s;
    notifyListeners();
  }

  void setFoodServing(ServingTime s) {
    _food = s;
    notifyListeners();
  }

  void setPromo(Promotion? p) {
    _promo = p;
    notifyListeners();
  }

  List<OrderLine> get lines => [
    for (final m in club.orderables)
      if (qty(m.id) > 0)
        OrderLine(
          id: m.id,
          name: m.name,
          qty: qty(m.id),
          unitPrice: m.price,
          isFood: m.isFood,
        ),
  ];
  int get itemCount => lines.fold(0, (s, l) => s + l.qty);
  int get subtotal => lines.fold(0, (s, l) => s + l.total);
  bool get hasDrinks => lines.any((l) => !l.isFood);
  bool get hasFood => lines.any((l) => l.isFood);
  int get discount {
    final p = _promo;
    if (p == null || !p.isEligible(_date, _time)) return 0;
    return (subtotal * p.percentOff / 100).round();
  }

  int get total => subtotal - discount;
}
