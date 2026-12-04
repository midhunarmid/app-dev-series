import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../auth/auth_providers.dart';
import '../flags/flag_providers.dart';
import '../staff/staff_screen.dart';
import '../telemetry/analytics.dart';
import 'firestore_errors.dart';
import 'order.dart';
import 'orders_functions.dart';
import 'orders_providers.dart';
import 'orders_repository.dart';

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
      floatingActionButton: user == null || user.isAnonymous
          ? null
          : FloatingActionButton.extended(
              icon: const Icon(Icons.local_cafe),
              label: const Text('Order green tea'),
              onPressed: () => _quickOrder(context, ref, user.uid),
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

/// Session 41: the new checkout (placeOrder on the server) sits behind a flag.
/// Flip `new_checkout` off in the console and this falls back within seconds.
Future<void> _quickOrder(BuildContext context, WidgetRef ref, String uid) async {
  const item = OrderItem(productId: 'p_01', name: 'Green tea', qty: 1, priceMinor: 899);
  final newCheckout = ref.read(newCheckoutProvider).value ?? false;
  final messenger = ScaffoldMessenger.of(context);
  String message;
  if (newCheckout) {
    final orderId = 'o-${DateTime.now().microsecondsSinceEpoch}-$uid'.substring(0, 24);
    final result = await ref.read(ordersFunctionsProvider).placeOrder(orderId, const [item]);
    message = result == PlaceResult.placed ? 'Ordered (new checkout).' : 'Couldn’t order: ${result.name}';
  } else {
    try {
      await ref.read(ordersRepositoryProvider).placeOrder(uid: uid, items: const [item]);
      message = 'Ordered.';
    } on OutOfStock {
      message = 'Sorry, that’s out of stock.';
    }
  }
  if (message.startsWith('Ordered')) {
    await ref.read(analyticsProvider)
        .log(const OrderPlaced(itemCount: 1, valueMinor: 899, currency: 'EUR'));
  }
  messenger.showSnackBar(SnackBar(content: Text(message)));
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