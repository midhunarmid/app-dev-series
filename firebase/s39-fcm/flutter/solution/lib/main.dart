import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'auth/auth_repository.dart';
import 'cart/cart_store.dart';
import 'firebase/emulators.dart';
import 'firebase/options.dart';

/// Which Firebase project this build talks to. Dev by default (session 32):
/// forgetting the flag can never reach production.
///   flutter run                               -> dev (emulators in debug)
///   flutter build appbundle --dart-define=ENV=prod
const env = String.fromEnvironment('ENV', defaultValue: 'dev');

/// Background messages (session 39): top-level, kept in release builds, and with
/// its own Firebase, because it can run in a fresh isolate. Keep the work short.
@pragma('vm:entry-point')
Future<void> onBackgroundMessage(RemoteMessage message) async {
  await Firebase.initializeApp(options: optionsFor(env));
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: optionsFor(env));
  FirebaseMessaging.onBackgroundMessage(onBackgroundMessage);
  // Session 35: offline is built in; size the cache before the first call.
  FirebaseFirestore.instance.settings =
      const Settings(persistenceEnabled: true, cacheSizeBytes: 100 * 1024 * 1024);
  if (env == 'dev' && kDebugMode) await useEmulators();
  // Guests first (session 33): everyone can shop before they sign in.
  await AuthRepository(FirebaseAuth.instance, CartStore(FirebaseFirestore.instance)).ensureGuest();
  runApp(const ProviderScope(child: OrdersApp()));
}
