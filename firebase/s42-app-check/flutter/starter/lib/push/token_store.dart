import 'package:cloud_firestore/cloud_firestore.dart' hide Order;

/// Push tokens live under the user: users/{uid}/tokens/{token} (session 39).
/// The token is the document ID, so saving it twice is the same write.
class TokenStore {
  TokenStore(this._db);
  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _doc(String uid, String token) =>
      _db.doc('users/$uid/tokens/$token');

  /// Also refreshes updatedAt, so the server can prune tokens unused for months.
  Future<void> save(String uid, String token) => _doc(uid, token).set({
        'platform': 'flutter',
        'updatedAt': FieldValue.serverTimestamp(),
      });

  /// On sign-out: this phone stops getting their notifications.
  Future<void> delete(String uid, String token) => _doc(uid, token).delete();
}
