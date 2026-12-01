/// The domain model shared by every session from 21 onwards.
library;

enum OrderStatus { placed, shipped, delivered, cancelled, processing }

final class Money {
  const Money(this.minor, this.currency);
  final int minor;
  final String currency;

  String format() => '${currency == 'INR' ? '₹' : '$currency '}${(minor / 100).toStringAsFixed(2)}';

  @override
  bool operator ==(Object other) => other is Money && other.minor == minor && other.currency == currency;

  @override
  int get hashCode => Object.hash(minor, currency);
}

final class Order {
  const Order({
    required this.id,
    required this.number,
    required this.title,
    required this.status,
    required this.total,
    required this.placedOn,
    this.note,
  });

  final String id;
  final String number;
  final String title;
  final OrderStatus status;
  final Money total;
  final DateTime placedOn;
  final String? note;

  String get placedLabel => '${placedOn.day} ${_months[placedOn.month - 1]} ${placedOn.year}';

  static const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
}

/// Hard-coded data until session 24 brings in the network.
final List<Order> sampleOrders = [
  Order(id: '1001', number: 'A-1001', title: 'Assam tea, 500 g', status: OrderStatus.shipped,
      total: const Money(34900, 'INR'), placedOn: DateTime(2026, 11, 2), note: 'Leave at the door'),
  Order(id: '1002', number: 'A-1002', title: 'Ceramic mug', status: OrderStatus.placed,
      total: const Money(49900, 'INR'), placedOn: DateTime(2026, 11, 5)),
  Order(id: '1003', number: 'A-1003', title: 'Chai masala', status: OrderStatus.processing,
      total: const Money(19900, 'INR'), placedOn: DateTime(2026, 11, 7), note: 'Gift wrap'),
  Order(id: '1004', number: 'A-1004',
      title: 'Steel tumbler with a deliberately long product name to test truncation',
      status: OrderStatus.delivered, total: const Money(59900, 'INR'), placedOn: DateTime(2026, 10, 28)),
  for (var i = 5; i <= 30; i++)
    Order(
      id: '${1000 + i}',
      number: 'A-${1000 + i}',
      title: const ['Darjeeling tea', 'Tea strainer', 'Cardamom pods', 'Glass teapot', 'Honey, 1 kg'][i % 5],
      status: OrderStatus.values[i % 3],
      total: Money(9900 + (i * 3700) % 90000, 'INR'),
      placedOn: DateTime(2026, 10, 1 + i % 28),
    ),
];
