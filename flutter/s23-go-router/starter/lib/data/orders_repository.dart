import '../model/order.dart';

/// The same repository for every state-management approach (session 22, "One feature").
/// Session 24 swaps this in-memory version for a network one.
abstract interface class OrdersRepository {
  Future<List<Order>> orders();
  Future<Set<String>> favourites();
  Future<void> setFavourite(String id, {required bool favourite});
}

class InMemoryOrdersRepository implements OrdersRepository {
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
