import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:nocturne/core/utils/format.dart';
import 'package:nocturne/data/models/venue.dart';
import 'package:nocturne/data/models/venue_table.dart';

/// Live table availability for one club / night / time slot.
///
/// The initial map is deterministic per (club, date, time). While [live],
/// it simulates other guests: a table is *held* for a few seconds, then either
/// reserved or released. Swap the timer for a socket/stream to go real-time;
/// the UI only listens to this ChangeNotifier.
class AvailabilityController extends ChangeNotifier {
  AvailabilityController({
    required this.club,
    required this.date,
    required this.time,
    required Set<String> yours,
    bool live = true,
  }) {
    final r = math.Random(stableHash('${club.id}|${date.year}-${date.month}-${date.day}|$time'));
    for (final t in club.tables) {
      if (yours.contains(t.id)) {
        _status[t.id] = TableStatus.yours;
      } else {
        _status[t.id] = r.nextDouble() < 0.38 ? TableStatus.reserved : TableStatus.available;
      }
    }
    if (live) _ticker = Timer.periodic(const Duration(seconds: 3), (_) => _tick());
  }

  final Club club;
  final DateTime date;
  final String time;
  final Map<String, TableStatus> _status = {};
  final Map<String, Timer> _holds = {};
  final math.Random _rnd = math.Random();
  Timer? _ticker;
  String? _locked;

  TableStatus statusOf(String id) => _status[id] ?? TableStatus.available;
  int get openCount => _status.values.where((s) => s == TableStatus.available).length;

  /// The table this user is currently holding is never taken by "others".
  void lock(String? id) => _locked = id;

  void _tick() {
    if (_rnd.nextDouble() > 0.65) return;
    final free = club.tables.where((t) => _status[t.id] == TableStatus.available && t.id != _locked).toList();
    if (free.isEmpty) return;
    final t = free[_rnd.nextInt(free.length)];
    _status[t.id] = TableStatus.held;
    notifyListeners();
    _holds[t.id]?.cancel();
    _holds[t.id] = Timer(Duration(seconds: 7 + _rnd.nextInt(6)), () {
      _holds.remove(t.id);
      _status[t.id] = _rnd.nextDouble() < 0.6 ? TableStatus.reserved : TableStatus.available;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    for (final t in _holds.values) {
      t.cancel();
    }
    super.dispose();
  }
}
