import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'auth/auth_providers.dart';

/// Placeholder home: a guest can fill a cart. Orders arrive in session 35.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).value;
    final carts = ref.watch(cartStoreProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Orders'),
        actions: [
          IconButton(
            tooltip: 'Account',
            icon: const Icon(Icons.person),
            onPressed: () => context.go('/account'),
          ),
        ],
      ),
      body: user == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(user.isAnonymous ? 'Shopping as a guest' : 'Signed in as ${user.email}'),
                const SizedBox(height: 12),
                StreamBuilder<int>(
                  stream: carts.watchCount(user.uid),
                  builder: (_, snap) => Text('Cart: ${snap.data ?? 0} items'),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => carts.add(user.uid, 'p_01', 1),
                  child: const Text('Add green tea to cart'),
                ),
                if (user.isAnonymous)
                  TextButton(
                    onPressed: () => context.go('/login'),
                    child: const Text('Sign in to keep your cart'),
                  ),
              ],
            ),
    );
  }
}