import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'auth/auth_controller.dart';
import 'router.dart';
import 'ui/theme.dart';

void main() => runApp(ProviderScope(child: OrdersApp(auth: AuthController())));

class OrdersApp extends StatefulWidget {
  const OrdersApp({super.key, required this.auth, this.initialLocation = '/orders'});
  final AuthController auth;
  final String initialLocation;

  @override
  State<OrdersApp> createState() => _OrdersAppState();
}

class _OrdersAppState extends State<OrdersApp> {
  // Created once, not on every build.
  late final GoRouter router = buildRouter(widget.auth, initialLocation: widget.initialLocation);

  @override
  void dispose() {
    router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
        title: 'Orders',
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        routerConfig: router,
      );
}