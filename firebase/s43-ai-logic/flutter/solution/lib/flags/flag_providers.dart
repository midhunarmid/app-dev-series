import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../telemetry/analytics.dart';
import 'feature_flags.dart';

/// Created in main() once Remote Config has its defaults, then overridden in.
final featureFlagsProvider = Provider<FeatureFlags>(
    (ref) => throw UnimplementedError('Override featureFlagsProvider in main().'));

/// Re-emits when the flag flips in the console (real-time Remote Config).
final newCheckoutProvider =
    StreamProvider<bool>((ref) => ref.watch(featureFlagsProvider).watchNewCheckout());

final analyticsProvider =
    Provider<Analytics>((ref) => FirebaseAnalyticsTracker(FirebaseAnalytics.instance));
