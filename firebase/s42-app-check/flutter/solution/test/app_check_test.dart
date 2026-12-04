import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orders_fire/firebase/app_check.dart';

void main() {
  test('release builds attest with Play Integrity and App Attest', () {
    expect(androidProvider(debug: false), isA<AndroidPlayIntegrityProvider>());
    expect(appleProvider(debug: false), isA<AppleAppAttestWithDeviceCheckFallbackProvider>());
  });

  test('the debug provider never ships in a release build', () {
    expect(androidProvider(debug: false), isNot(isA<AndroidDebugProvider>()));
    expect(appleProvider(debug: false), isNot(isA<AppleDebugProvider>()));
  });

  test('debug builds use the debug provider', () {
    expect(androidProvider(debug: true), isA<AndroidDebugProvider>());
  });
}
