// cloud_firestore has its own Order (for index definitions); we use ours.
import 'package:cloud_firestore/cloud_firestore.dart' hide Order;

import 'order.dart';

/// Converting between Firestore documents and [Order] (session 34).
/// These are DTOs: tolerant when reading, exact when writing.
abstract final class OrderDoc {
  /// The fields the security rules allow on create (keep in sync with validNewOrder).
  static const createFields = {
    'ownerId', 'number', 'status', 'items', 'itemCount', 'totalMinor', 'currency', 'createdAt',
  };

  static Order fromFirestore(DocumentSnapshot<Map<String, dynamic>> snap, [SnapshotOptions? _]) {
    final d = snap.data() ?? const {};
    return Order(
      id: snap.id,
      ownerId: d['ownerId'] as String? ?? '',
      number: d['number'] as String? ?? '?',
      status: OrderStatus.fromWire(d['status'] as String?),
      items: [
        for (final i in (d['items'] as List? ?? const []).cast<Map<String, dynamic>>())
          OrderItem(
            productId: i['productId'] as String? ?? '',
            name: i['name'] as String? ?? '',
            qty: (i['qty'] as num?)?.toInt() ?? 0,
            priceMinor: (i['priceMinor'] as num?)?.toInt() ?? 0,
          ),
      ],
      totalMinor: (d['totalMinor'] as num?)?.toInt() ?? 0,
      currency: d['currency'] as String? ?? 'EUR',
      note: d['note'] as String?,
      eta: d['eta'] as String?,
      createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
      photoPaths: (d['photoPaths'] as List? ?? const []).cast<String>(),
    );
  }

  /// A new order, exactly as the rules expect it: server time, owner, status placed.
  static Map<String, Object?> toCreate(Order order) => {
        'ownerId': order.ownerId,
        'number': order.number,
        'status': OrderStatus.placed.wire,
        'items': [
          for (final i in order.items)
            {'productId': i.productId, 'name': i.name, 'qty': i.qty, 'priceMinor': i.priceMinor},
        ],
        'itemCount': order.items.length,
        'totalMinor': order.items.fold<int>(0, (total, i) => total + i.lineMinor),
        'currency': order.currency,
        'createdAt': FieldValue.serverTimestamp(),
      };

  /// `orders`, typed. Every query on it returns [Order]s.
  static CollectionReference<Order> collection(FirebaseFirestore db) =>
      db.collection('orders').withConverter<Order>(
            fromFirestore: fromFirestore,
            toFirestore: (order, _) => toCreate(order),
          );
}