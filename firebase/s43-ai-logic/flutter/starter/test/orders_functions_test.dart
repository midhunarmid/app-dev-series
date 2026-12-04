import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orders_fire/orders/order.dart';
import 'package:orders_fire/orders/orders_functions.dart';

OrdersFunctions failingWith(String code) => OrdersFunctions(
    (name, data, {limitedUseToken = false}) => throw FirebaseFunctionsException(message: code, code: code));

void main() {
  test('a shipped order says so, instead of failing', () async {
    expect(await failingWith('failed-precondition').cancel('o1'), CancelResult.shipped);
    expect(describeCancel(CancelResult.shipped), 'This order has already shipped.');
  });

  test('offline and unknown errors map to results', () async {
    expect(await failingWith('unavailable').cancel('o1'), CancelResult.offline);
    expect(await failingWith('internal').cancel('o1'), CancelResult.failed);
  });

  test('placeOrder sends IDs and quantities only, with a single-use token', () async {
    late Map<String, Object?> sent;
    late bool limited;
    final functions = OrdersFunctions((name, data, {limitedUseToken = false}) async {
      sent = data;
      limited = limitedUseToken;
      return {'status': 'placed'};
    });
    const item = OrderItem(productId: 'p_01', name: 'Green tea', qty: 2, priceMinor: 899);

    expect(await functions.placeOrder('client-made-1', [item]), PlaceResult.placed);
    expect(sent, {
      'orderId': 'client-made-1',
      'items': [{'productId': 'p_01', 'qty': 2}],
    });
    expect(limited, isTrue);
  });

  test('out of stock is a precondition', () async {
    expect(await failingWith('failed-precondition').placeOrder('x', const []), PlaceResult.outOfStock);
  });
}
