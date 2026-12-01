import 'dart:developer';

import 'package:flutter/services.dart';

/// Hides the channels from the rest of the app, like a repository (session 26).
class Battery {
  const Battery();

  static const _methods = MethodChannel('com.example.battery_bridge/battery');
  static const _events = EventChannel('com.example.battery_bridge/charging');

  /// The battery level as a percentage, or null if this platform can't tell us.
  Future<int?> level() async {
    try {
      return await _methods.invokeMethod<int>('getLevel');
    } on PlatformException catch (e) {
      log('battery unavailable: ${e.code} ${e.message}');
      return null; // the native side reported an error
    } on MissingPluginException {
      return null; // no handler on this platform (web, desktop, a test)
    }
  }

  /// Listening starts the native receiver; cancelling stops it (onListen / onCancel).
  Stream<bool> get isCharging =>
      _events.receiveBroadcastStream().map((event) => event as bool).distinct();
}
