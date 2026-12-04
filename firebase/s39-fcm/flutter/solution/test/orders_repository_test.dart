import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orders_fire/orders/order.dart';
import 'package:orders_fire/orders/orders_repository.dart';

Future<void> seed(FakeFirebaseFirestore db, String owner, int count, {String status = 'placed'}) async {
  for (var i = 1; i <= count; i++) {
    await db.doc('orders/$owner-$i').set({
      'ownerId': owner,
      'number': 'A-$i',
      'status': status,
      'items': [{'productId': 'p_01', 'name': 'Tea', 'qty': 1, 'priceMinor': 500}],
      'totalMinor': 500,
      'currency': 'EUR',
      'createdAt': DateTime.utc(2026, 1, i),
    });
  }
}

void main() {
  setUpAll(FakeFirebaseFirestore.new);
  late FakeFirebaseFirestore db;
  late OrdersRepository repo;

  setUp(() {
    db = FakeFirebaseFirestore();
    repo = OrdersRepository(db);
  });

  test('newest first, and only mine', () async {
    await seed(db, 'alice', 3);
    await seed(db, 'bob', 2);
    final view = await repo.watchMine('alice').first;
    expect(view.orders.map((o) => o.number), ['A-3', 'A-2', 'A-1']);
  });

  test('filter by status', () async {
    await seed(db, 'alice', 2);
    await db.doc('orders/held').set({
      'ownerId': 'alice', 'number': 'A-9', 'status': 'on_hold', 'items': [],
      'totalMinor': 0, 'currency': 'EUR', 'createdAt': DateTime.utc(2026, 2, 1),
    });
    final view = await repo.watchByStatus('alice', OrderStatus.onHold).first;
    expect(view.orders.single.number, 'A-9');
  });

  test('pages continue after the cursor', () async {
    await seed(db, 'alice', 5);
    final first = await repo.page('alice', pageSize: 2);
    final second = await repo.page('alice', after: first.cursor, pageSize: 2);
    expect(first.orders.map((o) => o.number), ['A-5', 'A-4']);
    expect(second.orders.map((o) => o.number), ['A-3', 'A-2']);
  });

  test('checkout takes stock and creates the order, all or nothing', () async {
    await db.doc('products/p_01').set({'name': 'Green tea', 'priceMinor': 899, 'stock': 3});
    const item = OrderItem(productId: 'p_01', name: 'Green tea', qty: 2, priceMinor: 899);
    final id = await repo.placeOrder(uid: 'alice', items: [item]);

    expect((await db.doc('products/p_01').get()).data()!['stock'], 1);
    final order = (await db.doc('orders/$id').get()).data()!;
    expect(order['totalMinor'], 1798);
    expect(order['status'], 'placed');

    expect(() => repo.placeOrder(uid: 'alice', items: [item]), throwsA(isA<OutOfStock>()));
  });
}