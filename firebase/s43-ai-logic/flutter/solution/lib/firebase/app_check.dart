import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart';

/// Debug providers in debug builds only; real attestation in release (session 42).
/// The debug provider logs a token to register in the console under App Check.
AndroidAppCheckProvider androidProvider({required bool debug}) =>
    debug ? const AndroidDebugProvider() : const AndroidPlayIntegrityProvider();

AppleAppCheckProvider appleProvider({required bool debug}) =>
    debug ? const AppleDebugProvider() : const AppleAppAttestWithDeviceCheckFallbackProvider();

/// Call right after Firebase.initializeApp, before any other Firebase call,
/// so the very first requests carry a token.
Future<void> activateAppCheck({bool debug = kDebugMode}) => FirebaseAppCheck.instance.activate(
      providerAndroid: androidProvider(debug: debug),
      providerApple: appleProvider(debug: debug),
    );
