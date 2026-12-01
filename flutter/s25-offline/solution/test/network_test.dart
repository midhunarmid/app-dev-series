import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:orders_app/data/network_orders_repository.dart';
import 'package:orders_app/model/order.dart';
import 'package:orders_app/network/api_client.dart';
import 'package:orders_app/network/order_dto.dart';
import 'package:orders_app/network/result.dart';

void main() {
  test("every order in the mock server's fixtures parses (session 24 warm-up)", () {
    final file = File('../../../mock-server/fixtures/orders.json');
    final raw = jsonDecode(file.readAsStringSync()) as List<Object?>;
    for (final item in raw) {
      expect(() => OrderDto.fromJsonObj(item), returnsNormally, reason: '$item');
    }
    final a1003 = OrderDto.fromJsonObj(raw[2]).toDomain()!;
    expect(a1003.status, OrderStatus.processing, reason: '"on_hold" becomes processing');
    final a1004 = OrderDto.fromJsonObj(raw[3]).toDomain()!;
    expect(a1004.note, isNull, reason: 'a missing note is fine');
  });

  group('NetworkOrdersRepository with a mocked Dio', () {
    late Dio dio;
    late DioAdapter server;
    late NetworkOrdersRepository repo;

    setUp(() {
      dio = Dio(BaseOptions(baseUrl: 'https://test'));
      server = DioAdapter(dio: dio);
      repo = NetworkOrdersRepository(OrdersApi(dio));
    });

    test('409 on cancel means already shipped', () async {
      server.onPost('/v1/orders/1001/cancel', (s) => s.reply(409, {'code': 'already_shipped'}));
      expect(await repo.cancel('1001'), CancelOutcome.alreadyShipped);
    });

    test('an unusable order is dropped, not crashed on', () async {
      server.onGet('/v1/orders', (s) => s.reply(200, {
            'items': [
              {'id': '1', 'order_number': 'A-1', 'total_minor': 100, 'currency': 'INR', 'placed_at': '2026-11-02T09:15:00Z'},
              {'id': '2', 'order_number': 'A-2', 'total_minor': 100, 'currency': 'INR', 'placed_at': 'not a date'},
            ],
          }), queryParameters: {'page': 1});
      final orders = await repo.orders();
      expect(orders.map((o) => o.id), ['1']);
    });

    test('a connection error becomes Offline', () async {
      server.onGet('/v1/orders', (s) => s.throws(0,
          DioException.connectionError(requestOptions: RequestOptions(), reason: 'no network')),
          queryParameters: {'page': 1});
      expect(repo.orders(), throwsA(isA<OrdersUnavailable>().having((e) => e.error, 'error', const AppError.offline())));
    });
  });

  test('freezed unions compare by value', () {
    expect(const AppError.http(409, code: 'x'), const AppError.http(409, code: 'x'));
    expect(const AppError.offline(), isNot(const AppError.timeout()));
  });

  test('buildDio sends the app version header', () {
    expect(buildDio(appVersion: '2.4.0').options.headers['X-App-Version'], '2.4.0');
  });
}
