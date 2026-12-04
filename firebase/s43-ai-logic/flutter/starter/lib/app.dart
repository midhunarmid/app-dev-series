import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'auth/auth_providers.dart';
import 'hello/hello_providers.dart';
import 'push/push_service.dart';
import 'push/token_store.dart';
import 'router.dart';

final routerProvider = Provider<GoRouter>((ref) => buildRouter(
      ref.watch(firebaseAuthProvider),
      // Screen names, not paths with IDs: 'order_detail', not '/orders/Xq3k9'.
      observers: [FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance)],
    ));

final pushServiceProvider = Provider((ref) => PushService(
      FirebaseMessaging.instance,
      TokenStore(ref.watch(firestoreProvider)),
      ref.watch(routerProvider),
    ));

class OrdersApp extends ConsumerStatefulWidget {
  const OrdersApp({super.key});

  @override
  ConsumerState<OrdersApp> createState() => _OrdersAppState();
}

class _OrdersAppState extends ConsumerState<OrdersApp> {
  @override
  void initState() {
    super.initState();
    ref.read(pushServiceProvider).init(); // channels, foreground display, taps
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
        title: 'Orders',
        theme: ThemeData(colorSchemeSeed: Colors.deepOrange),
        routerConfig: ref.watch(routerProvider),
      );
}
