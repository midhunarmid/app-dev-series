import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../auth/auth_providers.dart';
import '../orders/firestore_errors.dart';
import '../orders/order.dart';
import '../orders/orders_providers.dart';

/// Reads the staff claim from the ID token (session 33). The rules check it too.
final isStaffProvider = FutureProvider.autoDispose<bool>((ref) async {
  final user = ref.watch(currentUserProvider).value;
  if (user == null || user.isAnonymous) return false;
  final token = await user.getIdTokenResult();
  return token.claims?['role'] == 'staff';
});

final onHoldProvider = StreamProvider.autoDispose<List<Order>>(
    (ref) => ref.watch(ordersRepositoryProvider).watchOnHold());

/// Session 36: staff see every order on hold, oldest first.
class StaffScreen extends ConsumerWidget {
  const StaffScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isStaff = ref.watch(isStaffProvider).value ?? false;
    return Scaffold(
      appBar: AppBar(title: const Text('On hold')),
      body: !isStaff
          ? const Center(child: Text('Staff only.'))
          : ref.watch(onHoldProvider).when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text(describeError(e))),
                data: (orders) => ListView(children: [
                  for (final o in orders)
                    ListTile(
                      title: Text('${o.number} · ${o.firstItemName}'),
                      subtitle: Text('Customer ${o.ownerId}'),
                      onTap: () => context.go('/orders/${o.id}'),
                    ),
                ]),
              ),
    );
  }
}