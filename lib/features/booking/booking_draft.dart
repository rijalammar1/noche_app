import 'package:flutter/foundation.dart';
import 'package:nocturne/core/utils/format.dart';
import 'package:nocturne/data/models/booking.dart';
import 'package:nocturne/data/models/venue.dart';
import 'package:nocturne/data/models/venue_table.dart';

const kTimeSlots = ['20:00', '21:00', '22:00', '23:00', '00:00', '01:00'];

/// Clock times a guest can request for serving: arrival, then every 30 minutes
/// up to 3 hours later.
List<String> servingSlots(String arrival) => [
  for (var i = 0; i <= 6; i++) addMinutes(arrival, i * 30),
];

/// All state for one in-progress reservation.
class BookingDraft extends ChangeNotifier {
  BookingDraft({required this.club, DateTime? date})
    : _date = dateOnly(date ?? DateTime.now());
  final Club club;

  DateTime _date;
  String _time = '22:00';
  int _guests = 4;
  String _name = '';
  int _splitWays = 1; // 1 = one person pays; 2+ = split evenly
  String? _tableId, _drinksAt, _foodAt; // serving null = default after arrival
  final Map<String, int> _qty = {};
  Promotion? _promo;

  DateTime get date => _date;
  String get time => _time;
  int get guests => _guests;
  String get name => _name;
  bool get hasName => _name.trim().isNotEmpty;
  int get splitWays => _splitWays;
  String? get tableId => _tableId;
  Promotion? get promo => _promo;
  String get drinksAt => _drinksAt ?? addMinutes(_time, 30);
  String get foodAt => _foodAt ?? addMinutes(_time, 60);
  VenueTable? get table =>
      _tableId == null ? null : club.tables.firstWhere((t) => t.id == _tableId);
  int get minSpend => table?.minSpend ?? 0;

  void _set(VoidCallback change) {
    change();
    notifyListeners();
  }

  void setName(String v) => _set(() => _name = v);
  void setDate(DateTime d) => _set(() {
    _date = dateOnly(d);
    _tableId = null;
  });
  void setTime(String t) => _set(() {
    _time = t;
    _tableId = null;
    _drinksAt = _foodAt = null; // serving defaults follow the new arrival
  });
  void setGuests(int g) => _set(() {
    _guests = g.clamp(1, 12).toInt();
    final t = table;
    if (t != null && t.capacity < _guests) _tableId = null;
    if (_splitWays > _guests) _splitWays = _guests < 2 ? 1 : _guests;
  });
  void setSplitWays(int n) =>
      _set(() => _splitWays = _guests < 2 ? 1 : n.clamp(1, _guests).toInt());
  void selectTable(String? id) => _set(() => _tableId = id);
  void setDrinksAt(String t) => _set(() => _drinksAt = t);
  void setFoodAt(String t) => _set(() => _foodAt = t);
  void setPromo(Promotion? p) => _set(() => _promo = p);

  int qty(String id) => _qty[id] ?? 0;
  void add(String id) => _set(() => _qty[id] = qty(id) + 1);
  void remove(String id) => _set(() {
    final q = qty(id) - 1;
    if (q <= 0) {
      _qty.remove(id);
    } else {
      _qty[id] = q;
    }
  });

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

  /// The bill people actually settle: the larger of the order and the table minimum.
  int get billBase => total > minSpend ? total : minSpend;

  /// Each person's share, rounded up to the nearest Rp 1.000.
  int get perPerson => _splitWays <= 1
      ? billBase
      : ((billBase / _splitWays) / 1000).ceil() * 1000;
}
