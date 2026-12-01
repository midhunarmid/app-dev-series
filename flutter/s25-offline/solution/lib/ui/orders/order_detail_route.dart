import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/riverpod_orders.dart';
import 'order_detail.dart';

/// The page for /orders/:id. The ID comes from the URL, so this works from a tap,
/// a deep link, or a browser refresh. A bad ID shows "not found", never a crash.
class OrderDetailRoute extends ConsumerWidget {
  const OrderDetailRoute({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);
    final order = orders.value?.orders.where((o) => o.id == id).firstOrNull;
    return Scaffold(
      appBar: AppBar(title: Text(order?.number ?? 'Order')),
      body: switch (orders) {
        AsyncData() when order != null => OrderDetail(order: order),
        AsyncData() => Center(child: Text("We couldn't find order $id.")),
        AsyncError() => const Center(child: Text('Could not load orders')),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}
