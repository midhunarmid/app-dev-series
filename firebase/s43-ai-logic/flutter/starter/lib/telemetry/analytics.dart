import 'package:firebase_analytics/firebase_analytics.dart';

/// The event catalogue (session 41): every event the app can send, in one place.
/// snake_case names, Google's recommended names where they fit, no personal data.
sealed class AnalyticsEvent {
  const AnalyticsEvent(this.name);
  final String name;
  Map<String, Object> get params;
}

/// Google's recommended `purchase` event: revenue reports understand it.
class OrderPlaced extends AnalyticsEvent {
  const OrderPlaced({required this.itemCount, required this.valueMinor, required this.currency})
      : super('purchase');
  final int itemCount;
  final int valueMinor;
  final String currency;
  @override
  Map<String, Object> get params =>
      {'item_count': itemCount, 'value': valueMinor / 100, 'currency': currency};
}

class OrderCancelled extends AnalyticsEvent {
  const OrderCancelled(this.status) : super('order_cancelled');
  final String status;
  @override
  Map<String, Object> get params => {'order_status': status};
}

class ShippingAlertsEnabled extends AnalyticsEvent {
  const ShippingAlertsEnabled() : super('shipping_alerts_enabled');
  @override
  Map<String, Object> get params => const {};
}

abstract interface class Analytics {
  Future<void> log(AnalyticsEvent event);
}

class FirebaseAnalyticsTracker implements Analytics {
  FirebaseAnalyticsTracker(this._analytics);
  final FirebaseAnalytics _analytics;

  @override
  Future<void> log(AnalyticsEvent event) =>
      _analytics.logEvent(name: event.name, parameters: event.params);
}

/// Apply the user's consent choice (session 41). Ads signals are always denied here.
Future<void> applyConsent(FirebaseAnalytics analytics, {required bool analyticsAllowed}) async {
  await analytics.setConsent(
    analyticsStorageConsentGranted: analyticsAllowed,
    adStorageConsentGranted: false,
    adUserDataConsentGranted: false,
    adPersonalizationSignalsConsentGranted: false,
  );
  await analytics.setAnalyticsCollectionEnabled(analyticsAllowed);
}
