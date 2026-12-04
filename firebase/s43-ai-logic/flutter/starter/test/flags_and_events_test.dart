import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:orders_fire/flags/feature_flags.dart';
import 'package:orders_fire/telemetry/analytics.dart';

class FakeConfig implements ConfigSource {
  FakeConfig(this.values);
  final Map<String, Object> values;
  final _updates = StreamController<Set<String>>.broadcast();

  void flip(String key, Object value) {
    values[key] = value;
    _updates.add({key}); // as if someone changed it in the console
  }

  @override
  bool getBool(String key) => values[key] as bool? ?? false;
  @override
  int getInt(String key) => values[key] as int? ?? 0;
  @override
  String getString(String key) => values[key] as String? ?? '';
  @override
  Stream<Set<String>> get updates => _updates.stream;
}

void main() {
  test('the kill switch reaches an open screen', () async {
    final config = FakeConfig({...flagDefaults, 'new_checkout': true});
    final flags = FeatureFlags(config);
    final seen = <bool>[];
    final sub = flags.watchNewCheckout().listen(seen.add);
    await pumpEventQueue();

    config.flip('new_checkout', false);
    await pumpEventQueue();

    expect(seen, [true, false]);
    await sub.cancel();
  });

  test('a typo in the console can’t set a silly page size', () {
    expect(FeatureFlags(FakeConfig({'orders_page_size': 5000})).ordersPageSize, 50);
    expect(FeatureFlags(FakeConfig({'orders_page_size': 0})).ordersPageSize, 10);
  });

  test('new features are off by default', () {
    expect(flagDefaults['new_checkout'], isFalse);
    expect(flagDefaults['assistant_enabled'], isFalse);
  });

  test('events use recommended names and carry no personal data', () {
    const placed = OrderPlaced(itemCount: 2, valueMinor: 4598, currency: 'EUR');
    expect(placed.name, 'purchase');
    expect(placed.params, {'item_count': 2, 'value': 45.98, 'currency': 'EUR'});
    const events = <AnalyticsEvent>[placed, OrderCancelled('placed'), ShippingAlertsEnabled()];
    for (final e in events) {
      expect(e.name, matches(RegExp(r'^[a-z][a-z0-9_]{0,39}$')));
      expect(e.params.keys, isNot(anyOf(contains('email'), contains('name'), contains('address'))));
    }
  });
}
