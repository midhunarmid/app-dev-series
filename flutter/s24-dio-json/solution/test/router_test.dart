import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orders_app/auth/auth_controller.dart';
import 'package:orders_app/data/orders_repository.dart';
import 'package:orders_app/main.dart';
import 'package:orders_app/state/riverpod_orders.dart';
import 'package:orders_app/ui/login_screen.dart';
import 'package:orders_app/ui/profile_screen.dart';

Widget app(AuthController auth, String location) => ProviderScope(
      overrides: [
        ordersRepositoryProvider.overrideWithValue(InMemoryOrdersRepository(latency: Duration.zero)),
      ],
      child: OrdersApp(auth: auth, initialLocation: location),
    );

void main() {
  testWidgets('warm-up bug 2: a logged-out deep link goes to login, then to the order', (tester) async {
    final auth = AuthController();
    await tester.pumpWidget(app(auth, '/orders/1002'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);

    auth.logIn(); // notifies the router, which re-runs the redirect
    await tester.pumpAndSettle();
    expect(find.text('Ceramic mug'), findsWidgets);
    expect(find.text('A-1002'), findsWidgets);
  });

  testWidgets('warm-up bug 1: after logging out, account pages are unreachable', (tester) async {
    final auth = AuthController(loggedIn: true);
    await tester.pumpWidget(app(auth, '/profile'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(ProfileScreen), findsNothing);
  });

  testWidgets('a bad order id shows not found instead of crashing', (tester) async {
    await tester.pumpWidget(app(AuthController(loggedIn: true), '/orders/banana'));
    await tester.pumpAndSettle();
    expect(find.text("We couldn't find order banana."), findsOneWidget);
  });
}
