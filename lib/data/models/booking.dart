enum BookingStatus { confirmed, cancelled }

class OrderLine {
  const OrderLine({
    required this.id,
    required this.name,
    required this.qty,
    required this.unitPrice,
    required this.isFood,
  });
  final String id, name;
  final int qty, unitPrice;
  final bool isFood;
  int get total => qty * unitPrice;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'qty': qty,
    'unitPrice': unitPrice,
    'isFood': isFood,
  };

  factory OrderLine.fromJson(Map<String, dynamic> j) => OrderLine(
    id: j['id'] as String,
    name: j['name'] as String,
    qty: j['qty'] as int,
    unitPrice: j['unitPrice'] as int,
    isFood: j['isFood'] as bool,
  );
}

class Booking {
  const Booking({
    required this.id,
    required this.code,
    required this.clubId,
    required this.clubName,
    required this.tableId,
    required this.tableTitle,
    required this.name,
    required this.date,
    required this.time,
    required this.guests,
    required this.splitWays,
    required this.order,
    required this.minSpend,
    required this.subtotal,
    required this.discount,
    required this.createdAt,
    this.drinksServing,
    this.foodServing,
    this.promoTitle,
    this.status = BookingStatus.confirmed,
  });

  final String id, code, clubId, clubName, tableId, tableTitle, name, time;
  final DateTime date, createdAt;
  final int guests, minSpend, subtotal, discount;

  /// 1 = one person pays the whole bill; 2+ = the bill is split evenly.
  final int splitWays;
  final List<OrderLine> order;

  /// Requested serving times (HH:mm); null when nothing of that kind was ordered.
  final String? drinksServing, foodServing, promoTitle;
  final BookingStatus status;

  int get total => subtotal - discount;

  /// Late slots (00:00–05:59) belong to the previous calendar night.
  DateTime get startsAt {
    final p = time.split(':');
    final h = int.parse(p[0]);
    final base = DateTime(date.year, date.month, date.day, h, int.parse(p[1]));
    return h < 6 ? base.add(const Duration(days: 1)) : base;
  }

  bool get isUpcoming =>
      status == BookingStatus.confirmed &&
      startsAt.add(const Duration(hours: 4)).isAfter(DateTime.now());

  Booking copyWith({BookingStatus? status}) => Booking(
    id: id,
    code: code,
    clubId: clubId,
    clubName: clubName,
    tableId: tableId,
    tableTitle: tableTitle,
    name: name,
    date: date,
    time: time,
    guests: guests,
    splitWays: splitWays,
    order: order,
    minSpend: minSpend,
    subtotal: subtotal,
    discount: discount,
    createdAt: createdAt,
    drinksServing: drinksServing,
    foodServing: foodServing,
    promoTitle: promoTitle,
    status: status ?? this.status,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'code': code,
    'clubId': clubId,
    'clubName': clubName,
    'tableId': tableId,
    'tableTitle': tableTitle,
    'name': name,
    'date': date.toIso8601String(),
    'time': time,
    'guests': guests,
    'splitWays': splitWays,
    'order': order.map((e) => e.toJson()).toList(),
    'minSpend': minSpend,
    'subtotal': subtotal,
    'discount': discount,
    'createdAt': createdAt.toIso8601String(),
    'drinksServing': drinksServing,
    'foodServing': foodServing,
    'promoTitle': promoTitle,
    'status': status.name,
  };

  /// Older saved reservations have no name / split info, so those default safely.
  factory Booking.fromJson(Map<String, dynamic> j) => Booking(
    id: j['id'] as String,
    code: j['code'] as String,
    clubId: j['clubId'] as String,
    clubName: j['clubName'] as String,
    tableId: j['tableId'] as String,
    tableTitle: j['tableTitle'] as String,
    name: j['name'] as String? ?? 'Guest',
    date: DateTime.parse(j['date'] as String),
    time: j['time'] as String,
    guests: j['guests'] as int,
    splitWays: j['splitWays'] as int? ?? 1,
    order: [
      for (final o in (j['order'] as List))
        OrderLine.fromJson(Map<String, dynamic>.from(o as Map)),
    ],
    minSpend: j['minSpend'] as int,
    subtotal: j['subtotal'] as int,
    discount: j['discount'] as int,
    createdAt: DateTime.parse(j['createdAt'] as String),
    drinksServing: j['drinksServing'] as String?,
    foodServing: j['foodServing'] as String?,
    promoTitle: j['promoTitle'] as String?,
    status: BookingStatus.values.byName(j['status'] as String),
  );
}
