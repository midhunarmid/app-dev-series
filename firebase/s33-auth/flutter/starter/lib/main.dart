import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'firebase/emulators.dart';
import 'firebase/options.dart';

/// Which Firebase project this build talks to. Dev by default (session 32):
/// forgetting the flag can never reach production.
///   flutter run                               -> dev (emulators in debug)
///   flutter build appbundle --dart-define=ENV=prod
const env = String.fromEnvironment('ENV', defaultValue: 'dev');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: optionsFor(env));
  if (env == 'dev' && kDebugMode) await useEmulators();
  runApp(const ProviderScope(child: OrdersApp()));
}