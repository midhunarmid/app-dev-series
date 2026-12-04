import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app.dart';
import '../assistant/assistant_button.dart';
import '../flags/flag_providers.dart';
import '../telemetry/analytics.dart';
import '../photos/photo_strip.dart';
import 'order.dart';
import 'orders_functions.dart';
import 'orders_providers.dart';
import 'orders_screen.dart';

class OrderDetailScreen extends ConsumerWidget {
  const OrderDetailScreen({super.key, required this.orderId});
  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref.watch(orderProvider(orderId));
    return Scaffold(
      appBar: AppBar(title: Text(order.value?.number ?? 'Order')),
      body: order.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Couldn’t load this order: $e')),
        data: (o) => o == null
            ? const Center(child: Text('No such order.'))
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(o.syncing ? 'Waiting to sync' : labelFor(o.status),
                      style: Theme.of(context).textTheme.titleMedium),
                  for (final item in o.items)
                    ListTile(
                      title: Text('${item.qty} × ${item.name}'),
                      trailing: Text(formatMoney(item.lineMinor, o.currency)),
                    ),
                  ListTile(
                    title: const Text('Total'),
                    trailing: Text(formatMoney(o.totalMinor, o.currency)),
                  ),
                  PhotoStrip(order: o),
                  AskAboutOrderButton(order: o),
                  if (o.status == OrderStatus.placed || o.status == OrderStatus.onHold)
                    // Ask for notification permission in context (session 39).
                    TextButton.icon(
                      icon: const Icon(Icons.notifications_active),
                      label: const Text('Tell me when it ships'),
                      onPressed: () async {
                        final ok = await ref.read(pushServiceProvider).registerDevice(o.ownerId);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text(ok ? 'We’ll let you know.' : 'Notifications are off.')));
                      },
                    ),
                  if (o.status == OrderStatus.placed || o.status == OrderStatus.onHold)
                    TextButton(
                      onPressed: () async {
                        final result = await ref.read(ordersFunctionsProvider).cancel(o.id);
                        if (result == CancelResult.cancelled) {
                          await ref.read(analyticsProvider).log(OrderCancelled(o.status.wire));
                        }
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context)
                            .showSnackBar(SnackBar(content: Text(describeCancel(result))));
                      },
                      child: const Text('Cancel order'),
                    ),
                  ListTile(
                    title: const Text('Note'),
                    subtitle: Text(o.note ?? 'No note'),
                    trailing: const Icon(Icons.edit),
                    onTap: () => _editNote(context, ref, o),
                  ),
                ],
              ),
      ),
    );
  }

  Future<void> _editNote(BuildContext context, WidgetRef ref, Order order) async {
    final controller = TextEditingController(text: order.note);
    final note = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delivery note'),
        content: TextField(controller: controller, maxLength: 500),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(context, controller.text), child: const Text('Save')),
        ],
      ),
    );
    // Don't await: offline, this completes when the write reaches the server.
    // The listener already shows the change, marked "Waiting to sync".
    if (note != null) ref.read(ordersRepositoryProvider).updateNote(order.id, note);
  }
}