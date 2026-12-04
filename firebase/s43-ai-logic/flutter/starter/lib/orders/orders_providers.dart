import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../photos/photo_service.dart';
import '../telemetry/error_reporter.dart';

import '../auth/auth_providers.dart';
import '../hello/hello_providers.dart';
import 'order.dart';
import 'orders_functions.dart';
import 'orders_repository.dart';

final ordersRepositoryProvider = Provider((ref) => OrdersRepository(
      ref.watch(firestoreProvider),
      trace: <T>(name, body) => traced(name, body, attributes: const {'source': 'firestore'}),
    ));

final ordersFunctionsProvider = Provider((ref) =>
    OrdersFunctions.firebase(FirebaseFunctions.instanceFor(region: 'europe-west1')));

final photoServiceProvider = Provider((ref) => PhotoService(
    ref.watch(firestoreProvider), FirebasePhotoUploader(FirebaseStorage.instance)));

/// The status filter chip on the list. null means all orders.
class StatusFilter extends Notifier<OrderStatus?> {
  @override
  OrderStatus? build() => null;
  void set(OrderStatus? status) => state = status;
}

final statusFilterProvider = NotifierProvider<StatusFilter, OrderStatus?>(StatusFilter.new);

/// Listens only while a screen watches it (autoDispose), and only for a real user.
final myOrdersProvider = StreamProvider.autoDispose<OrdersView>((ref) {
  final user = ref.watch(currentUserProvider).value;
  if (user == null || user.isAnonymous) return const Stream.empty();
  final repo = ref.watch(ordersRepositoryProvider);
  final status = ref.watch(statusFilterProvider);
  return status == null ? repo.watchMine(user.uid) : repo.watchByStatus(user.uid, status);
});

final orderProvider = StreamProvider.autoDispose.family<Order?, String>(
    (ref, id) => ref.watch(ordersRepositoryProvider).watchOne(id));