import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'auth/auth_controller.dart';
import 'ui/app_shell.dart';
import 'ui/login_screen.dart';
import 'ui/orders/order_detail_route.dart';
import 'ui/orders/orders_screens.dart';
import 'ui/profile_screen.dart';

/// A factory that takes its dependencies, so tests can pass a fake auth (session 23, "Testing").
GoRouter buildRouter(AuthController auth, {String initialLocation = '/orders'}) => GoRouter(
      initialLocation: initialLocation,
      refreshListenable: auth, // re-run redirect when auth changes
      redirect: (context, state) {
        final loggedIn = auth.isLoggedIn;
        final goingToLogin = state.matchedLocation == '/login';
        if (!loggedIn && !goingToLogin) {
          // Remember where they were going, so a deep link survives the login detour.
          return Uri(path: '/login', queryParameters: {'from': state.uri.toString()}).toString();
        }
        if (loggedIn && goingToLogin) {
          return state.uri.queryParameters['from'] ?? '/orders';
        }
        return null;
      },
      routes: [
        GoRoute(path: '/login', builder: (_, _) => LoginScreen(auth: auth)),
        // Each tab keeps its own stack (session 23, "Shell routes").
        StatefulShellRoute.indexedStack(
          builder: (_, _, shell) => AppShell(shell: shell),
          branches: [
            StatefulShellBranch(routes: [
              GoRoute(
                path: '/orders',
                builder: (_, _) => const RiverpodOrdersScreen(),
                routes: [
                  // /orders/1002: a sub-route, so `go` builds orders -> detail and back goes up.
                  GoRoute(
                    path: ':id',
                    builder: (_, state) => OrderDetailRoute(id: state.pathParameters['id']!),
                  ),
                ],
              ),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(path: '/profile', builder: (_, _) => ProfileScreen(auth: auth)),
            ]),
          ],
        ),
      ],
      errorBuilder: (_, state) => Scaffold(
        appBar: AppBar(title: const Text('Not found')),
        body: Center(child: Text('Nothing at ${state.uri}')),
      ),
    );
