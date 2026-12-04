import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

/// Point every SDK at the local emulators (session 32).
/// Call once, before any other call to each product. Debug builds only.
Future<void> useEmulators() async {
  final host = emulatorHost();
  await FirebaseAuth.instance.useAuthEmulator(host, 9099);
  FirebaseFirestore.instance.useFirestoreEmulator(host, 8080);
  await FirebaseStorage.instance.useStorageEmulator(host, 9199);
  FirebaseFunctions.instanceFor(region: 'europe-west1').useFunctionsEmulator(host, 5001);
}

/// The Android emulator reaches your laptop at 10.0.2.2; everything else at localhost.
/// A real phone over USB: `adb reverse tcp:8080 tcp:8080`, then use localhost.
String emulatorHost() =>
    defaultTargetPlatform == TargetPlatform.android ? '10.0.2.2' : 'localhost';