import 'package:nocturne/core/utils/format.dart';
import 'package:nocturne/data/models/event.dart';
import 'package:nocturne/data/models/venue.dart';

class Catalog {
  Catalog({required this.clubs, required this.djs, required this.events});
  final List<Club> clubs;
  final List<DjProfile> djs;
  final List<EventItem> events; // sorted by date

  Club club(String id) => clubs.firstWhere((c) => c.id == id);
  DjProfile dj(String id) => djs.firstWhere((d) => d.id == id);
  String djNames(EventItem e) => e.djIds.map((i) => dj(i).name).join(', ');
  List<EventItem> eventsAt(String clubId) => events.where((e) => e.clubId == clubId).toList();

  EventItem? eventOn(String clubId, DateTime day) {
    for (final e in events) {
      if (e.clubId == clubId && sameDay(e.date, day)) return e;
    }
    return null;
  }

  EventItem get heroEvent {
    for (final e in events) {
      if (sameDay(e.date, DateTime.now())) return e;
    }
    return events.first;
  }
}
