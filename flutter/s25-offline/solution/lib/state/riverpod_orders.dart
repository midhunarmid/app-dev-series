import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/offline_orders_repository.dart';
import '../data/orders_repository.dart';
import '../db/database.dart';
import '../network/api_client.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

/// Session 25: offline-first. Tests override this with a fake or an in-memory database.
final ordersRepositoryProvider = Provider<OrdersRepository>(
  (ref) => OfflineOrdersRepository(ref.watch(databaseProvider), OrdersApi(buildDio())),
);

final ordersProvider = StreamNotifierProvider<OrdersNotifier, OrdersView>(OrdersNotifier.new);

/// Streams from the repository: with the offline repository, that's the database.
class OrdersNotifier extends StreamNotifier<OrdersView> {
  @override
  Stream<OrdersView> build() {
    final repo = ref.watch(ordersRepositoryProvider);
    // Show saved data first, refresh in the background (never a spinner over good data).
    Future.microtask(repo.refresh);
    return repo.watch();
  }

  /// Pull to refresh. Returns a message to show, or null.
  Future<String?> refresh() => ref.read(ordersRepositoryProvider).refresh();

  Future<void> toggleFavourite(String id) async {
    final current = state.value;
    if (current == null) return;
    final favourite = !current.favourites.contains(id);
    state = AsyncData(current.withFavourite(id, favourite)); // optimistic
    await ref.read(ordersRepositoryProvider).setFavourite(id, favourite: favourite);
  }
}
