import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orders_fire/orders/order.dart';
import 'package:orders_fire/orders/order_doc.dart';

void main() {
  // Creating a fake first makes FieldValue.serverTimestamp() produce fake values.
  setUpAll(FakeFirebaseFirestore.new);

  const order = Order(
    id: 'o1',
    ownerId: 'alice',
    number: 'A-1042',
    status: OrderStatus.placed,
    items: [
      OrderItem(productId: 'p_01', name: 'Green tea', qty: 2, priceMinor: 899),
      OrderItem(productId: 'p_03', name: 'Teapot', qty: 1, priceMinor: 2800),
    ],
    totalMinor: 0,
    currency: 'EUR',
  );

  test('a new order has exactly the fields the rules allow', () {
    expect(OrderDoc.toCreate(order).keys.toSet(), OrderDoc.createFields);
  });

  test('the total is computed from the items, in minor units', () {
    expect(OrderDoc.toCreate(order)['totalMinor'], 4598);
  });

  test('round trip through Firestore', () async {
    final db = FakeFirebaseFirestore();
    final ref = OrderDoc.collection(db).doc('o1');
    await ref.set(order);
    final read = (await ref.get()).data()!;
    expect(read.number, 'A-1042');
    expect(read.items.map((i) => i.name), ['Green tea', 'Teapot']);
    expect(read.totalMinor, 4598);
  });

  test('unknown statuses and missing fields don’t crash old apps', () async {
    final db = FakeFirebaseFirestore();
    await db.doc('orders/o2').set({'ownerId': 'alice', 'status': 'returned_to_sender'});
    final read = (await OrderDoc.collection(db).doc('o2').get()).data()!;
    expect(read.status, OrderStatus.unknown);
    expect(read.items, isEmpty);
    expect(read.note, isNull);
  });

  test('on_hold maps both ways', () {
    expect(OrderStatus.fromWire('on_hold'), OrderStatus.onHold);
    expect(OrderStatus.onHold.wire, 'on_hold');
  });

  test('money is formatted from cents', () => expect(formatMoney(4598, 'EUR'), '€45.98'));
}