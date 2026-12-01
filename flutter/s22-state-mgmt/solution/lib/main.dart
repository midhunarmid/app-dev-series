import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/orders_repository.dart';
import 'state/orders_cubit.dart';
import 'ui/app_shell.dart';
import 'ui/orders/orders_screens.dart';
import 'ui/theme.dart';

/// Session 22: the same feature, two state-management approaches.
///   flutter run                                   -> Riverpod
///   flutter run --dart-define=STATE=cubit          -> Cubit
const _approach = String.fromEnvironment('STATE', defaultValue: 'riverpod');

void main() {
  final Widget ordersScreen = _approach == 'cubit'
      ? BlocProvider(
          create: (_) => OrdersCubit(InMemoryOrdersRepository())..load(),
          child: const CubitOrdersScreen(),
        )
      : const RiverpodOrdersScreen();
  runApp(ProviderScope(child: OrdersApp(ordersScreen: ordersScreen)));
}

class OrdersApp extends StatelessWidget {
  const OrdersApp({super.key, required this.ordersScreen});
  final Widget ordersScreen;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Orders',
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        home: AppShell(destinations: [
          Destination('Orders', Icons.receipt_long_outlined, ordersScreen),
          const Destination('Profile', Icons.person_outline, Center(child: Text('Profile'))),
        ]),
      );
}
