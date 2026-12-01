import 'package:flutter/material.dart';

import 'model/order.dart';
import 'ui/app_shell.dart';
import 'ui/orders/orders_page.dart';
import 'ui/theme.dart';

void main() => runApp(const OrdersApp());

class OrdersApp extends StatelessWidget {
  const OrdersApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Orders',
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        themeMode: ThemeMode.system,
        home: AppShell(destinations: [
          Destination('Orders', Icons.receipt_long_outlined, OrdersPage(orders: sampleOrders)),
          const Destination('Profile', Icons.person_outline, Center(child: Text('Profile'))),
        ]),
      );
}
