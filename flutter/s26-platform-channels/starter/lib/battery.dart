import 'package:flutter/services.dart';

/// Session 26 exercise. Hide the channels behind this class, like a repository.
class Battery {
  const Battery();

  // Channel names must match the Kotlin side exactly (reverse-domain style).
  static const _methods = MethodChannel('com.example.battery_bridge/battery');

  /// TODO(1): invoke 'getLevel' and return the percentage.
  /// TODO(2): return null on PlatformException (native error) and on
  ///          MissingPluginException (no handler: web, desktop, tests).
  Future<int?> level() async => _methods.invokeMethod<int>('getLevel');

  /// TODO(3): an EventChannel 'com.example.battery_bridge/charging' that streams bools.
  Stream<bool> get isCharging => const Stream.empty();
}