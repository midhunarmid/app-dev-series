/// Session 19 exercise: write a small, idiomatic Dart model.
///
/// You're done when `dart test` passes, `dart analyze` is clean, and the file has
/// no `late`, no `!`, and every switch is exhaustive.
library;

import 'dart:async';
import 'dart:isolate';

/// Money as minor units. Never a double.
final class Money {
  const Money(this.minor, this.currency);

  // TODO(1): add a named constructor Money.zero(String currency).
  // TODO(2): add value equality (== and hashCode). Plain classes compare by identity.

  final int minor;
  final String currency;

  String format() => '$currency ${(minor / 100).toStringAsFixed(2)}';
}

enum OrderStatus { placed, shipped, delivered, processing }

/// TODO(3): required named parameters and final fields.
/// `note` is optional on the server, so make it honestly nullable.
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
  final String? note;
}

/// TODO(4): make this a sealed class with three subtypes:
/// Loading, Loaded(List<Order> orders), Failed({required bool offline}).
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

/// TODO(5): a switch EXPRESSION with patterns. Expected strings are in the tests.
String describe(OrdersState state) => throw UnimplementedError();

/// TODO(6): parse with an if-case pattern. Return null for a bad shape; never throw.
/// Unknown statuses (like "on_hold") become OrderStatus.processing.
Order? parseOrder(Object? json) => throw UnimplementedError();

/// TODO(7): return a record (count, total).
(int count, Money total) summarise(List<Order> orders) => throw UnimplementedError();

/// TODO(8): run both futures in parallel with a record and `.wait`, plus a timeout.
Future<(String, List<Order>)> loadDashboard(
  Future<String> Function() profile,
  Future<List<Order>> Function() orders, {
  Duration timeout = const Duration(seconds: 10),
}) =>
    throw UnimplementedError();

/// TODO(9): parse a big list inside Isolate.run.
Future<List<Order>> parseManyInBackground(List<Object?> raw) {
  Isolate.current; // keep the import used until you write this
  throw UnimplementedError();
}
