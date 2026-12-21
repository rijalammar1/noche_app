const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];
const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

String monthName(DateTime d) => _months[d.month - 1];
String dayName(DateTime d) => _days[d.weekday - 1];
String dateLabel(DateTime d) => '${dayName(d)} ${d.day} ${monthName(d)}';
bool sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

String relativeDay(DateTime d) {
  final diff = dateOnly(d).difference(dateOnly(DateTime.now())).inDays;
  if (diff == 0) return 'Tonight';
  if (diff == 1) return 'Tomorrow';
  return dateLabel(d);
}

/// Indonesian rupiah, e.g. Rp 2.500.000
String money(int v) {
  final s = v.abs().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return '${v < 0 ? '-' : ''}Rp $b';
}

String moneyCompact(int v) {
  if (v >= 1000000) {
    final m = v / 1000000;
    final t = m == m.roundToDouble()
        ? m.round().toString()
        : m.toStringAsFixed(1).replaceAll('.', ',');
    return 'Rp $t jt';
  }
  if (v >= 1000) return 'Rp ${(v / 1000).round()} rb';
  return 'Rp $v';
}

String addMinutes(String hhmm, int add) {
  final p = hhmm.split(':');
  final total = (int.parse(p[0]) * 60 + int.parse(p[1]) + add) % 1440;
  final h = (total ~/ 60).toString().padLeft(2, '0');
  final m = (total % 60).toString().padLeft(2, '0');
  return '$h:$m';
}

int stableHash(String s) {
  var h = 2166136261;
  for (final c in s.codeUnits) {
    h = ((h ^ c) * 16777619) & 0x7fffffff;
  }
  return h;
}
