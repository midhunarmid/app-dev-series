import 'dart:async';

/// Starter: an in-memory list. Session 32's exercise moves it to Firestore:
///   collection('hello').add({'message': ..., 'at': FieldValue.serverTimestamp()})
///   and latest() = orderBy('at', descending: true).limit(5).snapshots()
class HelloRepository {
  final _messages = <String>[];
  final _changes = StreamController<List<String>>.broadcast();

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
    _messages.insert(0, message.trim()); // TODO: write to Firestore instead
    _changes.add(_messages.take(5).toList());
  }

  Stream<List<String>> latest() async* {
    yield _messages.take(5).toList(); // TODO: a live Firestore query instead
    yield* _changes.stream;
  }
}
