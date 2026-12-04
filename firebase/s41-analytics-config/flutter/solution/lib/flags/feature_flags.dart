import 'dart:async';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';

/// Safe defaults: correct on their own, even if the server is never reached.
const flagDefaults = <String, Object>{
  'new_checkout': false,
  'orders_page_size': 20,
  'assistant_enabled': false,
  'assistant_model': 'gemini-2.5-flash',
};

/// Where flag values come from. Remote Config in the app; a fake in tests.
abstract interface class ConfigSource {
  bool getBool(String key);
  int getInt(String key);
  String getString(String key);

  /// Emits the changed keys after new values have been activated.
  Stream<Set<String>> get updates;
}

/// Remote Config with real-time updates: the kill switch reaches running apps in seconds.
class RemoteConfigSource implements ConfigSource {
  RemoteConfigSource(this._rc);
  final FirebaseRemoteConfig _rc;

  static Future<RemoteConfigSource> init(FirebaseRemoteConfig rc) async {
    await rc.setDefaults(flagDefaults);
    await rc.setConfigSettings(RemoteConfigSettings(
      fetchTimeout: const Duration(seconds: 10),
      // The default is 12 hours: half of the warm-up's delay.
      minimumFetchInterval: kDebugMode ? Duration.zero : const Duration(hours: 1),
    ));
    try {
      await rc.fetchAndActivate();
    } catch (_) {
      // Offline or throttled: the defaults (or last values) are still correct.
    }
    return RemoteConfigSource(rc);
  }

  @override
  bool getBool(String key) => _rc.getBool(key);
  @override
  int getInt(String key) => _rc.getInt(key);
  @override
  String getString(String key) => _rc.getString(key);

  @override
  Stream<Set<String>> get updates => _rc.onConfigUpdated.asyncMap((update) async {
        await _rc.activate(); // fetched values only become visible when activated
        return update.updatedKeys;
      });
}

/// One typed class for every flag (session 41). No string keys in screens.
class FeatureFlags {
  FeatureFlags(this._source);
  final ConfigSource _source;

  bool get newCheckout => _source.getBool('new_checkout');
  int get ordersPageSize => _source.getInt('orders_page_size').clamp(10, 50); // config is input
  bool get assistantEnabled => _source.getBool('assistant_enabled');
  String get assistantModel => _source.getString('assistant_model');

  /// Open screens react when the flag flips: the warm-up's kill switch.
  Stream<bool> watchNewCheckout() => _watch(() => newCheckout);
  Stream<bool> watchAssistantEnabled() => _watch(() => assistantEnabled);

  /// The current value now, then again after every update. Cancelling stops listening.
  Stream<T> _watch<T>(T Function() read) {
    StreamSubscription<Set<String>>? updates;
    late final StreamController<T> controller;
    controller = StreamController<T>(
      onListen: () {
        controller.add(read());
        updates = _source.updates.listen((_) => controller.add(read()));
      },
      onCancel: () => updates?.cancel(),
    );
    return controller.stream;
  }
}
