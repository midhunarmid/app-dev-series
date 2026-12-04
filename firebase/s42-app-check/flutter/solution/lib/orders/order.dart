/// The orders app's domain model (session 34). Screens use these, never raw maps.
library;

enum OrderStatus {
  placed,
  onHold,
  shipped,
  delivered,
  cancelled,
  unknown; // a status this app version doesn't know yet

  static OrderStatus fromWire(String? value) => switch (value) {
        'placed' => placed,
        'on_hold' => onHold,
        'shipped' => shipped,
        'delivered' => delivered,
        'cancelled' => cancelled,
        _ => unknown, // tolerant: old apps live for years
      };

  String get wire => switch (this) {
        onHold => 'on_hold',
        _ => name,
      };
}

class OrderItem {
  const OrderItem({
    required this.productId,
    required this.name,
    required this.qty,
    required this.priceMinor,
  });

  final String productId;
  final String name; // a snapshot: the name when ordered
  final int qty;
  final int priceMinor; // a snapshot: the price when ordered, in cents

  int get lineMinor => qty * priceMinor;
}

class Order {
  const Order({
    required this.id,
    required this.ownerId,
    required this.number,
    required this.status,
    required this.items,
    required this.totalMinor,
    required this.currency,
    this.note,
    this.eta,
    this.createdAt,
    this.photoPaths = const [],
    this.syncing = false,
  });

  final String id;
  final String ownerId;
  final String number; // what customers see; not the document ID
  final OrderStatus status;
  final List<OrderItem> items; // embedded: bounded, always shown together
  final int totalMinor;
  final String currency;
  final String? note;
  final String? eta; // ISO date, only when the carrier gave one
  final DateTime? createdAt; // null until the server has set it
  final List<String> photoPaths;
  final bool syncing; // local changes not yet on the server (session 35)

  int get itemCount => items.length;

  String get firstItemName => items.isEmpty ? '' : items.first.name;

  Order copyWith({bool? syncing, OrderStatus? status}) => Order(
        id: id,
        ownerId: ownerId,
        number: number,
        status: status ?? this.status,
        items: items,
        totalMinor: totalMinor,
        currency: currency,
        note: note,
        eta: eta,
        createdAt: createdAt,
        photoPaths: photoPaths,
        syncing: syncing ?? this.syncing,
      );
}

String formatMoney(int minor, String currency) {
  final symbol = switch (currency) { 'EUR' => '€', 'GBP' => '£', 'USD' => r'$', _ => '' };
  return '$symbol${(minor / 100).toStringAsFixed(2)}';
}