import 'package:firebase_core/firebase_core.dart';

/// What a Firestore error means to a person (sessions 35 and 36).
String describeError(Object error) {
  if (error is! FirebaseException) return 'Something went wrong.';
  return switch (error.code) {
    'permission-denied' => 'You don’t have access to this.',
    'failed-precondition' => 'This view isn’t ready yet. Please try again later.', // missing index
    'unavailable' => 'You’re offline. Showing what’s saved on this phone.',
    'resource-exhausted' => 'We’re very busy. Please try again in a minute.',
    _ => 'Something went wrong.',
  };
}