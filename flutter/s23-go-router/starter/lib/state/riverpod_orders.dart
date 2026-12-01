import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/orders_repository.dart';

/// Providers are global, typed declarations (session 22, "Riverpod").
/// Tests override this one with a fake.
final ordersRepositoryProvider = Provider<OrdersRepository>((ref) => InMemoryOrdersRepository());

final ordersProvider = AsyncNotifierProvider<OrdersNotifier, OrdersView>(OrdersNotifier.new);

class OrdersNotifier extends AsyncNotifier<OrdersView> {
  /// build() loads; loading and error states come for free as AsyncValue.
  @override
  Future<OrdersView> build() async {
    final repo = ref.watch(ordersRepositoryProvider);
    final (orders, favs) = await (repo.orders(), repo.favourites()).wait;
    return OrdersView(orders, favs);
  }

  /// Optimistic update: flip the heart now, then tell the repository.
  Future<void> toggleFavourite(String id) async {
    final current = state.value;
    if (current == null) return;
    final favourite = !current.favourites.contains(id);
    state = AsyncData(current.withFavourite(id, favourite));
    await ref.read(ordersRepositoryProvider).setFavourite(id, favourite: favourite);
  }
}
