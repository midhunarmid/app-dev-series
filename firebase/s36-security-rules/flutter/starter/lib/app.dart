import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'auth/auth_providers.dart';
import 'router.dart';

final routerProvider = Provider<GoRouter>((ref) => buildRouter(ref.watch(firebaseAuthProvider)));

class OrdersApp extends ConsumerWidget {
  const OrdersApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
        title: 'Orders',
        theme: ThemeData(colorSchemeSeed: Colors.deepOrange),
        routerConfig: ref.watch(routerProvider),
      );
}