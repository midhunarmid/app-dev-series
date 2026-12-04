import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'account/account_screen.dart';
import 'auth/login_screen.dart';
import 'orders/order_detail_screen.dart';
import 'orders/orders_screen.dart';
import 'staff/staff_screen.dart';

/// The router guard from session 23, now driven by Firebase Auth (session 33).
/// Guests can browse and shop; /account needs a real account.
GoRouter buildRouter(
  FirebaseAuth auth, {
  String initialLocation = '/',
  List<NavigatorObserver> observers = const [], // e.g. Analytics screen views (session 41)
}) =>
    GoRouter(
      initialLocation: initialLocation,
      observers: observers,
      refreshListenable: StreamListenable(auth.authStateChanges()),
      redirect: (context, state) {
        final user = auth.currentUser;
        final signedIn = user != null && !user.isAnonymous;
        final private = state.matchedLocation.startsWith('/account');
        if (private && !signedIn) {
          return '/login?from=${Uri.encodeComponent(state.uri.toString())}';
        }
        return null;
      },
      routes: [
        GoRoute(path: '/', name: 'orders', builder: (_, _) => const OrdersScreen()),
        GoRoute(
          path: '/orders/:id',
          name: 'order_detail',
          builder: (_, state) => OrderDetailScreen(orderId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: '/login',
          name: 'login',
          builder: (_, state) => LoginScreen(from: state.uri.queryParameters['from']),
        ),
        GoRoute(path: '/account', name: 'account', builder: (_, _) => const AccountScreen()),
        GoRoute(path: '/staff', name: 'staff', builder: (_, _) => const StaffScreen()),
      ],
    );

/// Re-runs go_router's redirect whenever a stream emits.
class StreamListenable extends ChangeNotifier {
  StreamListenable(Stream<Object?> stream) {
    _sub = stream.listen((_) => notifyListeners());
  }
  late final StreamSubscription<Object?> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}