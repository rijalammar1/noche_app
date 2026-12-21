import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:nocturne/core/utils/format.dart';
import 'package:nocturne/data/models/booking.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BookingStore {
  BookingStore(this._prefs);
  final SharedPreferences _prefs;
  static const _key = 'bookings_v1';

  List<Booking> read() {
    final raw = _prefs.getString(_key);
    if (raw == null) return [];
    try {
      return [
        for (final e in jsonDecode(raw) as List)
          Booking.fromJson(Map<String, dynamic>.from(e as Map)),
      ];
    } catch (_) {
      return [];
    }
  }

  Future<void> write(List<Booking> items) =>
      _prefs.setString(_key, jsonEncode(items.map((b) => b.toJson()).toList()));
}

class BookingsController extends ChangeNotifier {
  BookingsController(this._store);
  final BookingStore _store;
  List<Booking> _items = [];

  List<Booking> get items => _items;
  List<Booking> get upcoming =>
      _items.where((b) => b.isUpcoming).toList()
        ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
  List<Booking> get past =>
      _items.where((b) => !b.isUpcoming).toList()
        ..sort((a, b) => b.startsAt.compareTo(a.startsAt));

  Future<void> load() async {
    _items = _store.read();
    notifyListeners();
  }

  Future<void> add(Booking b) async {
    _items = [b, ..._items];
    notifyListeners();
    await _store.write(_items);
  }

  Future<void> cancel(String id) async {
    _items = [
      for (final b in _items)
        b.id == id ? b.copyWith(status: BookingStatus.cancelled) : b,
    ];
    notifyListeners();
    await _store.write(_items);
  }

  Set<String> bookedTables({
    required String clubId,
    required DateTime date,
    required String time,
  }) => {
    for (final b in _items)
      if (b.status == BookingStatus.confirmed &&
          b.clubId == clubId &&
          sameDay(b.date, date) &&
          b.time == time)
        b.tableId,
  };
}
