import 'package:cloud_firestore/cloud_firestore.dart';

/// Session 32's first write: one small document, visible in the Emulator UI.
class HelloRepository {
  HelloRepository(this._db);
  final FirebaseFirestore _db;

  static const maxLength = 100; // the same limit the security rules enforce

  /// Returns an error message, or null if the message is fine.
  static String? validate(String message) {
    if (message.trim().isEmpty) return 'Say something first.';
    if (message.trim().length > maxLength) return 'Keep it under $maxLength characters.';
    return null;
  }

  Future<void> sayHello(String message) async {
    final error = validate(message);
    if (error != null) throw ArgumentError(error);
    await _db.collection('hello').add({
      'message': message.trim(),
      'at': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<String>> latest() => _db
      .collection('hello')
      .orderBy('at', descending: true)
      .limit(5)
      .snapshots()
      .map((snap) => [for (final d in snap.docs) d.data()['message'] as String]);
}