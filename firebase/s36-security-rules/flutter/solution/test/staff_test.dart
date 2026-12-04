import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orders_fire/orders/firestore_errors.dart';
import 'package:orders_fire/orders/orders_repository.dart';

void main() {
  test('staff see on-hold orders across customers, oldest first', () async {
    final db = FakeFirebaseFirestore();
    Future<void> put(String id, String owner, String status, int day) => db.doc('orders/$id').set({
          'ownerId': owner, 'number': id, 'status': status, 'items': [],
          'totalMinor': 0, 'currency': 'EUR', 'createdAt': DateTime.utc(2026, 1, day),
        });
    await put('B', 'bob', 'on_hold', 2);
    await put('A', 'alice', 'on_hold', 1);
    await put('C', 'alice', 'placed', 3);

    final held = await OrdersRepository(db).watchOnHold().first;
    expect(held.map((o) => o.number), ['A', 'B']);
  });

  test('permission errors read like English', () {
    expect(describeError(FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied')),
        'You don’t have access to this.');
  });
}