import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:orders_app/data/offline_orders_repository.dart';
import 'package:orders_app/db/database.dart';
import 'package:orders_app/network/api_client.dart';

const onePage = {
  'items': [
    {
      'id': '1001', 'order_number': 'A-1001', 'title': 'Assam tea', 'status': 'shipped',
      'total_minor': 34900, 'currency': 'INR', 'placed_at': '2026-11-02T09:15:00Z',
    },
  ],
};

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late DioAdapter server;
  late OfflineOrdersRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory()); // real SQLite, nothing on disk
    final dio = Dio(BaseOptions(baseUrl: 'https://test'));
    server = DioAdapter(dio: dio);
    repo = OfflineOrdersRepository(db, OrdersApi(dio));
  });
  tearDown(() => db.close());

  test('refresh writes into the database, and screens read from it', () async {
    server.onGet('/v1/orders', (s) => s.reply(200, onePage), queryParameters: {'page': 1});
    expect(await repo.refresh(), isNull);
    final view = await repo.watch().first;
    expect(view.orders.single.number, 'A-1001');
  });

  test('the train test: offline keeps the saved orders', () async {
    server.onGet('/v1/orders', (s) => s.reply(200, onePage), queryParameters: {'page': 1});
    await repo.refresh();
    server.onGet('/v1/orders', (s) => s.throws(0,
        DioException.connectionError(requestOptions: RequestOptions(), reason: 'airplane mode')),
        queryParameters: {'page': 1});
    expect(await repo.refresh(), contains('offline'));
    expect((await repo.watch().first).orders, hasLength(1));
  });

  test('a local favourite survives the next refresh', () async {
    server.onGet('/v1/orders', (s) => s.reply(200, onePage), queryParameters: {'page': 1});
    server.onPost('/v1/orders/1001/favourite', (s) => s.reply(204, null), data: {'favourite': true});
    await repo.refresh();
    await repo.setFavourite('1001', favourite: true);
    await repo.refresh();
    expect((await repo.watch().first).favourites, {'1001'});
  });

  test('the stream emits on every change', () async {
    server.onGet('/v1/orders', (s) => s.reply(200, onePage), queryParameters: {'page': 1});
    final counts = repo.watch().map((v) => v.orders.length);
    final expectation = expectLater(counts, emitsInOrder([0, 1]));
    await Future<void>.delayed(Duration.zero);
    await repo.refresh();
    await expectation;
  });
}
