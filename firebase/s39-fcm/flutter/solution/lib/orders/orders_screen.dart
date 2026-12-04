import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../auth/auth_providers.dart';
import '../staff/staff_screen.dart';
import 'firestore_errors.dart';
import 'order.dart';
import 'orders_providers.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).value;
    final filter = ref.watch(statusFilterProvider);
    final orders = ref.watch(myOrdersProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('My orders'),
        actions: [
          if (ref.watch(isStaffProvider).value ?? false)
            IconButton(
              tooltip: 'On hold',
              icon: const Icon(Icons.support_agent),
              onPressed: () => context.go('/staff'),
            ),
          IconButton(
            tooltip: 'Account',
            icon: const Icon(Icons.person),
            onPressed: () => context.go('/account'),
          ),
        ],
      ),
      body: user == null || user.isAnonymous
          ? Center(
              child: TextButton(
                onPressed: () => context.go('/login'),
                child: const Text('Sign in to see your orders'),
              ),
            )
          : Column(
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(children: [
                    for (final status in [null, OrderStatus.placed, OrderStatus.onHold, OrderStatus.shipped])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(status == null ? 'All' : labelFor(status)),
                          selected: filter == status,
                          onSelected: (_) => ref.read(statusFilterProvider.notifier).set(status),
                        ),
                      ),
                  ]),
                ),
                Expanded(
                  child: orders.when(
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (e, _) => Center(child: Text(describeError(e))),
                    data: (view) => Column(children: [
                      if (view.offline)
                        const MaterialBanner(
                          content: Text('Offline. Showing saved orders.'),
                          actions: [SizedBox.shrink()],
                        ),
                      Expanded(
                        child: ListView.builder(
                          itemCount: view.orders.length,
                          itemBuilder: (_, i) => OrderRow(view.orders[i]),
                        ),
                      ),
                    ]),
                  ),
                ),
              ],
            ),
    );
  }
}

class OrderRow extends StatelessWidget {
  const OrderRow(this.order, {super.key});
  final Order order;

  @override
  Widget build(BuildContext context) => ListTile(
        key: ValueKey(order.id),
        title: Text('${order.number} · ${order.firstItemName}'),
        subtitle: Text(order.syncing ? 'Waiting to sync' : labelFor(order.status)),
        trailing: Text(formatMoney(order.totalMinor, order.currency)),
        onTap: () => context.go('/orders/${order.id}'),
      );
}

String labelFor(OrderStatus status) => switch (status) {
      OrderStatus.placed => 'Placed',
      OrderStatus.onHold => 'On hold',
      OrderStatus.shipped => 'Shipped',
      OrderStatus.delivered => 'Delivered',
      OrderStatus.cancelled => 'Cancelled',
      OrderStatus.unknown => 'Updating…',
    };