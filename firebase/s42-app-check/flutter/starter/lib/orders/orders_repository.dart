// cloud_firestore has its own Order (for index definitions); we use ours.
import 'package:cloud_firestore/cloud_firestore.dart' hide Order;

import 'order.dart';
import 'order_doc.dart';

class OutOfStock implements Exception {
  OutOfStock(this.productName);
  final String productName;
  @override
  String toString() => 'Out of stock: $productName';
}

/// What the list shows, including what hasn't reached the server yet.
class OrdersView {
  const OrdersView(this.orders, {this.offline = false});
  final List<Order> orders;
  final bool offline; // results came from the cache
}

class OrdersPage {
  const OrdersPage(this.orders, this.cursor);
  final List<Order> orders;
  final DocumentSnapshot<Order>? cursor; // null: no more pages
}

/// Firestore in the app (session 35). Screens see streams of [Order], never Firestore.
/// Runs and times an operation. The app passes a Performance trace; tests don't.
typedef Tracer = Future<T> Function<T>(String name, Future<T> Function() body);

Future<T> _untraced<T>(String name, Future<T> Function() body) => body();

class OrdersRepository {
  OrdersRepository(this._db, {Tracer trace = _untraced}) : _trace = trace; // ignore: prefer_initializing_formals
  final FirebaseFirestore _db;
  final Tracer _trace;

  CollectionReference<Order> get _orders => OrderDoc.collection(_db);

  /// The same condition the rules check (session 36): rules aren't filters.
  Query<Order> _mine(String uid) =>
      _orders.where('ownerId', isEqualTo: uid).orderBy('createdAt', descending: true);

  /// The first page, live, with sync state (session 35).
  Stream<OrdersView> watchMine(String uid, {int pageSize = 20}) => _mine(uid)
      .limit(pageSize)
      .snapshots(includeMetadataChanges: true)
      .map(_toView);

  /// Needs the composite index ownerId + status + createdAt (firestore.indexes.json).
  Stream<OrdersView> watchByStatus(String uid, OrderStatus status, {int pageSize = 20}) =>
      _orders
          .where('ownerId', isEqualTo: uid)
          .where('status', isEqualTo: status.wire)
          .orderBy('createdAt', descending: true)
          .limit(pageSize)
          .snapshots(includeMetadataChanges: true)
          .map(_toView);

  /// Staff only (custom claim role == 'staff'). Index: status + createdAt.
  Stream<List<Order>> watchOnHold({int pageSize = 50}) => _orders
      .where('status', isEqualTo: OrderStatus.onHold.wire)
      .orderBy('createdAt')
      .limit(pageSize)
      .snapshots()
      .map((s) => [for (final d in s.docs) d.data()]);

  Stream<Order?> watchOne(String id) =>
      _orders.doc(id).snapshots(includeMetadataChanges: true).map((d) =>
          d.data()?.copyWith(syncing: d.metadata.hasPendingWrites));

  /// Older orders, read once, with a cursor (not an offset).
  Future<OrdersPage> page(String uid, {DocumentSnapshot<Order>? after, int pageSize = 20}) async {
    var query = _mine(uid);
    if (after != null) query = query.startAfterDocument(after);
    final snap = await _trace('load_orders', () => query.limit(pageSize).get());
    return OrdersPage(
      [for (final d in snap.docs) d.data()],
      snap.docs.length < pageSize ? null : snap.docs.last,
    );
  }

  Future<void> updateNote(String orderId, String note) =>
      _db.doc('orders/$orderId').update({'note': note, 'updatedAt': FieldValue.serverTimestamp()});

  /// Place an order only if there's stock: all reads first, then all writes.
  /// Session 38 moves this to the placeOrder Cloud Function.
  Future<String> placeOrder({required String uid, required List<OrderItem> items}) async {
    final ref = _orders.doc(); // ID made locally: a retry writes the same document
    await _db.runTransaction((tx) async {
      for (final item in items) {
        final product = await tx.get(_db.doc('products/${item.productId}'));
        if (((product.data()?['stock'] as num?) ?? 0) < item.qty) throw OutOfStock(item.name);
      }
      for (final item in items) {
        tx.update(_db.doc('products/${item.productId}'), {'stock': FieldValue.increment(-item.qty)});
      }
      tx.set(ref, Order(
        id: ref.id,
        ownerId: uid,
        number: 'A-${ref.id.substring(ref.id.length - 6).toUpperCase()}',
        status: OrderStatus.placed,
        items: items,
        totalMinor: 0, // computed from the items in toCreate
        currency: 'EUR',
      ));
    });
    return ref.id;
  }

  OrdersView _toView(QuerySnapshot<Order> snap) => OrdersView(
        [for (final d in snap.docs) d.data().copyWith(syncing: d.metadata.hasPendingWrites)],
        offline: snap.metadata.isFromCache,
      );
}