import 'package:firebase_core/firebase_core.dart';

/// Firebase options per environment.
///
/// `dev` is a demo- project: it exists only in the Emulator Suite, so it needs no
/// console, no billing, and can't leak anything. For real projects, run
/// `flutterfire configure --project=orders-dev --out=lib/firebase/options_dev.dart`
/// and return those options here instead.
FirebaseOptions optionsFor(String env) => switch (env) {
      'dev' => demoOptions,
      _ => throw UnsupportedError(
          'No options for "$env". Run flutterfire configure for that project.'),
    };

const demoOptions = FirebaseOptions(
  apiKey: 'demo-api-key-not-real',
  appId: '1:123456789000:android:0123456789abcdef',
  messagingSenderId: '123456789000',
  projectId: 'demo-orders',
  storageBucket: 'demo-orders.appspot.com',
);