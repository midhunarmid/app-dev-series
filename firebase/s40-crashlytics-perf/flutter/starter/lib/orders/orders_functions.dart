import 'package:cloud_functions/cloud_functions.dart';

import 'order.dart';

enum CancelResult { cancelled, shipped, notFound, offline, failed }

enum PlaceResult { placed, outOfStock, offline, failed }

/// Calls a callable function by name. In the app it's FirebaseFunctions; in tests, a fake.
typedef Invoke = Future<Object?> Function(String name, Map<String, Object?> data,
    {bool limitedUseToken});

/// The decisions the app can't be trusted to make (session 38).
/// Screens get results, never FirebaseFunctionsException.
class OrdersFunctions {
  OrdersFunctions(this._invoke);

  /// The real thing: same region as the functions, or every call is not-found.
  factory OrdersFunctions.firebase(FirebaseFunctions functions) => OrdersFunctions(
        (name, data, {limitedUseToken = false}) async => (await functions
                .httpsCallable(name,
                    options: HttpsCallableOptions(limitedUseAppCheckToken: limitedUseToken))
                .call<Object?>(data))
            .data,
      );

  final Invoke _invoke;

  Future<CancelResult> cancel(String orderId) async {
    try {
      await _invoke('cancelOrder', {'orderId': orderId});
      return CancelResult.cancelled;
    } on FirebaseFunctionsException catch (e) {
      return switch (e.code) {
        'failed-precondition' => CancelResult.shipped,
        'not-found' => CancelResult.notFound,
        'unavailable' => CancelResult.offline,
        _ => CancelResult.failed,
      };
    }
  }

  /// IDs and quantities only: the server reads real prices. The order ID is made
  /// here, so a retry after a timeout can't create a second order.
  Future<PlaceResult> placeOrder(String orderId, List<OrderItem> items) async {
    try {
      await _invoke(
        'placeOrder',
        {
          'orderId': orderId,
          'items': [for (final i in items) {'productId': i.productId, 'qty': i.qty}],
        },
        limitedUseToken: true, // single-use App Check token (session 42)
      );
      return PlaceResult.placed;
    } on FirebaseFunctionsException catch (e) {
      return switch (e.code) {
        'failed-precondition' => PlaceResult.outOfStock,
        'unavailable' => PlaceResult.offline,
        _ => PlaceResult.failed,
      };
    }
  }
}

String describeCancel(CancelResult r) => switch (r) {
      CancelResult.cancelled => 'Order cancelled.',
      CancelResult.shipped => 'This order has already shipped.',
      CancelResult.notFound => 'We couldn’t find that order.',
      CancelResult.offline => 'You’re offline. Try again when you’re connected.',
      CancelResult.failed => 'Something went wrong. Please try again.',
    };
