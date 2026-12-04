import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'auth/auth_repository.dart';
import 'cart/cart_store.dart';
import 'firebase/app_check.dart';
import 'firebase/emulators.dart';
import 'firebase/options.dart';
import 'flags/feature_flags.dart';
import 'flags/flag_providers.dart';

/// Which Firebase project this build talks to. Dev by default (session 32):
/// forgetting the flag can never reach production.
///   flutter run                               -> dev (emulators in debug)
///   flutter build appbundle --dart-define=ENV=prod --obfuscate --split-debug-info=build/symbols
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
  await activateAppCheck(); // session 42: before any other Firebase call

  // Session 40: every uncaught error reaches Crashlytics. Off in debug builds.
  final crashlytics = FirebaseCrashlytics.instance;
  await crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode);
  FlutterError.onError = crashlytics.recordFlutterFatalError; // build, layout, paint
  PlatformDispatcher.instance.onError = (error, stack) {
    crashlytics.recordError(error, stack, fatal: true); // everything else, async too
    return true;
  };

  FirebaseMessaging.onBackgroundMessage(onBackgroundMessage);
  // Session 35: offline is built in; size the cache before the first call.
  FirebaseFirestore.instance.settings =
      const Settings(persistenceEnabled: true, cacheSizeBytes: 100 * 1024 * 1024);
  if (env == 'dev' && kDebugMode) await useEmulators();
  // Guests first (session 33): everyone can shop before they sign in.
  final user = await AuthRepository(FirebaseAuth.instance, CartStore(FirebaseFirestore.instance))
      .ensureGuest();
  await crashlytics.setUserIdentifier(user.uid); // opaque ID, never an email
  await crashlytics.setCustomKey('env', env);

  // Session 41: flags with safe defaults, then real-time updates.
  final config = await RemoteConfigSource.init(FirebaseRemoteConfig.instance);
  runApp(ProviderScope(
    overrides: [featureFlagsProvider.overrideWithValue(FeatureFlags(config))],
    child: const OrdersApp(),
  ));
}
