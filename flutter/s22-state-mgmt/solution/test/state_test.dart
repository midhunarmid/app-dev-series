import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orders_app/data/orders_repository.dart';
import 'package:orders_app/model/order.dart';
import 'package:orders_app/state/orders_cubit.dart';
import 'package:orders_app/state/riverpod_orders.dart';

/// One fake, shared by both approaches: the same three behaviours, tested twice.
class FakeOrdersRepository implements OrdersRepository {
  FakeOrdersRepository({this.fail = false});
  final bool fail;
  final saved = <String, bool>{};

  @override
  Future<List<Order>> orders() async {
    if (fail) throw Exception('offline');
    return sampleOrders.take(3).toList();
  }

  @override
  Future<Set<String>> favourites() async => {};

  @override
  Future<void> setFavourite(String id, {required bool favourite}) async => saved[id] = favourite;
}

void main() {
  group('Riverpod', () {
    test('loads orders', () async {
      final container = ProviderContainer(overrides: [
        ordersRepositoryProvider.overrideWithValue(FakeOrdersRepository()),
      ]);
      addTearDown(container.dispose);
      final view = await container.read(ordersProvider.future);
      expect(view.orders, hasLength(3));
    });

    test('toggling a favourite updates state and the repository', () async {
      final repo = FakeOrdersRepository();
      final container = ProviderContainer(overrides: [ordersRepositoryProvider.overrideWithValue(repo)]);
      addTearDown(container.dispose);
      final sub = container.listen(ordersProvider, (_, _) {}); // keep it alive
      addTearDown(sub.close);

      await container.read(ordersProvider.future);
      await container.read(ordersProvider.notifier).toggleFavourite('1002');

      expect(container.read(ordersProvider).value!.favourites, {'1002'});
      expect(repo.saved, {'1002': true});
    });
  });

  group('Cubit', () {
    blocTest<OrdersCubit, OrdersState>(
      'emits loading then loaded',
      build: () => OrdersCubit(FakeOrdersRepository()),
      act: (cubit) => cubit.load(),
      expect: () => [
        const OrdersLoading(),
        OrdersLoaded(OrdersView(sampleOrders.take(3).toList(), const {})),
      ],
    );

    blocTest<OrdersCubit, OrdersState>(
      'emits failed when offline',
      build: () => OrdersCubit(FakeOrdersRepository(fail: true)),
      act: (cubit) => cubit.load(),
      expect: () => [const OrdersLoading(), isA<OrdersFailed>()],
    );

    blocTest<OrdersCubit, OrdersState>(
      'toggling a favourite',
      build: () => OrdersCubit(FakeOrdersRepository()),
      act: (cubit) async {
        await cubit.load();
        await cubit.toggleFavourite('1001');
      },
      skip: 2,
      expect: () => [OrdersLoaded(OrdersView(sampleOrders.take(3).toList(), const {'1001'}))],
    );
  });
}
