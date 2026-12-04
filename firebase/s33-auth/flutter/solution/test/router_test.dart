import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orders_fire/router.dart';

Future<String> landOn(WidgetTester tester, MockFirebaseAuth auth, String location) async {
  final router = buildRouter(auth, initialLocation: location);
  await tester.pumpWidget(ProviderScope(child: MaterialApp.router(routerConfig: router)));
  await tester.pump();
  return router.routerDelegate.currentConfiguration.uri.path;
}

void main() {
  testWidgets('guests are sent to login', (tester) async {
    final auth = MockFirebaseAuth(signedIn: true, mockUser: MockUser(isAnonymous: true, uid: 'guest-1'));
    expect(await landOn(tester, auth, '/account'), '/login');
  });

  testWidgets('signed-out users are sent to login', (tester) async {
    expect(await landOn(tester, MockFirebaseAuth(), '/account'), '/login');
  });
}