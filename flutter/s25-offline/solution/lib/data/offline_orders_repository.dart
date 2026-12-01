import 'package:drift/drift.dart' show Value;

import '../db/database.dart';
import '../model/order.dart';
import '../network/api_client.dart';
import '../network/result.dart';
import 'orders_repository.dart';

/// Session 25: offline-first. Widgets read the database; the network only writes into it.
/// Exactly session 16's architecture, with Drift instead of Room and Dio instead of Retrofit.
class OfflineOrdersRepository extends OrdersRepository {
  OfflineOrdersRepository(this._db, this._api);
  final AppDatabase _db;
  final OrdersApi _api;

  @override
  Stream<OrdersView> watch() => _db.watchAll().map((rows) => OrdersView(
        [for (final r in rows) _toDomain(r)],
        {for (final r in rows) if (r.isFavourite) r.id},
      ));

  @override
  Future<String?> refresh() async {
    switch (await guard(() => _api.orders())) {
      case Ok(:final value):
        await _db.replaceAll([
          for (final dto in value.items)
            if (dto.toDomain() case final o?) _toRow(o, favourite: dto.isFavourite),
        ]);
        return null;
      case Err(error: Offline()):
        return "You're offline. Showing saved orders.";
      case Err():
        return "Couldn't refresh. Showing saved orders.";
    }
  }

  @override
  Future<List<Order>> orders() async => (await watch().first).orders;

  @override
  Future<Set<String>> favourites() => _db.favouriteIds();

  @override
  Future<void> setFavourite(String id, {required bool favourite}) async {
    await _db.setFavourite(id, favourite: favourite); // the UI updates from the stream
    await guard(() => _api.setFavourite(id, favourite: favourite)); // best effort; outbox is session 16/18
  }

  static Order _toDomain(OrderRow r) => Order(
        id: r.id,
        number: r.number,
        title: r.title,
        status: OrderStatus.values.asNameMap()[r.status] ?? OrderStatus.processing,
        total: Money(r.totalMinor, r.currency),
        placedOn: r.placedOn,
        note: r.note,
      );

  static OrderRowsCompanion _toRow(Order o, {required bool favourite}) => OrderRowsCompanion.insert(
        id: o.id,
        number: o.number,
        title: o.title,
        status: o.status.name,
        totalMinor: o.total.minor,
        currency: o.total.currency,
        placedOn: o.placedOn,
        note: Value(o.note),
        isFavourite: Value(favourite),
      );
}
