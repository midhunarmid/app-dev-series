import '../model/order.dart';
import '../network/api_client.dart';
import '../network/result.dart';
import 'orders_repository.dart';

enum CancelOutcome { cancelled, alreadyShipped, tryAgainOnline, failed }

/// Session 24: orders from the server. Errors become AppError in one place (guard),
/// and domain outcomes here. Session 25 adds a local database underneath.
class NetworkOrdersRepository implements OrdersRepository {
  NetworkOrdersRepository(this._api);
  final OrdersApi _api;
  Set<String> _favs = {};

  @override
  Future<List<Order>> orders() async {
    final r = await guard(() => _api.orders());
    switch (r) {
      case Ok(:final value):
        _favs = {for (final d in value.items) if (d.isFavourite) d.id};
        return [for (final d in value.items) ?d.toDomain()]; // drop unusable orders
      case Err(:final error):
        throw OrdersUnavailable(error);
    }
  }

  @override
  Future<Set<String>> favourites() async => _favs;

  @override
  Future<void> setFavourite(String id, {required bool favourite}) async {
    await guard(() => _api.setFavourite(id, favourite: favourite));
  }

  /// 409 means something to the user: "already shipped".
  Future<CancelOutcome> cancel(String id) async => switch (await guard(() => _api.cancel(id))) {
        Ok() => CancelOutcome.cancelled,
        Err(error: HttpError(status: 409)) => CancelOutcome.alreadyShipped,
        Err(error: Offline()) => CancelOutcome.tryAgainOnline,
        Err() => CancelOutcome.failed,
      };
}

class OrdersUnavailable implements Exception {
  const OrdersUnavailable(this.error);
  final AppError error;

  @override
  String toString() => switch (error) {
        Offline() => "You're offline. Is the mock server running?",
        Timeout() => 'That took too long. Pull to retry.',
        HttpError(:final status) => 'The server said $status.',
        Unexpected() => 'Something went wrong.',
      };
}
