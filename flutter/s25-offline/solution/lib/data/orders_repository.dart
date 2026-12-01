import '../model/order.dart';

/// The repository every screen talks to. Session 25 adds `watch()` and `refresh()`
/// so the offline-first version can stream from the database.
abstract class OrdersRepository {
  Future<List<Order>> orders();
  Future<Set<String>> favourites();
  Future<void> setFavourite(String id, {required bool favourite});

  /// Default: load once. The offline-first repository overrides this with a DB stream.
  Stream<OrdersView> watch() async* {
    final (orders, favs) = await (this.orders(), favourites()).wait;
    yield OrdersView(orders, favs);
  }

  /// Default: nothing to refresh. Returns an error message, or null on success.
  Future<String?> refresh() async => null;
}

class InMemoryOrdersRepository extends OrdersRepository {
  InMemoryOrdersRepository({List<Order>? orders, this.latency = const Duration(milliseconds: 400)})
      : _orders = orders ?? sampleOrders;

  final List<Order> _orders;
  final Duration latency;
  final _favs = <String>{};

  @override
  Future<List<Order>> orders() => Future.delayed(latency, () => _orders);

  @override
  Future<Set<String>> favourites() async => {..._favs};

  @override
  Future<void> setFavourite(String id, {required bool favourite}) async {
    favourite ? _favs.add(id) : _favs.remove(id);
  }
}

/// What the screen shows, whichever approach produced it.
final class OrdersView {
  const OrdersView(this.orders, this.favourites);
  final List<Order> orders;
  final Set<String> favourites;

  OrdersView withFavourite(String id, bool favourite) =>
      OrdersView(orders, favourite ? {...favourites, id} : ({...favourites}..remove(id)));

  @override
  bool operator ==(Object other) =>
      other is OrdersView &&
      other.orders.length == orders.length &&
      other.favourites.length == favourites.length &&
      other.favourites.containsAll(favourites);

  @override
  int get hashCode => Object.hash(orders.length, Object.hashAllUnordered(favourites));
}
