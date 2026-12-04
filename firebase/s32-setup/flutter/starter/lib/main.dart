import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';

// Session 32 exercise: put this app on Firebase.
// TODO 1: flutter pub add firebase_core cloud_firestore
// TODO 2: lib/firebase/options.dart with optionsFor(env); dev = a demo- project
// TODO 3: WidgetsFlutterBinding.ensureInitialized(); await Firebase.initializeApp(...)
// TODO 4: in debug dev builds, point Firestore at the emulator (10.0.2.2:8080 on Android)
// TODO 5: replace the in-memory HelloRepository with Firestore (see hello_repository.dart)
const env = String.fromEnvironment('ENV', defaultValue: 'dev');

void main() {
  runApp(const ProviderScope(child: OrdersApp()));
}
