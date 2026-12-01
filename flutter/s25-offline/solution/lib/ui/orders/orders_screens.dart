import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/orders_cubit.dart';
import '../../state/riverpod_orders.dart';
import 'orders_page.dart';

/// Version A: Riverpod. watch in build, read in callbacks, switch on AsyncValue.
class RiverpodOrdersScreen extends ConsumerWidget {
  const RiverpodOrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);
    final page = RefreshIndicator(
      onRefresh: () async {
        final message = await ref.read(ordersProvider.notifier).refresh();
        if (message != null && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
        }
      },
      child: switch (orders) {
        AsyncData(:final value) => OrdersPage(
            orders: value.orders,
            favourites: value.favourites,
            onToggleFavourite: (id) => ref.read(ordersProvider.notifier).toggleFavourite(id),
          ),
        AsyncError(:final error) => Center(child: Text('Could not load orders: $error')),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
    return Scaffold(appBar: AppBar(title: const Text('Orders')), body: page);
  }
}

/// Version B: a Cubit. BlocBuilder rebuilds; an exhaustive switch over sealed states.
class CubitOrdersScreen extends StatelessWidget {
  const CubitOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<OrdersCubit, OrdersState>(
        builder: (context, state) => switch (state) {
          OrdersLoading() => const Center(child: CircularProgressIndicator()),
          OrdersLoaded(:final view) => OrdersPage(
              orders: view.orders,
              favourites: view.favourites,
              onToggleFavourite: context.read<OrdersCubit>().toggleFavourite,
            ),
          OrdersFailed(:final message) => Center(child: Text(message)),
        },
      );
}
