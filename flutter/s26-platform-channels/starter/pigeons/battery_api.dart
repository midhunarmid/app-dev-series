// Stretch goal (session 26, "Pigeon"): the same bridge, generated and type-safe.
//
//   dart pub add --dev pigeon
//   dart run pigeon --input pigeons/battery_api.dart
//
// Then implement the generated Kotlin interface `BatteryHostApi` in MainActivity:
//   BatteryHostApi.setUp(messenger, object : BatteryHostApi {
//       override fun getLevel(): BatteryLevel = BatteryLevel(percent = ..., charging = ...)
//   })
// and call `BatteryHostApi().getLevel()` from Dart. No strings, no maps, no casts.
//
// This file is excluded from analysis (see analysis_options.yaml) until pigeon is added.

import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(PigeonOptions(
  dartOut: 'lib/src/battery_api.g.dart',
  kotlinOut: 'android/app/src/main/kotlin/com/example/battery_bridge/BatteryApi.g.kt',
  kotlinOptions: KotlinOptions(package: 'com.example.battery_bridge'),
  swiftOut: 'ios/Runner/BatteryApi.g.swift',
))
class BatteryLevel {
  BatteryLevel({required this.percent, required this.charging});
  int percent;
  bool charging;
}

@HostApi()
abstract class BatteryHostApi {
  BatteryLevel getLevel();
}
