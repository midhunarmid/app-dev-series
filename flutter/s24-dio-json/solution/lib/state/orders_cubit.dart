import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/orders_repository.dart';

/// Sealed states with value equality, so blocTest can compare them (session 22).
sealed class OrdersState {
  const OrdersState();
}

final class OrdersLoading extends OrdersState {
  const OrdersLoading();
  @override
  bool operator ==(Object other) => other is OrdersLoading;
  @override
  int get hashCode => 0;
}

final class OrdersLoaded extends OrdersState {
  const OrdersLoaded(this.view);
  final OrdersView view;
  @override
  bool operator ==(Object other) => other is OrdersLoaded && other.view == view;
  @override
  int get hashCode => view.hashCode;
}

final class OrdersFailed extends OrdersState {
  const OrdersFailed(this.message);
  final String message;
  @override
  bool operator ==(Object other) => other is OrdersFailed && other.message == message;
  @override
  int get hashCode => message.hashCode;
}

/// A Cubit: Bloc without events. Methods in, states out.
class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit(this._repo) : super(const OrdersLoading());
  final OrdersRepository _repo;

  Future<void> load() async {
    emit(const OrdersLoading());
    try {
      final (orders, favs) = await (_repo.orders(), _repo.favourites()).wait;
      emit(OrdersLoaded(OrdersView(orders, favs)));
    } on ParallelWaitError {
      // Gotcha: `.wait` on a record wraps failures in a ParallelWaitError,
      // which is NOT an Exception. `on Exception` alone would miss it.
      emit(const OrdersFailed('Could not load orders'));
    } on Exception {
      emit(const OrdersFailed('Could not load orders'));
    }
  }

  Future<void> toggleFavourite(String id) async {
    final s = state;
    if (s is! OrdersLoaded) return;
    final favourite = !s.view.favourites.contains(id);
    emit(OrdersLoaded(s.view.withFavourite(id, favourite)));
    await _repo.setFavourite(id, favourite: favourite);
  }
}
