/// Session 19: idiomatic Dart. No `late`, no `!`, every switch exhaustive.
library;

import 'dart:async';
import 'dart:isolate';

/// Money as minor units. Never a double.
final class Money {
  const Money(this.minor, this.currency) : assert(minor >= 0);

  /// A named constructor instead of an overload (Dart has no overloading).
  const Money.zero(String currency) : this(0, currency);

  final int minor;
  final String currency;

  String format() => '$currency ${(minor / 100).toStringAsFixed(2)}';

  // Plain classes compare by identity. Money is a value, so give it value equality.
  @override
  bool operator ==(Object other) =>
      other is Money && other.minor == minor && other.currency == currency;

  @override
  int get hashCode => Object.hash(minor, currency);
}

enum OrderStatus { placed, shipped, delivered, processing }

/// Required named parameters, final fields: the compiler makes callers pass what matters.
final class Order {
  const Order({
    required this.id,
    required this.title,
    required this.total,
    this.status = OrderStatus.processing,
    this.note,
  });

  final String id;
  final String title;
  final Money total;
  final OrderStatus status;
  final String? note; // honestly optional

  bool get freeShipping => total.minor >= 5000;
}

/// A sealed state: the compiler knows every subtype.
sealed class OrdersState {
  const OrdersState();
}

final class Loading extends OrdersState {
  const Loading();
}

final class Loaded extends OrdersState {
  const Loaded(this.orders);
  final List<Order> orders;
}

final class Failed extends OrdersState {
  const Failed({required this.offline});
  final bool offline;
}

/// A switch expression with patterns. Add a subtype and this stops compiling.
String describe(OrdersState state) => switch (state) {
      Loading() => 'Loading…',
      Loaded(orders: []) => 'No orders yet',
      Loaded(:final orders) when orders.length == 1 => '1 order',
      Loaded(:final orders) => '${orders.length} orders',
      Failed(offline: true) => 'You are offline',
      Failed() => 'Something went wrong',
    };

/// Tolerant parsing with an if-case pattern: a bad shape returns null instead of throwing.
Order? parseOrder(Object? json) {
  if (json
      case {
        'id': final String id,
        'title': final String title,
        'total_minor': final int totalMinor,
        'currency': final String currency,
      } when totalMinor >= 0) {
    final note = json['note'];
    return Order(
      id: id,
      title: title,
      total: Money(totalMinor, currency),
      status: switch (json['status']) {
        'placed' => OrderStatus.placed,
        'shipped' => OrderStatus.shipped,
        'delivered' => OrderStatus.delivered,
        _ => OrderStatus.processing, // "on_hold" and anything new
      },
      note: note is String ? note : null,
    );
  }
  return null;
}

/// Records: two results without a Pair class.
(int count, Money total) summarise(List<Order> orders) {
  final currency = orders.isEmpty ? 'INR' : orders.first.total.currency;
  final sum = orders.fold<int>(0, (acc, o) => acc + o.total.minor);
  return (orders.length, Money(sum, currency));
}

/// Two futures in parallel with a record and `.wait`, with a time limit.
Future<(String, List<Order>)> loadDashboard(
  Future<String> Function() profile,
  Future<List<Order>> Function() orders, {
  Duration timeout = const Duration(seconds: 10),
}) =>
    (profile(), orders()).wait.timeout(timeout);

/// Heavy CPU work off the main isolate. Network and file I/O never need this.
Future<List<Order>> parseManyInBackground(List<Object?> raw) =>
    Isolate.run(() => [
          // `?expr` is a null-aware element: nulls (bad shapes) are skipped.
          for (final item in raw) ?parseOrder(item),
        ]);
