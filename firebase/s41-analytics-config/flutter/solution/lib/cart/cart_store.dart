import 'package:cloud_firestore/cloud_firestore.dart';

/// The guest's cart lives under their uid (users/{uid}/cart/{productId}).
class CartStore {
  CartStore(this._db);
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _cart(String uid) =>
      _db.collection('users/$uid/cart');

  Future<Map<String, int>> load(String uid) async {
    final snap = await _cart(uid).get();
    return {for (final d in snap.docs) d.id: (d.data()['qty'] as num).toInt()};
  }

  Future<void> add(String uid, String productId, int qty) =>
      _cart(uid).doc(productId).set({'qty': FieldValue.increment(qty)}, SetOptions(merge: true));

  /// Adds the guest's items to an existing account's cart.
  Future<void> mergeInto(String uid, Map<String, int> items) async {
    final batch = _db.batch();
    items.forEach((productId, qty) => batch.set(
        _cart(uid).doc(productId), {'qty': FieldValue.increment(qty)}, SetOptions(merge: true)));
    await batch.commit();
  }

  Stream<int> watchCount(String uid) =>
      _cart(uid).snapshots().map((s) => s.docs.fold(0, (n, d) => n + (d.data()['qty'] as num).toInt()));
}